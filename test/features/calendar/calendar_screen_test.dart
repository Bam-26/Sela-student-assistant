import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/features/calendar/screens/day_screen.dart';
import 'package:sela/features/items/widgets/item_editor_sheet.dart';
import 'package:sela/features/schedule/widgets/class_occurrence_sheet.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/sample_data.dart';

Finder navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Week 5 of Sept 2026: SWE403 Mon 08–10 and SWE407 Sat 09–15.
Future<FakeData> schedule({
  Set<int> studyDays = const {1, 2, 3, 4, 5, 6},
}) async {
  final data = FakeData(
    settings: AppSettings(onboardingDone: true, studyDays: studyDays),
  );
  final s = data.schedule;
  await s.saveSemester(Sample.semester());
  await s.saveCourse(Sample.course());
  await s.saveCourse(
    Sample.course(id: 'c-407', code: 'SWE407').copyWith(colorIndex: 4),
  );
  await s.saveSession(Sample.session());
  await s.saveSession(
    Sample.session(
      id: 's-407',
      courseId: 'c-407',
      weekday: 6,
      startMinutes: 9 * 60,
    ).copyWith(endMinutes: 15 * 60),
  );
  return data;
}

Future<void> openCalendar(WidgetTester tester, FakeData data) async {
  useTallScreen(tester);
  await pumpSelaApp(
    tester,
    data: data,
    clock: FakeClock(DateTime(2026, 10, 19, 9, 30)),
  );
  await settle(tester);
  await tester.tap(navLabel('Calendar'));
  await settle(tester);
}

void main() {
  testWidgets(
    'week view: Saturday column with SWE407 when Sat is a study day',
    (tester) async {
      await openCalendar(tester, await schedule());

      expect(find.text('October 2026'), findsOneWidget);
      expect(find.byKey(const ValueKey('calendarWeekLabel')), findsOneWidget);
      expect(find.text('Week 5'), findsOneWidget);
      expect(find.byKey(const ValueKey('week-day-2026-10-24')), findsOneWidget);
      expect(find.byKey(const ValueKey('week-day-2026-10-25')), findsNothing);
      expect(find.text('Sat'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('week-block-SWE407-2026-10-24-540-normal')),
        findsOneWidget,
      );
      expect(find.textContaining('SWE407'), findsOneWidget);
      // Now: the time in the hour column, a bold line over today's column.
      final line = find.byKey(const ValueKey('weekNowLine'));
      expect(line, findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('weekNowTime')),
          matching: find.text('09:30'),
        ),
        findsOneWidget,
      );
      final monday = tester.getRect(
        find.byKey(const ValueKey('week-empty-2026-10-19')),
      );
      expect(tester.getRect(line).left, closeTo(monday.left, 1));
      expect(tester.getRect(line).width, closeTo(monday.width, 1));
    },
  );

  testWidgets('week view: Mon–Fri hides Saturday until "All days"', (
    tester,
  ) async {
    await openCalendar(tester, await schedule(studyDays: {1, 2, 3, 4, 5}));

    expect(find.byKey(const ValueKey('week-day-2026-10-24')), findsNothing);
    expect(find.textContaining('SWE407'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('allDaysChip')));
    await settle(tester);
    expect(find.byKey(const ValueKey('week-day-2026-10-24')), findsOneWidget);
    expect(find.byKey(const ValueKey('week-day-2026-10-25')), findsOneWidget);
    expect(find.textContaining('SWE407'), findsOneWidget);
  });

  testWidgets(
    'week view: tap block → occurrence sheet; tap empty → add sheet',
    (tester) async {
      await openCalendar(tester, await schedule());

      await tester.tap(find.textContaining('SWE403'));
      await settle(tester);
      expect(find.byType(ClassOccurrenceSheet), findsOneWidget);
      await tester.tapAt(const Offset(5, 5)); // dismiss the sheet
      await settle(tester);

      // Active hours start 07:00 → 16:00 is 9 hours below the column top.
      final column = tester.getRect(
        find.byKey(const ValueKey('week-empty-2026-10-20')),
      );
      await tester.tapAt(Offset(column.center.dx, column.top + 9 * 56 + 10));
      await settle(tester);
      final sheet = find.byType(ItemEditorSheet);
      expect(sheet, findsOneWidget);
      final draft = tester.widget<ItemEditorSheet>(sheet).initial;
      expect(draft.workSessions!.single.startAt, DateTime(2026, 10, 20, 16));
      expect(draft.workSessions!.single.endAt, DateTime(2026, 10, 20, 17));
      expect(
        draft.date,
        isNull,
      ); // A calendar slot is work time, not a deadline.
    },
  );

  testWidgets('swipe to next week, Today chip jumps back', (tester) async {
    await openCalendar(tester, await schedule());

    await tester.fling(
      find.byKey(const ValueKey('weekPager')),
      const Offset(-600, 0),
      1500,
    );
    await settle(tester);
    expect(find.byKey(const ValueKey('week-day-2026-10-26')), findsOneWidget);
    expect(find.text('Week 6'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('todayChip')));
    await settle(tester);
    expect(find.byKey(const ValueKey('week-day-2026-10-19')), findsOneWidget);
    expect(find.text('Week 5'), findsOneWidget);
  });

  testWidgets('month view: tapping a day opens its Day page', (tester) async {
    final data = await schedule();
    await openCalendar(tester, data);

    await tester.tap(find.text('Month'));
    await settle(tester);
    expect(find.text('October 2026'), findsOneWidget);
    // Leading September days and the week-number gutter.
    expect(find.byKey(const ValueKey('month-day-2026-09-28')), findsOneWidget);
    expect(find.byKey(const ValueKey('month-day-2026-11-01')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('month-day-2026-10-24')));
    await settle(tester);
    expect(find.byType(DayScreen), findsOneWidget);
    expect(find.text('October 24'), findsOneWidget);
    expect(find.text('Week 5 · Sat'), findsOneWidget);
    expect(find.textContaining('SWE407'), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    expect(find.byType(DayScreen), findsNothing);
    expect(find.byKey(const ValueKey('month-day-2026-10-24')), findsOneWidget);
  });

  testWidgets('fits a small phone in both views (no overflow)', (tester) async {
    final data = await schedule();
    await pumpSelaApp(
      tester,
      data: data,
      clock: FakeClock(DateTime(2026, 10, 19, 9, 30)),
      locale: const Locale('id'),
    );
    tester.view.physicalSize = const Size(360, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'today');
    await tester.tap(navLabel('Kalender'));
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'week');
    expect(find.text('Semua hari'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('allDaysChip')));
    await settle(tester);
    expect(tester.takeException(), isNull, reason: 'all days');
    await tester.tap(find.text('Bulan'));
    await settle(tester);
    expect(find.text('Oktober 2026'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'month');
  });
}
