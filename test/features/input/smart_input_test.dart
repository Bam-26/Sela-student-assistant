import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/rules_doc.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/fake_services.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

/// Monday 19 Oct 2026, 10:00.
FakeClock clock() => FakeClock(DateTime(2026, 10, 19, 10));

final field = find.byKey(const ValueKey('smartInputField'));
final card = find.byKey(const ValueKey('previewCard'));

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Types [text] and waits for the debounced live preview.
Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(field, text);
  await settle(tester);
}

Future<void> pressEnter(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.send);
  await settle(tester);
}

void main() {
  testWidgets('typing shows a preview card; Save creates the item', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);
    expect(card, findsNothing);

    await type(tester, 'meeting 10-12 sabtu @library');
    expect(card, findsOneWidget);
    expect(find.text('What I understood'), findsOneWidget);
    expect(find.byKey(const ValueKey('chip-type')), findsOneWidget);
    expect(find.text('Event'), findsWidgets);
    expect(find.text('10:00–12:00'), findsOneWidget);
    expect(find.text('library'), findsOneWidget);
    expect(find.text('Sat, Oct 24'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await settle(tester);
    final saved = (await data.items.getAll()).single;
    expect(saved.type, ItemType.event);
    expect(saved.title, 'meeting');
    expect(saved.startAt, DateTime(2026, 10, 24, 10));
    expect(saved.endAt, DateTime(2026, 10, 24, 12));
    expect(saved.location, 'library');
    expect(saved.source, ItemSource.parser);
    expect(card, findsNothing);
    expect(find.text('Saved · Event'), findsOneWidget);
  });

  testWidgets('a time that already passed today is flagged', (tester) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    await type(tester, 'rapat hima hari ini 08:00');
    expect(find.text('08:00 today has already passed'), findsOneWidget);
    await type(tester, 'rapat hima hari ini 15:00');
    expect(find.byKey(const ValueKey('previewPast')), findsNothing);
  });

  testWidgets('an expense goes to the money repository', (tester) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    await type(tester, 'RM12 lunch');
    expect(find.text('MYR 12.00'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await settle(tester);

    final expense = (await data.expenses.getAll()).single;
    expect(expense.amountMinor, 1200);
    expect(expense.currency, 'MYR');
    expect(expense.category, ExpenseCategory.food);
    expect(expense.note, 'lunch');
    expect(await data.items.getAll(), isEmpty);
  });

  testWidgets('Enter saves right away when Sela is confident', (tester) async {
    useTallScreen(tester);
    final data = FakeData(
      settings: const AppSettings(onboardingDone: true, currency: 'IDR'),
    );
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    await tester.enterText(field, 'makan 15rb');
    await pressEnter(tester);
    final expense = (await data.expenses.getAll()).single;
    expect(expense.amountMinor, 15000);
    expect(expense.currency, 'IDR');
    expect(card, findsNothing);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
  });

  testWidgets('Sela didn\'t get it: preview defaults to Task and says so', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    await tester.enterText(field, 'blorp snorkel');
    await pressEnter(tester);
    expect(await data.items.getAll(), isEmpty, reason: 'not auto-saved');
    expect(card, findsOneWidget);
    expect(find.byKey(const ValueKey('previewNotUnderstood')), findsOneWidget);
    expect(find.text('Task'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await settle(tester);
    final saved = (await data.items.getAll()).single;
    expect(saved.type, ItemType.task);
    expect(saved.title, 'blorp snorkel');
  });

  testWidgets('low confidence asks the AI and uses its answer', (tester) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    final ai = FakeAiService(
      result: const ParseResult(
        type: ParseType.event,
        title: 'Badminton',
        date: LocalDate(2026, 10, 21),
        start: 18 * 60,
        confidence: 0.7,
        origin: ParseOrigin.ai,
      ),
    );
    await data.rules.save(
      RulesDoc(
        markdown: '- No study suggestions after 22:00.\n- I am a night owl.',
        updatedAt: DateTime(2026, 10, 1),
      ),
    );
    await pumpSelaApp(
      tester,
      data: data,
      clock: clock(),
      overrides: [aiServiceProvider.overrideWithValue(ai)],
    );
    await settle(tester);

    await tester.enterText(field, 'blorp snorkel');
    await pressEnter(tester);
    expect(ai.calls, ['blorp snorkel']);
    // Only the rule lines Sela didn't understand go along as context.
    expect(ai.contexts.single.userRules, ['I am a night owl.']);
    expect(find.text('AI'), findsOneWidget);
    expect(find.byKey(const ValueKey('previewNotUnderstood')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await settle(tester);
    final saved = (await data.items.getAll()).single;
    expect(saved.title, 'Badminton');
    expect(saved.startAt, DateTime(2026, 10, 21, 18));
    expect(saved.source, ItemSource.ai);
  });

  testWidgets('chips edit the result before saving', (tester) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    await type(tester, 'tomorrow 9am gym');
    await tester.tap(find.byKey(const ValueKey('chip-venue')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('askTextField')),
      'UniGym',
    );
    await tester.tap(find.byKey(const ValueKey('askTextOk')));
    await settle(tester);
    expect(find.text('UniGym'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('chip-type')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('pick-task')));
    await settle(tester);
    // Edited preview: Enter saves it as it is.
    await tester.showKeyboard(field);
    await pressEnter(tester);

    final saved = (await data.items.getAll()).single;
    expect(saved.type, ItemType.task);
    expect(saved.location, 'UniGym');
    expect(saved.dueAt, DateTime(2026, 10, 20, 9));
  });

  testWidgets('"Data Mining batal rabu" cancels Wednesday\'s class', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.schedule.saveSemester(Sample.semester());
    await data.schedule.saveCourse(Sample.course());
    await data.schedule.saveSession(
      Sample.session(id: 's-wed', weekday: 3, startMinutes: 14 * 60),
    );
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    await type(tester, 'Data Mining batal rabu');
    expect(find.text('Class cancelled'), findsOneWidget);
    expect(find.text('SWE403'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await settle(tester);

    final e = (await data.schedule.getExceptions()).single;
    expect(e.kind, ClassExceptionKind.cancelled);
    expect(e.sessionId, 's-wed');
    expect(e.date, const LocalDate(2026, 10, 21));
  });

  testWidgets('a missing time is reported instead of saving', (tester) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.schedule.saveCourse(Sample.course());
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    await type(tester, 'kelas pengganti Data Mining besok');
    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await settle(tester);
    expect(find.text('When should it happen?'), findsOneWidget);
    expect(await data.schedule.getExceptions(), isEmpty);
  });

  testWidgets('Save and Enter while saving do not save twice', (tester) async {
    useTallScreen(tester);
    final data = _GatedData();
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    await type(tester, 'meeting 10-12 sabtu @library');
    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await tester.pump();
    // The first save is still running: more taps and Enter are ignored.
    await tester.tap(
      find.byKey(const ValueKey('previewSave')),
      warnIfMissed: false,
    );
    await tester.showKeyboard(field);
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    data.items.gate.complete();
    await settle(tester);

    expect(await data.items.getAll(), hasLength(1));
    expect(card, findsNothing);
  });

  testWidgets('switching the type to Expense uses the settings currency', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(
      settings: const AppSettings(onboardingDone: true, currency: 'IDR'),
    );
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    await type(tester, 'beli buku');
    await tester.tap(find.byKey(const ValueKey('chip-type')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('pick-expense')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('chip-amount')));
    await settle(tester);
    expect(find.text('Amount (IDR)'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('askTextField')), '45000');
    await tester.tap(find.byKey(const ValueKey('askTextOk')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await settle(tester);

    final expense = (await data.expenses.getAll()).single;
    expect(expense.currency, 'IDR');
    expect(expense.amountMinor, 45000);
  });
}

/// An item repository whose saves wait for [gate].
class _GatedItemRepository extends FakeItemRepository {
  final gate = Completer<void>();

  @override
  Future<void> save(Item item) async {
    await gate.future;
    return super.save(item);
  }
}

class _GatedData extends FakeData {
  _GatedData() : super(settings: const AppSettings(onboardingDone: true));

  final _gated = _GatedItemRepository();

  @override
  _GatedItemRepository get items => _gated;
}
