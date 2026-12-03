import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/theme/tokens.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/items/providers.dart';
import 'package:sela/features/today/widgets/day_timeline.dart';
import 'package:sela/features/today/widgets/today_sections.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

const monday = LocalDate(2026, 10, 19);

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Only matches inside the day timeline (the Sela card repeats slot texts).
Finder inTimeline(Finder f) =>
    find.descendant(of: find.byType(DayTimeline), matching: f);

/// Only matches in the scrolling page, not the Sela card (which repeats
/// the task's title).
Finder onPage(Finder f) =>
    find.descendant(of: find.byType(SingleChildScrollView), matching: f);

void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Item task(
  String id,
  String title, {
  DateTime? startAt,
  DateTime? endAt,
  DateTime? dueAt,
}) => Item(
  id: id,
  type: ItemType.task,
  title: title,
  startAt: startAt,
  endAt: endAt,
  dueAt: dueAt,
  createdAt: DateTime(2026, 10, 18),
  updatedAt: DateTime(2026, 10, 18),
);

/// Monday 19 Oct 2026 (week 5): SWE403 08–10, MAT201 10–12 (cancelled),
/// SWE401 12–14.
Future<FakeData> mondaySchedule() async {
  final data = FakeData(settings: const AppSettings(onboardingDone: true));
  final s = data.schedule;
  await s.saveSemester(Sample.semester());
  await s.saveCourse(Sample.course());
  await s.saveCourse(
    Sample.course(id: 'c-401', code: 'SWE401').copyWith(title: 'Architecture'),
  );
  await s.saveCourse(
    Sample.course(id: 'c-201', code: 'MAT201').copyWith(title: 'Statistics'),
  );
  await s.saveSession(Sample.session());
  await s.saveSession(
    Sample.session(id: 's-201', courseId: 'c-201', startMinutes: 10 * 60),
  );
  await s.saveSession(
    Sample.session(id: 's-401', courseId: 'c-401', startMinutes: 12 * 60),
  );
  await s.saveException(
    const ClassException(
      id: 'x-1',
      sessionId: 's-201',
      courseId: 'c-201',
      date: monday,
      kind: ClassExceptionKind.cancelled,
    ),
  );
  return data;
}

void main() {
  testWidgets('now marker stays above an ongoing task until its end time', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      task(
        'active',
        'Tugas big data',
        startAt: DateTime(2026, 12, 2, 12, 10),
        endAt: DateTime(2026, 12, 2, 12, 40),
      ),
    );
    await data.items.save(
      Item(
        id: 'lunch',
        type: ItemType.event,
        title: 'Lunch',
        startAt: DateTime(2026, 12, 2, 12, 40),
        endAt: DateTime(2026, 12, 2, 13, 10),
        createdAt: DateTime(2026, 12, 2),
        updatedAt: DateTime(2026, 12, 2),
      ),
    );
    final clock = FakeClock(DateTime(2026, 12, 2, 12, 11));
    await pumpSelaApp(tester, data: data, clock: clock);
    await settle(tester);
    final line = find.byKey(const ValueKey('nowLine'));
    final work = inTimeline(find.text('Tugas big data'));
    final lunch = inTimeline(find.text('Lunch'));
    double y(Finder f) => tester.getTopLeft(f).dy;
    expect(y(line), lessThan(y(work)));
    clock.set(DateTime(2026, 12, 2, 12, 39));
    await tester.pump(const Duration(minutes: 1));
    expect(y(line), lessThan(y(work)));
    clock.set(DateTime(2026, 12, 2, 12, 40));
    await tester.pump(const Duration(minutes: 1));
    expect(y(line), greaterThan(y(work)));
    expect(y(line), lessThan(y(lunch)));
    clock.set(DateTime(2026, 12, 2, 13, 10));
    await tester.pump(const Duration(minutes: 1));
    expect(y(line), greaterThan(y(lunch)));
  });

  for (final late in [false, true]) {
    testWidgets(
      'Today shows only the populated ${late ? 'Overdue' : 'Due soon'} section',
      (tester) async {
        final data = FakeData(
          settings: const AppSettings(onboardingDone: true),
        );
        await data.items.save(
          task(
            'only',
            'Only deadline',
            dueAt: late
                ? DateTime(2026, 10, 19, 8)
                : DateTime(2026, 10, 20, 23, 59),
          ),
        );
        await pumpSelaApp(tester, data: data);
        await settle(tester);
        expect(
          find.byKey(
            ValueKey(late ? 'todayOverdueTitle' : 'todayDueSoonTitle'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(
            ValueKey(late ? 'todayDueSoonTitle' : 'todayOverdueTitle'),
          ),
          findsNothing,
        );
        expect(find.text('Unscheduled today'), findsNothing);
        expect(find.byKey(const ValueKey('due-only')), findsOneWidget);
      },
    );
  }
  for (final theme in [AppThemeMode.light, AppThemeMode.dark]) {
    testWidgets(
      'deadline tickets use a left date stub and open the editor ($theme)',
      (tester) async {
        tester.view.physicalSize = const Size(320, 900);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final data = FakeData(
          settings: AppSettings(onboardingDone: true, themeMode: theme),
        );
        const title =
            'Submit the complete big data assignment and supporting report';
        await data.items.save(
          task('deadline', title, dueAt: DateTime(2026, 10, 21, 23, 59)),
        );
        await data.items.save(
          task('late', 'Overdue report', dueAt: DateTime(2026, 10, 18, 23, 59)),
        );
        await pumpSelaApp(tester, data: data);
        await settle(tester);
        final ticket = find.byKey(const ValueKey('due-deadline'));
        final label = find.descendant(of: ticket, matching: find.text(title));
        final date = find.descendant(of: ticket, matching: find.text('21'));
        expect(
          tester.getTopLeft(date).dx,
          lessThan(tester.getTopLeft(label).dx),
        );
        expect(tester.getSize(ticket).width, greaterThan(280));
        expect(tester.widget<Text>(label).style?.fontFamily, selaDisplayFamily);
        expect(find.text('Due in 2 days'), findsOneWidget);
        expect(find.text('Overdue · 1 day'), findsOneWidget);
        expect(
          tester.getTopLeft(find.byKey(const ValueKey('todayOverdueTitle'))).dy,
          lessThan(
            tester.getTopLeft(find.byKey(const ValueKey('due-late'))).dy,
          ),
        );
        expect(
          tester.getTopLeft(find.byKey(const ValueKey('due-late'))).dy,
          lessThan(
            tester
                .getTopLeft(find.byKey(const ValueKey('todayDueSoonTitle')))
                .dy,
          ),
        );
        expect(
          tester.getTopLeft(find.byKey(const ValueKey('todayDueSoonTitle'))).dy,
          lessThan(tester.getTopLeft(ticket).dy),
        );
        await tester.ensureVisible(label);
        await tester.tap(label);
        await settle(tester);
        expect(
          tester
              .widget<TextField>(find.byKey(const ValueKey('itemTitle')))
              .controller
              ?.text,
          title,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'empty Today hides the unscheduled heading and collection links',
    (tester) async {
      await pumpSelaApp(tester);
      await settle(tester);
      expect(find.text('Unscheduled today'), findsNothing);
      expect(find.byKey(const ValueKey('todayAllTasks')), findsNothing);
      expect(find.byKey(const ValueKey('todayUndated')), findsNothing);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Tasks'));
      await settle(tester);
      expect(find.widgetWithText(AppBar, 'Tasks'), findsOneWidget);
    },
  );

  testWidgets('undated tasks have a shortcut without the unscheduled heading', (
    tester,
  ) async {
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(task('undated', 'Read a chapter'));
    await pumpSelaApp(tester, data: data);
    await settle(tester);
    expect(find.text('Unscheduled today'), findsNothing);
    expect(find.byKey(const ValueKey('todayUndated')), findsOneWidget);
  });
  testWidgets('timeline: classes in order, cancelled, free slot, now-line', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = await mondaySchedule();
    await pumpSelaApp(
      tester,
      data: data,
      clock: FakeClock(DateTime(2026, 10, 19, 9)),
    );
    await settle(tester);

    expect(find.text('Week 5 · Mon'), findsOneWidget);

    final a = find.text('Data Mining');
    final c = find.text('Statistics');
    final b = find.text('Architecture');
    expect(a, findsOneWidget);
    expect(c, findsOneWidget);
    expect(b, findsOneWidget);
    double y(Finder f) => tester.getTopLeft(f).dy;
    expect(y(a), lessThan(y(c)));
    expect(y(c), lessThan(y(b)));

    expect(
      tester.widget<Text>(c).style?.decoration,
      TextDecoration.lineThrough,
    );
    expect(
      tester.widget<Text>(a).style?.decoration,
      isNot(TextDecoration.lineThrough),
    );
    expect(find.text('Cancelled'), findsOneWidget);

    // The cancelled class frees 10–12; 14:00 onwards is free too.
    expect(inTimeline(find.textContaining('Free 10:00–12:00')), findsOneWidget);
    expect(inTimeline(find.text('Free 10:00–12:00 · 2h')), findsOneWidget);
    expect(inTimeline(find.textContaining('Free 14:00–23:00')), findsOneWidget);

    // Now stays above the ongoing 08:00–10:00 class until it ends.
    final nowLine = find.byKey(const ValueKey('nowLine'));
    expect(nowLine, findsOneWidget);
    expect(y(nowLine), lessThan(y(a)));
    expect(y(nowLine), lessThan(y(c)));
  });

  testWidgets('swipe finishes only the work session and supports Undo', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      task(
        'read',
        'Read paper',
        startAt: DateTime(2026, 10, 19, 15),
        endAt: DateTime(2026, 10, 19, 16),
      ),
    );
    await pumpSelaApp(tester, data: data);
    await settle(tester);

    expect(find.text('Read paper'), findsOneWidget);
    await tester.drag(find.text('Read paper'), const Offset(600, 0));
    await settle(tester);

    final saved = await data.items.getById('read');
    expect(saved!.done, isFalse);
    expect(saved.doneAt, isNull);
    expect(saved.sessions.single.done, isTrue);
    // Still on the timeline, now struck through.
    expect(
      tester.widget<Text>(find.text('Read paper')).style?.decoration,
      TextDecoration.lineThrough,
    );
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect((await data.items.getById('read'))!.sessions.single.done, isFalse);
  });

  testWidgets('long-press → Move to tomorrow changes the date', (tester) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      task('form', 'Submit form', dueAt: DateTime(2026, 10, 19, 23, 59)),
    );
    await pumpSelaApp(tester, data: data);
    await settle(tester);

    expect(find.text('Unscheduled today'), findsOneWidget);
    await tester.longPress(onPage(find.text('Submit form')));
    await settle(tester);
    await tester.tap(find.text('Move to tomorrow'));
    await settle(tester);

    final saved = await data.items.getById('form');
    expect(saved!.dueAt, DateTime(2026, 10, 20, 23, 59));
    expect(find.byType(UnscheduledList), findsNothing);
    expect(find.text('Unscheduled today'), findsNothing);
    expect(find.text('Moved to tomorrow'), findsOneWidget);
    // Due tomorrow → it now shows as a Due soon ticket.
    expect(find.byKey(const ValueKey('due-form')), findsOneWidget);
  });

  testWidgets('swiping an unscheduled task marks it done', (tester) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await data.items.save(
      task('form', 'Submit form', dueAt: DateTime(2026, 10, 19, 23, 59)),
    );
    await pumpSelaApp(tester, data: data);
    await settle(tester);

    await tester.drag(onPage(find.text('Submit form')), const Offset(600, 0));
    await settle(tester);
    expect((await data.items.getById('form'))!.done, isTrue);
  });

  testWidgets('+ opens the manual sheet; a timed event lands on the timeline', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = FakeData(settings: const AppSettings(onboardingDone: true));
    await pumpSelaApp(tester, data: data);
    await settle(tester);
    expect(find.textContaining('A fresh start'), findsOneWidget);
    expect(find.text("What's on your mind?"), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('addButton')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('itemType-event')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const ValueKey('itemTitle')),
      'Club meeting',
    );
    await tester.tap(find.byKey(const ValueKey('editorSave')));
    await settle(tester);

    final saved = (await data.items.getAll()).single;
    expect(saved.type, ItemType.event);
    expect(saved.title, 'Club meeting');
    // Default time: the next full hour after 09:00.
    expect(saved.startAt, DateTime(2026, 10, 19, 10));
    expect(saved.endAt, DateTime(2026, 10, 19, 11));
    expect(find.text('Club meeting'), findsOneWidget);
    expect(find.textContaining('A fresh start'), findsNothing);
  });

  testWidgets('tapping a class opens the occurrence sheet', (tester) async {
    useTallScreen(tester);
    final data = await mondaySchedule();
    await pumpSelaApp(tester, data: data);
    await settle(tester);

    await tester.tap(find.text('Architecture'));
    await settle(tester);
    expect(find.text('Cancel this week'), findsOneWidget);
    await tester.tap(find.text('Cancel this week'));
    await settle(tester);
    expect(find.text('Cancelled'), findsNWidgets(2));
  });

  testWidgets('Indonesian labels and a moved class with its new slot', (
    tester,
  ) async {
    useTallScreen(tester);
    final data = await mondaySchedule();
    await data.schedule.saveException(
      const ClassException(
        id: 'x-2',
        sessionId: 'session-1',
        courseId: 'course-swe403',
        date: monday,
        kind: ClassExceptionKind.rescheduled,
        newDate: monday,
        newStartMinutes: 16 * 60,
        newEndMinutes: 18 * 60,
        newVenue: 'B2-101',
      ),
    );
    await pumpSelaApp(tester, data: data, locale: const Locale('id'));
    await settle(tester);

    expect(find.text('Minggu 5 · Sen'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    // Original 08:00 struck through + the new 16:00 copy, both "Pindah".
    expect(find.text('Pindah'), findsNWidgets(2));
    expect(find.textContaining('Pindah ke'), findsOneWidget);
    expect(find.textContaining('Pindahan dari'), findsOneWidget);
    expect(find.textContaining('B2-101'), findsWidgets);
    expect(
      inTimeline(find.textContaining('Kosong 09:00–12:00')),
      findsOneWidget,
    );
    expect(find.text('Cerita apa saja ke Sela…'), findsOneWidget);
  });

  testWidgets('a failing data stream shows an error; Try again recovers', (
    tester,
  ) async {
    var fail = true;
    await pumpSelaApp(
      tester,
      overrides: [
        itemsProvider.overrideWith(
          (ref) => fail
              ? Stream<List<Item>>.error(StateError('db'))
              : Stream.value(const <Item>[]),
        ),
      ],
    );
    await settle(tester);
    expect(find.byKey(const ValueKey('loadError')), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.byKey(const ValueKey('loadError')), findsNothing);
    expect(find.text('Morning!'), findsOneWidget);
  });
}
