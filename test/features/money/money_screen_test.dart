import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/features/briefing/providers.dart';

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
final clock = FakeClock(DateTime(2026, 10, 21, 10));

Future<FakeData> pumpMoney(WidgetTester tester, {bool empty = false}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = FakeData(settings: const AppSettings(onboardingDone: true));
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
  await pumpSelaApp(tester, data: data, clock: clock);
  await tester.tap(navLabel('Money'));
  await settle(tester);
  return data;
}

void main() {
  testWidgets('shows totals, category bars and the day list', (tester) async {
    await pumpMoney(tester);

    expect(total('today', 'RM12.50'), findsOneWidget);
    expect(total('week', 'RM17.50'), findsOneWidget);
    expect(total('month', 'RM40.50'), findsOneWidget);

    expect(find.byKey(const ValueKey('categoryBar-bills')), findsOneWidget);
    expect(find.byKey(const ValueKey('categoryBar-food')), findsOneWidget);
    expect(find.byKey(const ValueKey('categoryBar-transport')), findsOneWidget);
    // Last month's "other" spending is not in this month's bars.
    expect(find.byKey(const ValueKey('categoryBar-other')), findsNothing);

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Nasi lemak'), findsOneWidget);
    expect(find.byKey(const ValueKey('dayTotal-2026-10-21')), findsOneWidget);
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
    expect(total('week', 'RM5.00'), findsOneWidget);
    expect(total('month', 'RM28.00'), findsOneWidget);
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

  testWidgets('a failing expense stream shows the error state', (
    tester,
  ) async {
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
