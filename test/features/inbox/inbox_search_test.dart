import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/items/widgets/done_check.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';

final now = DateTime(2026, 11, 17, 10);
Item task(String id, String title, {DateTime? due}) => Item(
  id: id,
  type: ItemType.task,
  title: title,
  createdAt: now,
  updatedAt: now,
  dueAt: due,
);

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key)).last;
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  for (final onlyOccurrence in [true, false]) {
    testWidgets(
      'ticket delete scope $onlyOccurrence supports Cancel and Undo on a small screen',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final data = FakeData(
          settings: const AppSettings(onboardingDone: true),
        );
        final item =
            task(
              'scoped',
              'Review the complete big data report for the next group meeting',
              due: DateTime(2026, 11, 17, 23, 59),
            ).copyWith(
              repeat: const TaskRepeat(
                kind: RepeatKind.daily,
                anchor: LocalDate(2026, 11, 17),
              ),
            );
        await data.items.save(item);
        await pumpSelaApp(tester, data: data, clock: FakeClock(now));
        await tester.tap(find.widgetWithText(NavigationDestination, 'Tasks'));
        await settle(tester);
        await tester.tap(find.text(item.title));
        await settle(tester);
        await tapKey(tester, 'itemDelete');
        await tester.tap(find.text('Cancel').last);
        await settle(tester);
        expect(await data.items.getById(item.id), item);
        await tapKey(tester, 'itemDelete');
        await tapKey(
          tester,
          onlyOccurrence ? 'deleteOccurrence' : 'deleteFollowing',
        );
        final saved = await data.items.getById(item.id);
        if (onlyOccurrence) {
          expect(saved!.dueAt, DateTime(2026, 11, 18, 23, 59));
          expect(saved.repeat, item.repeat);
        } else {
          expect(saved, isNull);
        }
        await tester.tap(find.text('Undo'));
        await settle(tester);
        expect(await data.items.getById(item.id), item);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('red stamp deletes a task from its editor and Undo restores it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    final item = task('delete-stamp', 'Check delete stamp');
    await data.items.save(item);
    await pumpSelaApp(tester, data: data, clock: FakeClock(now));
    expect(tester.takeException(), isNull, reason: 'initial Today');
    await tester.tap(find.widgetWithText(NavigationDestination, 'Tasks'));
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'Tasks list');
    await tester.tap(find.text(item.title));
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'task editor');
    await tapKey(tester, 'itemDelete');
    expect(await data.items.getById(item.id), isNull);
    expect(find.byKey(const ValueKey('editorSave')), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(await data.items.getById(item.id), item);
    await tester.tap(find.text(item.title));
    await settle(tester);
    await tapKey(tester, 'itemDelete');
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(SnackBar), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SnackBar), findsNothing);
    expect(await data.items.getById(item.id), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('enabling repeat uses the newly selected due date', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      task('edited', 'Review edited date', due: DateTime(2026, 11, 17, 23, 59)),
    );
    await pumpSelaApp(tester, data: data, clock: FakeClock(now));
    await tester.tap(find.widgetWithText(NavigationDestination, 'Tasks'));
    await settle(tester);
    await tester.tap(find.text('Review edited date'));
    await settle(tester);
    await tapKey(tester, 'itemDate');
    await tester.tap(find.text('20').last);
    await tester.tap(find.byKey(const ValueKey('datePickerConfirm')));
    await settle(tester);
    await tapKey(tester, 'itemRepeat');
    await tapKey(tester, 'repeatKind-daily');
    await tapKey(tester, 'editorSave');
    await tapKey(tester, 'editorSave');
    final saved = (await data.items.getById('edited'))!;
    expect(saved.dueAt, DateTime(2026, 11, 20, 23, 59));
    expect(saved.repeat!.anchor, const LocalDate(2026, 11, 20));
  });
  testWidgets('an undated task can start repeating today', (tester) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(task('undated', 'Read a chapter'));
    await pumpSelaApp(tester, data: data, clock: FakeClock(now));
    await tester.tap(find.widgetWithText(NavigationDestination, 'Tasks'));
    await settle(tester);
    await tester.tap(find.text('Read a chapter'));
    await settle(tester);
    await tapKey(tester, 'itemRepeat');
    await tapKey(tester, 'repeatKind-daily');
    await tapKey(tester, 'editorSave');
    await tapKey(tester, 'editorSave');
    final saved = (await data.items.getById('undated'))!;
    expect(saved.dueAt, DateTime(2026, 11, 17, 23, 59));
    expect(saved.repeat!.kind, RepeatKind.daily);
  });

  for (final action in ['disable repeat', 'change to event']) {
    testWidgets('$action preserves the scheduled work date', (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await data.items.save(
        task(
          'scheduled',
          'Review chapter',
          due: DateTime(2026, 11, 20, 23, 59),
        ).copyWith(
          startAt: DateTime(2026, 11, 18, 13),
          endAt: DateTime(2026, 11, 18, 15),
          repeat: const TaskRepeat(
            kind: RepeatKind.weekly,
            anchor: LocalDate(2026, 11, 20),
            weekdays: [5],
          ),
        ),
      );
      await pumpSelaApp(tester, data: data, clock: FakeClock(now));
      await tester.tap(find.widgetWithText(NavigationDestination, 'Tasks'));
      await settle(tester);
      await tester.tap(find.text('Review chapter'));
      await settle(tester);
      if (action == 'disable repeat') {
        await tapKey(tester, 'itemRepeat');
        await tapKey(tester, 'repeatKind-none');
        await tapKey(tester, 'editorSave');
      } else {
        await tapKey(tester, 'itemType-event');
      }
      await tapKey(tester, 'editorSave');
      final saved = (await data.items.getById('scheduled'))!;
      expect(saved.repeat, isNull);
      if (action == 'disable repeat') {
        expect(saved.startAt, isNull);
        expect(saved.sessions.single.startAt, DateTime(2026, 11, 18, 13));
        expect(saved.sessions.single.endAt, DateTime(2026, 11, 18, 15));
      } else {
        expect(saved.startAt, DateTime(2026, 11, 18, 13));
        expect(saved.endAt, DateTime(2026, 11, 18, 15));
      }
      expect(
        saved.dueAt,
        action == 'disable repeat' ? DateTime(2026, 11, 20, 23, 59) : isNull,
      );
    });
  }

  testWidgets(
    'Today opens the Tasks tab; undated completion has Undo and history',
    (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await data.items.save(task('read', 'Read the library book'));
      await pumpSelaApp(tester, data: data, clock: FakeClock(now));
      await tapKey(tester, 'todayAllTasks');
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      expect(find.widgetWithText(AppBar, 'Tasks'), findsOneWidget);
      await tapKey(tester, 'inboxFilter-undated');
      expect(find.text('Read the library book'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('task-read')),
          matching: find.byType(DoneCheck),
        ),
      );
      await settle(tester);
      expect((await data.items.getById('read'))!.done, isTrue);
      expect(find.text('No undated tasks.'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);
      expect((await data.items.getById('read'))!.done, isFalse);
      await tapKey(tester, 'inboxFilter-done');
      expect(find.text('Completed tasks will appear here.'), findsOneWidget);
    },
  );

  testWidgets(
    'repeat editor saves selected weekdays and normalizes the first date',
    (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await data.items.save(
        task('review', 'Review lecture', due: DateTime(2026, 11, 17, 23, 59)),
      );
      await pumpSelaApp(tester, data: data, clock: FakeClock(now));
      await tester.tap(find.widgetWithText(NavigationDestination, 'Tasks'));
      await settle(tester);
      await tester.tap(find.text('Review lecture'));
      await settle(tester);
      await tapKey(tester, 'itemRepeat');
      await tapKey(tester, 'repeatKind-weekly');
      await tapKey(tester, 'repeatDay-2'); // Remove the original Tuesday.
      await tapKey(tester, 'repeatDay-5');
      await tapKey(tester, 'editorSave'); // Done in the nested Repeat sheet.
      await tapKey(tester, 'editorSave');
      final saved = (await data.items.getById('review'))!;
      expect(saved.repeat!.kind, RepeatKind.weekly);
      expect(saved.repeat!.weekdays, [5]);
      expect(saved.dueAt, DateTime(2026, 11, 20, 23, 59));
    },
  );

  testWidgets(
    'global search filters by type and keeps the query after an editor closes',
    (tester) async {
      final data = FakeData(settings: const AppSettings(onboardingDone: true));
      await data.items.save(task('fyp', 'Finish FYP outline'));
      await data.items.save(
        Item(
          id: 'note',
          type: ItemType.note,
          title: 'FYP ideas',
          body: 'Campus interviews',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await data.items.save(
        Item(
          id: 'event',
          type: ItemType.event,
          title: 'FYP supervision',
          startAt: DateTime(2026, 11, 19, 10),
          createdAt: now,
          updatedAt: now,
        ),
      );
      await pumpSelaApp(tester, data: data, clock: FakeClock(now));
      await tapKey(tester, 'todaySearch');
      await tester.enterText(
        find.byKey(const ValueKey('globalSearchField')),
        'FYP',
      );
      await settle(tester);
      expect(find.text('3 results'), findsOneWidget);
      await tapKey(tester, 'searchScope-task');
      expect(find.byKey(const ValueKey('searchResult-fyp')), findsOneWidget);
      expect(find.byKey(const ValueKey('searchResult-note')), findsNothing);
      await tapKey(tester, 'searchResult-fyp');
      await tester.ensureVisible(find.text('Cancel'));
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(find.byKey(const ValueKey('editorSave')), findsNothing);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('globalSearchField')))
            .controller!
            .text,
        'FYP',
      );
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const ValueKey('searchScope-task')))
            .selected,
        isTrue,
      );
      await tester.enterText(
        find.byKey(const ValueKey('globalSearchField')),
        'no matching item',
      );
      await settle(tester);
      expect(find.text('No matches. Try another word.'), findsOneWidget);
    },
  );
}
