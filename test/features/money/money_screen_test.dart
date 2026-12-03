import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/core/theme/tokens.dart';
import 'package:sela/data/services/json_backup_service.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/features/briefing/providers.dart';
import 'package:sela/features/money/widgets/category_detail_sheet.dart';
import 'package:sela/features/money/widgets/money_period_card.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Finder navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder total(String period, String text) => find.descendant(
  of: find.byKey(ValueKey('moneyTotal-$period')),
  matching: find.text(text),
);

/// Opens Transactions from Money's "All transactions" row.
Future<void> openTransactions(WidgetTester tester) async {
  final row = find.byKey(const ValueKey('moneyAllTransactions'));
  await tester.ensureVisible(row);
  await tester.tap(row);
  await settle(tester);
}

Expense _e(
  String id,
  DateTime at,
  int minor,
  ExpenseCategory category, {
  String? note,
}) => Expense(
  id: id,
  amountMinor: minor,
  currency: 'MYR',
  category: category,
  note: note,
  spentAt: at,
  createdAt: at,
);

/// Wed 21 Oct 2026 10:00; the week started Mon 19 Oct.
final clock = FakeClock(DateTime(2026, 10, 21, 10, 0, 27, 123));

Future<FakeData> pumpMoney(
  WidgetTester tester, {
  bool empty = false,
  MoneyPeriod period = MoneyPeriod.week,
  FakeClock? moneyClock,
  TransactionRunner? transaction,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = FakeData(
    settings: AppSettings(onboardingDone: true, moneyPeriod: period),
    transaction: transaction,
  );
  if (!empty) {
    await data.expenses.replaceAll([
      _e(
        'a',
        DateTime(2026, 10, 21, 8),
        1250,
        ExpenseCategory.food,
        note: 'Nasi lemak',
      ),
      _e('b', DateTime(2026, 10, 19, 9), 500, ExpenseCategory.transport),
      _e('c', DateTime(2026, 10, 18, 9), 300, ExpenseCategory.food),
      _e('d', DateTime(2026, 10, 1, 9), 2000, ExpenseCategory.bills),
      _e('e', DateTime(2026, 9, 30, 9), 9900, ExpenseCategory.other),
    ]);
  }
  await pumpSelaApp(tester, data: data, clock: moneyClock ?? clock);
  await tester.tap(navLabel('Money'));
  await settle(tester);
  return data;
}

void main() {
  testWidgets('Week | Month switches the view and saves it as the default', (
    tester,
  ) async {
    final data = await pumpMoney(tester);
    await openTransactions(tester);
    final label = find.byKey(const ValueKey('moneyPeriodLabel'));
    expect(tester.widget<Text>(label).data, 'Oct 19 – Oct 25, 2026');

    await tester.tap(find.byKey(const ValueKey('moneySwitch-month')));
    await settle(tester);
    expect(tester.widget<Text>(label).data, 'October 2026');
    expect((await data.settings.load()).moneyPeriod, MoneyPeriod.month);

    await tester.tap(find.byKey(const ValueKey('moneySwitch-week')));
    await settle(tester);
    expect(tester.widget<Text>(label).data, 'Oct 19 – Oct 25, 2026');
    expect((await data.settings.load()).moneyPeriod, MoneyPeriod.week);
  });

  testWidgets('keeps a past month selected across a month rollover', (
    tester,
  ) async {
    final changingClock = FakeClock(clock.now());
    await pumpMoney(
      tester,
      period: MoneyPeriod.month,
      moneyClock: changingClock,
    );
    await openTransactions(tester);
    await tester.tap(find.byKey(const ValueKey('moneyPreviousPeriod')));
    await settle(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).last),
    );
    changingClock.set(DateTime(2026, 11, 1));
    container.read(nowProvider.notifier).refresh();
    await settle(tester);
    expect(find.text('September 2026'), findsOneWidget);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('moneyNextPeriod')));
      await settle(tester);
    }
    expect(find.text('November 2026'), findsOneWidget);
    changingClock.set(DateTime(2026, 12, 1));
    container.read(nowProvider.notifier).refresh();
    await settle(tester);
    expect(find.text('December 2026'), findsOneWidget);
  });

  testWidgets('two Save requests while writing create just one expense', (
    tester,
  ) async {
    final unblock = Completer<void>();
    var writes = 0;
    final data = await pumpMoney(
      tester,
      empty: true,
      transaction: (action) async {
        writes++;
        await unblock.future;
        await action();
      },
    );
    await tester.tap(find.byKey(const ValueKey('moneyAddEmpty')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('expenseAmount')), '12');
    final submit = tester
        .widget<FilledButton>(find.byKey(const ValueKey('editorSave')))
        .onPressed!;
    submit();
    submit();
    await tester.pump();
    expect(writes, 1);
    unblock.complete();
    await settle(tester);
    expect((await data.expenses.getAll()).single.amountMinor, 1200);
  });

  testWidgets('failed delete keeps the row and allows another swipe', (
    tester,
  ) async {
    var reject = true;
    final data = await pumpMoney(
      tester,
      transaction: (action) async {
        if (reject) throw StateError('storage unavailable');
        await action();
      },
    );
    final row = find.byKey(const ValueKey('expense-a'));
    await tester.drag(row, const Offset(-600, 0));
    await settle(tester);
    expect(row, findsOneWidget);
    expect(await data.expenses.getById('a'), isNotNull);
    expect(find.textContaining("Couldn't delete"), findsOneWidget);
    expect(tester.takeException(), isNull);

    reject = false;
    await tester.drag(row, const Offset(-600, 0));
    await settle(tester);
    expect(await data.expenses.getById('a'), isNull);
    expect(row, findsNothing);
  });

  testWidgets('Undo restores the last entry to the past month being viewed', (
    tester,
  ) async {
    final data = await pumpMoney(tester, period: MoneyPeriod.month);
    final entry = (await data.expenses.getById('e'))!;
    await data.expenses.replaceAll([entry]);
    await settle(tester);
    await openTransactions(tester);
    await tester.tap(find.byKey(const ValueKey('moneyPreviousPeriod')));
    await settle(tester);
    final row = find.byKey(const ValueKey('expense-e'));
    await tester.drag(row, const Offset(-600, 0));
    await settle(tester);
    expect(find.text('No transactions in this period.'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('September 2026'), findsOneWidget);
    expect(row, findsOneWidget);
    expect(await data.expenses.getById('e'), entry);
  });

  testWidgets('stale edit and stale undo preserve the newer version', (
    tester,
  ) async {
    final data = await pumpMoney(tester);
    await tester.tap(find.text('Nasi lemak'));
    await settle(tester);
    final original = (await data.expenses.getById('a'))!;
    final newer = original.copyWith(note: 'Newer note', amountMinor: 2000);
    await data.expenses.save(newer);
    await tester.enterText(find.byKey(const ValueKey('expenseAmount')), '5');
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await settle(tester);
    expect(await data.expenses.getById('a'), newer);
    expect(find.textContaining('This transaction has changed'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);

    await tester.drag(
      find.byKey(const ValueKey('expense-a')),
      const Offset(-600, 0),
    );
    await settle(tester);
    expect(await data.expenses.getById('a'), isNull);
    final replacement = newer.copyWith(amountMinor: 3000);
    await data.expenses.save(replacement);
    await settle(tester);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(await data.expenses.getById('a'), replacement);
    expect(find.textContaining("Couldn't undo"), findsOneWidget);
  });

  testWidgets('expense accepts an explicit time of day', (tester) async {
    final data = await pumpMoney(tester);
    await tester.tap(find.byKey(const ValueKey('moneyAdd')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('expenseAmount')), '1');
    final time = find.byKey(const ValueKey('expenseTime'));
    await tester.ensureVisible(time);
    await tester.tap(time);
    await settle(tester);
    for (final digit in ['1', '2', '3', '5']) {
      await tester.tap(find.byKey(ValueKey('timeKey-$digit')));
      await settle(tester);
    }
    await tester.tap(find.byKey(const ValueKey('timeConfirm')));
    await settle(tester);
    final save = find.byKey(const ValueKey('editorSave'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await settle(tester);
    final expense = (await data.expenses.getAll()).firstWhere(
      (e) => e.amountMinor == 100,
    );
    expect(expense.spentAt.hour, 12);
    expect(expense.spentAt.minute, 35);
  });
  testWidgets('shows totals, category bars and the day list', (tester) async {
    await pumpMoney(tester);

    expect(total('today', 'RM12.50'), findsOneWidget);
    // No income this month, so there is nothing to measure what is left by.
    expect(
      find.text("Log your income to see what's left this month."),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('moneyRemainingAmount')), findsNothing);

    expect(find.byKey(const ValueKey('categoryBar-bills')), findsNothing);
    await tester.tap(find.text('By category'));
    await settle(tester);
    expect(find.byKey(const ValueKey('categoryBar-bills')), findsOneWidget);
    expect(find.byKey(const ValueKey('categoryBar-food')), findsOneWidget);
    expect(find.byKey(const ValueKey('categoryBar-transport')), findsOneWidget);
    // Last month's "other" spending is not in this month's bars.
    expect(find.byKey(const ValueKey('categoryBar-other')), findsNothing);

    expect(find.text("Today's damage"), findsOneWidget);
    expect(find.byKey(const ValueKey('today-a')), findsOneWidget);
    expect(find.text('Nasi lemak'), findsOneWidget);
    // The history lives on its own page now.
    expect(find.byKey(const ValueKey('expenseDay-2026-10-21')), findsNothing);

    await openTransactions(tester);
    expect(find.text('Transactions'), findsOneWidget);
    expect(find.byKey(const ValueKey('today-a')), findsNothing);
    expect(find.byKey(const ValueKey('expenseDay-2026-10-21')), findsOneWidget);
    expect(find.byKey(const ValueKey('expenseDay-2026-10-18')), findsNothing);
    expect(
      find.descendant(
        of: find.byType(MoneyPeriodCard),
        matching: find.text('By category'),
      ),
      findsNothing,
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('moneyPeriodSpent'))).data,
      'RM17.50',
    );
    await tester.tap(find.byKey(const ValueKey('moneyPreviousPeriod')));
    await settle(tester);
    expect(find.byKey(const ValueKey('expenseDay-2026-10-18')), findsOneWidget);
    expect(find.byKey(const ValueKey('expenseDay-2026-10-21')), findsNothing);
  });

  testWidgets('tapping a category bar lists what was spent in it', (
    tester,
  ) async {
    await pumpMoney(tester);
    await tester.tap(find.text('By category'));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('categoryBar-food')));
    await settle(tester);

    final sheet = find.byKey(const ValueKey('categoryDetail-food'));
    expect(sheet, findsOneWidget);
    Finder inSheet(Finder f) => find.descendant(of: sheet, matching: f);
    // Both food expenses this month, by day; transport and bills are not.
    expect(inSheet(find.text('Nasi lemak')), findsOneWidget);
    expect(
      inSheet(find.byKey(const ValueKey('categoryDay-2026-10-21'))),
      findsOneWidget,
    );
    expect(
      inSheet(find.byKey(const ValueKey('categoryDay-2026-10-18'))),
      findsOneWidget,
    );
    expect(
      inSheet(find.byKey(const ValueKey('categoryDay-2026-10-19'))),
      findsNothing,
    );
    expect(
      tester
          .widget<Text>(
            inSheet(find.byKey(const ValueKey('categoryDetailTotal'))),
          )
          .data,
      'RM15.50',
    );
  });

  testWidgets('deleting inside the category sheet shows a reachable Undo', (
    tester,
  ) async {
    final data = await pumpMoney(tester);
    await tester.tap(find.text('By category'));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('categoryBar-food')));
    await settle(tester);

    final sheet = find.byType(CategoryDetailSheet);
    Finder inSheet(Finder f) => find.descendant(of: sheet, matching: f);
    await tester.drag(
      inSheet(find.byKey(const ValueKey('expense-a'))),
      const Offset(-600, 0),
    );
    await settle(tester);
    expect(await data.expenses.getById('a'), isNull);
    // The snackbar belongs to the sheet, not the Money screen behind it.
    expect(inSheet(find.text('Expense deleted')), findsOneWidget);

    await tester.tap(inSheet(find.text('Undo')));
    await settle(tester);
    expect(await data.expenses.getById('a'), isNotNull);
    expect(inSheet(find.text('Nasi lemak')), findsOneWidget);
  });

  testWidgets('opens the saved month view and browses categories and income', (
    tester,
  ) async {
    final data = await pumpMoney(tester, period: MoneyPeriod.month);
    final at = DateTime(2026, 9, 24, 8);
    await data.expenses.save(
      _e(
        'pay',
        at,
        12000,
        ExpenseCategory.other,
        note: 'Part-time pay',
      ).copyWith(kind: MoneyKind.income),
    );
    await data.expenses.save(
      _e(
        'foreign',
        at,
        500,
        ExpenseCategory.food,
        note: 'Lunch abroad',
      ).copyWith(currency: 'USD'),
    );
    await settle(tester);
    await openTransactions(tester);

    expect(find.text('October 2026'), findsOneWidget);
    expect(find.text('Lunch abroad'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('moneyPreviousPeriod')));
    await settle(tester);
    expect(find.text('September 2026'), findsOneWidget);
    expect(find.text('Lunch abroad'), findsOneWidget);
    expect(find.text('Part-time pay'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('moneyPeriodSpent'))).data,
      'RM99.00',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('moneyPeriodIncome'))).data,
      'RM120.00',
    );
    // The period card's own list, not the This month card's.
    final periodCategories = find.descendant(
      of: find.byType(MoneyPeriodCard),
      matching: find.text('By category'),
    );
    final disclosure = find.ancestor(
      of: periodCategories,
      matching: find.byType(ExpansionTile),
    );
    final entry = find.descendant(
      of: disclosure,
      matching: find.text('RM99.00'),
    );
    expect(entry, findsNothing);
    await tester.tap(periodCategories);
    await settle(tester);
    expect(entry, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('moneyNextPeriod')));
    await settle(tester);
    expect(find.text('October 2026'), findsOneWidget);
    expect(entry, findsNothing);

    // Back on Money, the Money tab is still the selected one.
    await tester.pageBack();
    await settle(tester);
    final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
    final destination = nav.destinations[3] as NavigationDestination;
    final context = tester.element(find.byType(NavigationBar));
    final theme = NavigationBarTheme.of(context);
    final tokens = SelaTokens.of(context);
    expect((destination.selectedIcon as Icon).color, isNull);
    expect(nav.labelTextStyle, isNull);
    expect(theme.iconTheme!.resolve({WidgetState.selected})!.color, tokens.ink);
    expect(
      theme.labelTextStyle!.resolve({WidgetState.selected})!.color,
      tokens.ink,
    );
  });

  testWidgets('swipe to delete updates the totals; undo restores', (
    tester,
  ) async {
    final data = await pumpMoney(tester);

    await tester.drag(
      find.byKey(const ValueKey('expense-a')),
      const Offset(-600, 0),
    );
    await settle(tester);

    expect(await data.expenses.getById('a'), isNull);
    expect(total('today', 'RM0.00'), findsOneWidget);
    expect(find.byKey(const ValueKey('moneyTodayNone')), findsOneWidget);
    expect(find.text('Expense deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(await data.expenses.getById('a'), isNotNull);
    expect(total('today', 'RM12.50'), findsOneWidget);
  });

  testWidgets('"+" adds an expense; tap edits it', (tester) async {
    final data = await pumpMoney(tester);

    await tester.tap(find.byKey(const ValueKey('moneyAdd')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await settle(tester);
    expect(find.text('Enter an amount above 0.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('expenseAmount')), '8.5');
    await tester.tap(find.byKey(const ValueKey('expenseCategory-transport')));
    await tester.enterText(find.byKey(const ValueKey('expenseNote')), 'Grab');
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await settle(tester);

    final added = (await data.expenses.getAll()).firstWhere(
      (e) => e.note == 'Grab',
    );
    expect(added.amountMinor, 850);
    expect(added.currency, 'MYR');
    expect(added.category, ExpenseCategory.transport);
    expect(added.spentAt, clock.now());
    expect(total('today', 'RM21.00'), findsOneWidget);

    await tester.tap(find.text('Grab'));
    await settle(tester);
    expect(find.text('Edit expense'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('expenseAmount')), '10');
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await settle(tester);

    final edited = (await data.expenses.getById(added.id))!;
    expect(edited.amountMinor, 1000);
    expect(edited.spentAt, added.spentAt);
    expect(edited.category, ExpenseCategory.transport);
    expect(total('today', 'RM22.50'), findsOneWidget);
  });

  testWidgets('empty state offers to add the first expense', (tester) async {
    final data = await pumpMoney(tester, empty: true);
    expect(find.textContaining('No spending logged'), findsOneWidget);
    expect(find.byKey(const ValueKey('moneyAdd')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('moneyAddEmpty')));
    await settle(tester);
    await tester.enterText(find.byKey(const ValueKey('expenseAmount')), '3');
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await settle(tester);

    expect((await data.expenses.getAll()).single.amountMinor, 300);
    expect(total('today', 'RM3.00'), findsOneWidget);
  });

  testWidgets('income shows what is left this month and warns when low', (
    tester,
  ) async {
    final data = await pumpMoney(tester);
    // RM40.50 spent this month; RM50.00 earned leaves RM9.50 (19%).
    final pay = DateTime(2026, 10, 2, 9);
    await data.expenses.save(
      _e(
        'pay',
        pay,
        5000,
        ExpenseCategory.other,
      ).copyWith(kind: MoneyKind.income),
    );
    await settle(tester);

    expect(find.text('Remaining this month'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('moneyRemainingAmount')))
          .data,
      'RM9.50',
    );
    expect(find.text('19%'), findsOneWidget);
    expect(find.text('Getting low.'), findsOneWidget);

    // Each category shows its share of the month's spending.
    await tester.tap(find.text('By category'));
    await settle(tester);
    expect(find.text('RM20.00 · 49%', findRichText: true), findsOneWidget);
    expect(find.text('RM15.50 · 38%', findRichText: true), findsOneWidget);
  });

  testWidgets('spending past income shows the overspend', (tester) async {
    final data = await pumpMoney(tester);
    // RM40.50 spent against RM30.00 earned.
    await data.expenses.save(
      _e(
        'pay',
        DateTime(2026, 10, 2, 9),
        3000,
        ExpenseCategory.other,
      ).copyWith(kind: MoneyKind.income),
    );
    await settle(tester);

    expect(find.text('Over budget this month'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('moneyRemainingAmount')))
          .data,
      '−RM10.50',
    );
    expect(find.text('0%'), findsOneWidget);
    expect(
      find.text('You spent RM10.50 more than you earned.'),
      findsOneWidget,
    );
  });

  testWidgets('Delete in the edit sheet removes the entry; undo restores', (
    tester,
  ) async {
    final data = await pumpMoney(tester);

    // A new entry has nothing to delete.
    await tester.tap(find.byKey(const ValueKey('moneyAdd')));
    await settle(tester);
    expect(find.byKey(const ValueKey('expenseDelete')), findsNothing);
    await tester.tap(find.text('Cancel'));
    await settle(tester);

    await tester.tap(find.text('Nasi lemak'));
    await settle(tester);
    expect(find.text('Edit expense'), findsOneWidget);
    final delete = find.byKey(const ValueKey('expenseDelete'));
    await tester.ensureVisible(delete);
    await tester.tap(delete);
    await settle(tester);

    expect(find.text('Edit expense'), findsNothing);
    expect(await data.expenses.getById('a'), isNull);
    expect(total('today', 'RM0.00'), findsOneWidget);
    expect(find.text('Expense deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(await data.expenses.getById('a'), isNotNull);
    expect(total('today', 'RM12.50'), findsOneWidget);
  });

  testWidgets('a failing expense stream shows the error state', (tester) async {
    await pumpSelaApp(
      tester,
      overrides: [
        expensesProvider.overrideWith((ref) => Stream.error(StateError('x'))),
      ],
    );
    await tester.tap(navLabel('Money'));
    await settle(tester);
    expect(find.byKey(const ValueKey('loadError')), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.byKey(const ValueKey('moneyAdd')), findsNothing);
  });
}
