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
import 'package:sela/features/items/widgets/item_editor_sheet.dart';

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
  testWidgets(
    'overnight party preserves end through preview, save and title edit',
    (tester) async {
      useTallScreen(tester);
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await pumpSelaApp(
        tester,
        data: data,
        clock: FakeClock(DateTime(2026, 12, 2, 10)),
      );
      await type(tester, 'PARTY JAM 22 SAMPE 2 PAGI');
      expect(find.text('22:00–02:00 (+1)'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('previewSave')));
      await settle(tester);
      final saved = (await data.items.getAll()).single;
      expect(saved.endAt, DateTime(2026, 12, 3, 2));
      await tester.pump(const Duration(seconds: 4));
      final context = tester.element(field);
      unawaited(showItemEditor(context, item: saved));
      await settle(tester);
      await tester.enterText(
        find.byKey(const ValueKey('itemTitle')),
        'Party updated',
      );
      final save = find.byKey(const ValueKey('editorSave'));
      await tester.ensureVisible(save);
      await settle(tester);
      await tester.tap(save);
      await settle(tester);
      final edited = (await data.items.getAll()).single;
      expect(edited.title, 'Party updated');
      expect(edited.startAt, saved.startAt);
      expect(edited.endAt, saved.endAt);
      expect(tester.takeException(), isNull);
    },
  );
  for (final month in ['Desember', 'descember']) {
    testWidgets('repeat end date $month survives preview Edit and Save', (
      tester,
    ) async {
      useTallScreen(tester);
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await pumpSelaApp(
        tester,
        data: data,
        clock: FakeClock(DateTime(2026, 12, 2, 10)),
      );
      await type(tester, 'tugas baca setiap hari sampai 20 $month 2026');
      expect(find.textContaining('Last date:'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('previewEdit')));
      await settle(tester);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('itemRepeat')),
          matching: find.textContaining('Last date:'),
        ),
        findsOneWidget,
      );
      final save = find.byKey(const ValueKey('editorSave'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await settle(tester);
      final item = (await data.items.getAll()).single;
      expect(item.title, 'tugas baca');
      expect(item.repeat?.until, const LocalDate(2026, 12, 20));
      expect(item.repeat?.after(const LocalDate(2026, 12, 20)), isNull);
    });
  }

  testWidgets(
    'long preview titles wrap beside the right stamp and remain editable',
    (tester) async {
      tester.view.physicalSize = const Size(320, 900);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpSelaApp(tester, clock: clock());
      const title =
          'tugas analisis big data dan revisi laporan eksperimen untuk presentasi kelompok';
      await type(tester, '$title tiap Kamis');
      final titleButton = find.byKey(const ValueKey('chip-title'));
      final stamp = find.byKey(const ValueKey('chip-type'));
      expect(
        tester.getTopLeft(stamp).dx,
        greaterThan(tester.getTopRight(titleButton).dx),
      );
      final titleText = tester.widget<Text>(find.text(title));
      expect(titleText.maxLines, isNull);
      expect(titleText.overflow, isNot(TextOverflow.ellipsis));
      expect(
        find.byKey(const ValueKey('previewHeaderPerforation')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('previewFooterPerforation')),
        findsOneWidget,
      );
      await tester.ensureVisible(titleButton);
      await tester.tap(titleButton);
      await settle(tester);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('askTextField')))
            .controller
            ?.text,
        title,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('recurrence survives preview Edit and Save for task and event', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);
    for (final input in [
      'tugas big data setiap Kamis',
      'rapat every Thursday jam 14',
    ]) {
      await type(tester, input);
      expect(find.byKey(const ValueKey('chip-repeat')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('previewEdit')));
      await settle(tester);
      expect(find.byKey(const ValueKey('itemRepeat')), findsOneWidget);
      final save = find.byKey(const ValueKey('editorSave'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await settle(tester);
    }
    final items = await data.items.getAll();
    expect(items, hasLength(2));
    expect(items.every((item) => item.repeat?.weekdays.single == 4), isTrue);
    expect(items.map((item) => item.type).toSet(), {
      ItemType.task,
      ItemType.event,
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('Edit preserves the parsed course and place', (tester) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.schedule.saveCourse(Sample.course());
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);
    await type(tester, 'meeting SWE403 besok 14:00 di A3-204');
    await tester.tap(find.text('Edit'));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('itemTitle')),
      'Updated meeting',
    );
    final save = find.byKey(const ValueKey('editorSave'));
    await tester.ensureVisible(save);
    await tester.pump();
    await tester.tap(save);
    await settle(tester);
    final saved = (await data.items.getAll()).single;
    expect(saved.title, 'Updated meeting');
    expect(saved.courseId, Sample.course().id);
    expect(saved.location, 'A3-204');
  });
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

  testWidgets('saving from the input closes the keyboard', (tester) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);
    bool fieldFocused() => tester
        .widget<EditableText>(
          find.descendant(of: field, matching: find.byType(EditableText)),
        )
        .focusNode
        .hasFocus;

    await type(tester, 'meeting 10-12 sabtu @library');
    expect(fieldFocused(), isTrue);
    await tester.tap(find.byKey(const ValueKey('previewSave')));
    await settle(tester);
    expect((await data.items.getAll()), hasLength(1));
    expect(fieldFocused(), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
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

  testWidgets('a task with no course shows "+ Add" and can pick one', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.schedule.saveCourse(Sample.course());
    await pumpSelaApp(tester, data: data, clock: clock());
    await settle(tester);

    // "data" alone must not pick Data Mining.
    await type(tester, 'tugas big data besok');
    final course = find.byKey(const ValueKey('chip-course'));
    expect(course, findsOneWidget);
    expect(
      find.descendant(of: course, matching: find.text('+ Add')),
      findsOneWidget,
    );

    await tester.tap(course);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('pickCourse-course-swe403')));
    await settle(tester);
    expect(
      find.descendant(of: course, matching: find.text('SWE403')),
      findsOneWidget,
    );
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
