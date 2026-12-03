import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/briefing_composer.dart';
import 'package:sela/domain/engines/recurrence_engine.dart';
import 'package:sela/domain/engines/reminder_planner.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/planned_notification.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';

import 'fixture_schedule.dart';

const _settings = AppSettings(
  studyDays: {1, 2, 3, 4, 5, 6},
  onboardingDone: true,
);

final _created = DateTime(2026, 10, 1);

List<PlannedNotification> _plan(
  DateTime now, {
  AppSettings settings = _settings,
  List<ClassException> exceptions = const [],
  List<Item> items = const [],
}) => planNotifications(
  now: now,
  settings: settings,
  composer: BriefingComposer(
    engine: RecurrenceEngine(
      semester: FixtureSchedule.semester,
      courses: FixtureSchedule.courses,
      sessions: FixtureSchedule.sessions,
      exceptions: exceptions,
    ),
    items: items,
  ),
);

Iterable<PlannedNotification> _on(
  List<PlannedNotification> plan,
  LocalDate date,
  NotificationChannel channel,
) => plan.where(
  (n) => n.channel == channel && LocalDate.fromDateTime(n.at) == date,
);

void main() {
  test('master notification switch suppresses all reminders', () {
    final now = DateTime(2026, 10, 19, 6);
    expect(_plan(now), isNotEmpty);
    expect(
      _plan(now, settings: _settings.copyWith(notificationsEnabled: false)),
      isEmpty,
    );
  });
  test('recurring events have distinct reminders and daily briefing facts', () {
    final start = DateTime(2026, 10, 19, 14);
    final item = Item(
      id: 'repeat-event',
      type: ItemType.event,
      title: 'Daily standup',
      startAt: start,
      endAt: start.add(const Duration(hours: 1)),
      createdAt: start,
      updatedAt: start,
      repeat: const TaskRepeat(
        kind: RepeatKind.daily,
        anchor: LocalDate(2026, 10, 19),
        until: LocalDate(2026, 10, 21),
      ),
    );
    final plan = _plan(DateTime(2026, 10, 19, 6), items: [item]);
    final reminders = plan
        .where((n) => n.channel == NotificationChannel.tasks)
        .toList();
    expect(reminders, hasLength(3));
    expect(reminders.map((n) => n.id).toSet(), hasLength(3));
    expect(reminders.last.at, DateTime(2026, 10, 21, 13, 45));
  });
  // Monday of week 7 (19 Oct 2026), 06:00: SWE403 08:00–10:00 today.
  final mon = FixtureSchedule.day(7, 1);
  final early = mon.toDateTime(6 * 60);

  test('class reminder 15 min before', () {
    final classes = _on(_plan(early), mon, NotificationChannel.classes);
    expect(classes.map((n) => n.at), [mon.toDateTime(7 * 60 + 45)]);
    expect(classes.single.title, 'SWE403 in 15 min');
    expect(classes.single.payload, NotificationPayload.today);
  });

  test('uses the configured lead time; 0 turns class reminders off', () {
    final ten = _plan(
      early,
      settings: _settings.copyWith(classReminderMinutes: 10),
    );
    expect(_on(ten, mon, NotificationChannel.classes).single.at.minute, 50);
    final off = _plan(
      early,
      settings: _settings.copyWith(classReminderMinutes: 0),
    );
    expect(off.where((n) => n.channel == NotificationChannel.classes), isEmpty);
  });

  test('cancelled class → no reminder', () {
    final plan = _plan(
      early,
      exceptions: [
        ClassException(
          id: 'x',
          sessionId: 's1',
          courseId: 'c-swe403',
          date: mon,
          kind: ClassExceptionKind.cancelled,
        ),
      ],
    );
    expect(_on(plan, mon, NotificationChannel.classes), isEmpty);
  });

  test('rescheduled class → reminder at the new time and room', () {
    final wed = mon.addDays(2);
    final plan = _plan(
      early,
      exceptions: [
        ClassException(
          id: 'x',
          sessionId: 's1',
          courseId: 'c-swe403',
          date: mon,
          kind: ClassExceptionKind.rescheduled,
          newDate: wed,
          newStartMinutes: 14 * 60,
          newEndMinutes: 16 * 60,
          newVenue: 'B2-101',
        ),
      ],
    );
    expect(_on(plan, mon, NotificationChannel.classes), isEmpty);
    final onWed = _on(plan, wed, NotificationChannel.classes).toList();
    final moved = onWed.firstWhere((n) => n.title.startsWith('SWE403'));
    expect(moved.at, wed.toDateTime(13 * 60 + 45));
    expect(moved.body, contains('B2-101'));
    expect(moved.body, contains('moved'));
  });

  test('Saturday class included when Saturday is a study day', () {
    final sat = mon.addDays(5);
    final classes = _on(_plan(early), sat, NotificationChannel.classes);
    expect(classes.single.title, 'SWE407 in 15 min');
    expect(classes.single.at, sat.toDateTime(8 * 60 + 45));
  });

  test('briefings at the configured times for 7 days', () {
    final plan = _plan(
      early,
      settings: _settings.copyWith(
        morningBriefingMinutes: 6 * 60 + 30,
        tomorrowSummaryMinutes: 21 * 60,
      ),
    );
    final briefings = plan
        .where((n) => n.channel == NotificationChannel.briefings)
        .toList();
    expect(briefings, hasLength(14));
    expect(briefings.first.at, mon.toDateTime(6 * 60 + 30));
    expect(briefings.first.payload, NotificationPayload.today);
    expect(briefings[1].at, mon.toDateTime(21 * 60));
    expect(briefings[1].payload, NotificationPayload.closeDay);
    expect(briefings[1].title, 'A little peek at tomorrow');
    expect(briefings.last.at, mon.addDays(6).toDateTime(21 * 60));
    // Nothing on/after day 8.
    expect(
      plan.every((n) => n.at.isBefore(mon.addDays(7).toDateTime())),
      isTrue,
    );
  });

  test('past times today are skipped', () {
    final noon = mon.toDateTime(12 * 60);
    final plan = _plan(noon);
    final today = plan.where((n) => LocalDate.fromDateTime(n.at) == mon);
    // Morning briefing (07:00) and SWE403 (07:45) are gone; summary stays.
    expect(today.map((n) => n.at), [mon.toDateTime(22 * 60)]);
    expect(plan.every((n) => n.at.isAfter(noon)), isTrue);
  });

  test('scheduled tasks remind at their start; done/unscheduled do not', () {
    Item task(String id, {DateTime? start, bool done = false}) => Item(
      id: id,
      type: ItemType.task,
      title: 'Task $id',
      startAt: start,
      endAt: start?.add(const Duration(hours: 1)),
      done: done,
      createdAt: _created,
      updatedAt: _created,
    );
    final plan = _plan(
      early,
      items: [
        task('a', start: mon.toDateTime(13 * 60)),
        task('b', start: mon.toDateTime(14 * 60), done: true),
        task('c'),
        task('d', start: mon.toDateTime(5 * 60)),
        Item(
          id: 'e',
          type: ItemType.event,
          title: 'Club',
          startAt: mon.toDateTime(19 * 60),
          location: 'Hall',
          createdAt: _created,
          updatedAt: _created,
        ),
      ],
    );
    final tasks = plan
        .where((n) => n.channel == NotificationChannel.tasks)
        .toList();
    expect(tasks.map((n) => n.at), [
      mon.toDateTime(13 * 60),
      mon.toDateTime(18 * 60 + 45),
    ]);
    expect(tasks.first.title, "It's time for Task a!");
    expect(tasks.first.body, '13:00–14:00');
    expect(tasks.last.body, 'Starts at 19:00 · Hall');
  });

  test('IDs are stable across runs and unique', () {
    final a = _plan(early);
    final b = _plan(early.add(const Duration(minutes: 1)));
    expect(b.map((n) => n.id), a.map((n) => n.id));
    expect(a.map((n) => n.id).toSet(), hasLength(a.length));
    expect(a.every((n) => n.id > 0 && n.id <= 0x7fffffff), isTrue);
    expect(stableNotificationId('morning:2026-10-19'), isNot(0));
    expect(
      stableNotificationId('morning:2026-10-19'),
      stableNotificationId('morning:2026-10-19'),
    );
  });

  test('sorted by time', () {
    final plan = _plan(early);
    for (var i = 1; i < plan.length; i++) {
      expect(plan[i].at.isBefore(plan[i - 1].at), isFalse);
    }
  });
}
