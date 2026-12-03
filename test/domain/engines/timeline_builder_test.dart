import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/busyness.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/engines/recurrence_engine.dart';
import 'package:sela/domain/engines/timeline_builder.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';

import 'fixture_schedule.dart';

void main() {
  int m(String hhmm) => MinutesOfDay.parse(hhmm);
  MinuteRange r(String a, String b) => MinuteRange(m(a), m(b));

  // Thursday of week 3: SWE401 08–10, SWE405 15–18.
  final thu = FixtureSchedule.day(3, 4);
  final created = DateTime(2026, 9, 1);

  Item item(
    String id,
    ItemType type, {
    DateTime? startAt,
    DateTime? endAt,
    DateTime? dueAt,
    int? estimate,
    bool done = false,
  }) => Item(
    id: id,
    type: type,
    title: id,
    startAt: startAt,
    endAt: endAt,
    dueAt: dueAt,
    estimateMinutes: estimate,
    done: done,
    createdAt: created,
    updatedAt: created,
  );

  List<ClassOccurrence> classesOn(
    LocalDate date, [
    List<ClassException> exceptions = const [],
  ]) => occurrencesOn(
    date,
    semester: FixtureSchedule.semester,
    courses: FixtureSchedule.courses,
    sessions: FixtureSchedule.sessions,
    exceptions: exceptions,
  );

  DateTime at(String hhmm) => thu.toDateTime(m(hhmm));

  group('buildTimeline', () {
    test('timelineWithFreeSlots matches buildTimeline from cached entries', () {
      final items = [
        item('lunch', ItemType.event, startAt: at('12:00'), endAt: at('13:00')),
        item('study', ItemType.task, startAt: at('10:30'), estimate: 60),
      ];
      final now = at('11:00');
      final cached = scheduledEntries(
        date: thu,
        occurrences: classesOn(thu),
        items: items,
      );
      expect(
        timelineWithFreeSlots(
          date: thu,
          entries: List.unmodifiable(cached),
          windowStart: m('07:00'),
          windowEnd: m('23:00'),
          now: now,
        ),
        buildTimeline(
          date: thu,
          occurrences: classesOn(thu),
          items: items,
          windowStart: m('07:00'),
          windowEnd: m('23:00'),
          now: now,
        ),
      );
    });

    test('orders classes, events, tasks and free slots by start', () {
      final items = [
        item('lunch', ItemType.event, startAt: at('12:00'), endAt: at('13:00')),
        item('study', ItemType.task, startAt: at('10:30'), estimate: 60),
        item('note', ItemType.note, startAt: at('11:00')),
        item(
          'other-day',
          ItemType.event,
          startAt: at('09:00').add(const Duration(days: 1)),
        ),
      ];
      final entries = buildTimeline(
        date: thu,
        occurrences: classesOn(thu),
        items: items,
        windowStart: m('07:00'),
        windowEnd: m('23:00'),
      );
      expect(entries.map((e) => (e.kind, e.range.toString())), [
        (TimelineEntryKind.freeSlot, '07:00–08:00'),
        (TimelineEntryKind.classOccurrence, '08:00–10:00'),
        (TimelineEntryKind.freeSlot, '10:00–10:30'),
        (TimelineEntryKind.task, '10:30–11:00'),
        (TimelineEntryKind.freeSlot, '11:00–12:00'),
        (TimelineEntryKind.event, '12:00–13:00'),
        (TimelineEntryKind.freeSlot, '13:00–15:00'),
        (TimelineEntryKind.classOccurrence, '15:00–18:00'),
        (TimelineEntryKind.freeSlot, '18:00–23:00'),
      ]);
    });

    test('cancelled class is shown but frees its time', () {
      final cancel = ClassException(
        id: 'x',
        sessionId: FixtureSchedule.thuSwe405.id,
        courseId: FixtureSchedule.swe405.id,
        date: thu,
        kind: ClassExceptionKind.cancelled,
      );
      final entries = buildTimeline(
        date: thu,
        occurrences: classesOn(thu, [cancel]),
        items: const [],
        windowStart: m('07:00'),
        windowEnd: m('23:00'),
      );
      final cancelled = entries.singleWhere(
        (e) => e.occurrence?.status == OccurrenceStatus.cancelled,
      );
      expect(cancelled.isBusy, isFalse);
      final free = entries.where((e) => e.kind == TimelineEntryKind.freeSlot);
      expect(free.map((e) => e.range), [
        r('07:00', '08:00'),
        r('10:00', '23:00'),
      ]);
    });

    test('moved-away class is shown but not busy', () {
      final move = ClassException(
        id: 'x',
        sessionId: FixtureSchedule.thuSwe401.id,
        courseId: FixtureSchedule.swe401.id,
        date: thu,
        kind: ClassExceptionKind.rescheduled,
        newDate: thu.addDays(1),
      );
      final busy = busyRanges(
        date: thu,
        occurrences: classesOn(thu, [move]),
        items: const [],
      );
      expect(busy, [r('15:00', '18:00')]);
    });

    test('free slot at the same minute sorts after a class', () {
      final entries = buildTimeline(
        date: thu,
        occurrences: classesOn(thu),
        items: [
          item(
            'done',
            ItemType.task,
            startAt: at('08:00'),
            estimate: 30,
            done: true,
          ),
        ],
        windowStart: m('08:00'),
        windowEnd: m('12:00'),
      );
      expect(entries.first.kind, TimelineEntryKind.classOccurrence);
      expect(entries[1].kind, TimelineEntryKind.task);
      expect(entries[1].isBusy, isFalse);
    });

    test('now trims free slots for today', () {
      final entries = buildTimeline(
        date: thu,
        occurrences: classesOn(thu),
        items: const [],
        windowStart: m('07:00'),
        windowEnd: m('23:00'),
        now: at('14:00'),
      );
      final free = entries.where((e) => e.kind == TimelineEntryKind.freeSlot);
      expect(free.map((e) => e.range), [
        r('14:00', '15:00'),
        r('18:00', '23:00'),
      ]);
      // Past classes stay on the timeline.
      expect(entries.first.kind, TimelineEntryKind.classOccurrence);
    });
  });

  group('itemRangeOn', () {
    test('event without end lasts 60 min; tasks ignore legacy estimates', () {
      expect(
        itemRangeOn(item('e', ItemType.event, startAt: at('09:00')), thu),
        r('09:00', '10:00'),
      );
      expect(
        itemRangeOn(
          item('t', ItemType.task, startAt: at('09:00'), estimate: 45),
          thu,
        ),
        r('09:00', '09:30'),
      );
      expect(
        itemRangeOn(item('t', ItemType.task, startAt: at('09:00')), thu),
        r('09:00', '09:30'),
      );
    });

    test('multi-day event is clipped to the day', () {
      final e = item(
        'trip',
        ItemType.event,
        startAt: at('20:00'),
        endAt: at('10:00').add(const Duration(days: 1)),
      );
      expect(itemRangeOn(e, thu), MinuteRange(m('20:00'), 1440));
      expect(itemRangeOn(e, thu.addDays(1)), r('00:00', '10:00'));
      expect(itemRangeOn(e, thu.addDays(2)), isNull);
    });

    test('unscheduled tasks and notes are not placed', () {
      expect(
        itemRangeOn(item('t', ItemType.task, dueAt: at('12:00')), thu),
        isNull,
      );
      expect(
        itemRangeOn(item('n', ItemType.note, startAt: at('12:00')), thu),
        isNull,
      );
    });
  });

  group('dueSoon', () {
    final now = DateTime(2026, 10, 20, 10);
    final items = [
      item('in3', ItemType.task, dueAt: DateTime(2026, 10, 23, 23, 59)),
      item('in4', ItemType.task, dueAt: DateTime(2026, 10, 24)),
      item('overdue', ItemType.task, dueAt: DateTime(2026, 10, 18, 17)),
      item('today', ItemType.task, dueAt: DateTime(2026, 10, 20, 23, 59)),
      item('earlier-today', ItemType.task, dueAt: DateTime(2026, 10, 20, 9)),
      item('done', ItemType.task, dueAt: DateTime(2026, 10, 21), done: true),
      item('event', ItemType.event, dueAt: DateTime(2026, 10, 21)),
      item('nodue', ItemType.task),
    ];

    test('includes overdue, today and up to +3 days, soonest first', () {
      expect(dueSoon(items, now).map((i) => i.id), [
        'overdue',
        'earlier-today',
        'today',
        'in3',
      ]);
    });

    test('+4 days 00:00 is outside; done/non-task/no-due are excluded', () {
      final ids = dueSoon(items, now).map((i) => i.id);
      expect(ids, isNot(contains('in4')));
      expect(ids, isNot(contains('done')));
      expect(ids, isNot(contains('event')));
      expect(ids, isNot(contains('nodue')));
    });

    test('isOverdue compares with now', () {
      expect(isOverdue(items[2], now), isTrue);
      expect(isOverdue(items[4], now), isTrue);
      expect(isOverdue(items[3], now), isFalse);
    });

    test('unscheduledToday: due today with no time, not done', () {
      final list = [
        ...items,
        item(
          'scheduled',
          ItemType.task,
          dueAt: DateTime(2026, 10, 20, 18),
          startAt: DateTime(2026, 10, 20, 15),
        ),
      ];
      expect(
        unscheduledToday(list, const LocalDate(2026, 10, 20)).map((i) => i.id),
        ['earlier-today', 'today'],
      );
    });
  });

  group('busy-ness', () {
    test('busyScore counts overlaps once and clips to window', () {
      final score = busyScore(
        windowStart: m('08:00'),
        windowEnd: m('18:00'),
        busy: [r('07:00', '09:00'), r('08:30', '10:00'), r('17:00', '20:00')],
      );
      expect(score, closeTo(3 / 10, 1e-9));
    });

    test('empty window or no busy → 0', () {
      expect(
        busyScore(
          windowStart: 600,
          windowEnd: 600,
          busy: [r('09:00', '11:00')],
        ),
        0,
      );
      expect(busyScore(windowStart: 0, windowEnd: 600, busy: const []), 0);
    });

    test('dayBusyness on the fixture Thursday is 5h / 16h', () {
      final score = dayBusyness(
        date: thu,
        occurrences: classesOn(thu),
        items: const [],
        windowStart: m('07:00'),
        windowEnd: m('23:00'),
      );
      expect(score, closeTo(5 / 16, 1e-9));
    });

    test('Saturday SWE407 counts; Sunday is 0', () {
      final sat = FixtureSchedule.day(3, 6);
      final sun = FixtureSchedule.day(3, 7);
      double score(LocalDate d) => dayBusyness(
        date: d,
        occurrences: classesOn(d),
        items: const [],
        windowStart: m('07:00'),
        windowEnd: m('23:00'),
      );
      expect(score(sat), closeTo(6 / 16, 1e-9));
      expect(score(sun), 0);
    });
  });
}
