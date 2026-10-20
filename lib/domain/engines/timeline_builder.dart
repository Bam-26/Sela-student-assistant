import 'package:equatable/equatable.dart';

import '../entities/item.dart';
import '../entities/time_types.dart';
import 'class_occurrence.dart';
import 'free_slot_finder.dart';

/// What a timeline row shows. The order is also the tie-break when two
/// entries start at the same minute.
enum TimelineEntryKind { classOccurrence, event, task, freeSlot }

/// Duration assumed for an event with a start but no end.
const int defaultEventMinutes = 60;

/// Duration assumed for a scheduled task with no end and no estimate.
const int defaultTaskMinutes = 30;

/// One row of a day's timeline (minutes of day, clipped to that day).
class TimelineEntry extends Equatable {
  const TimelineEntry._({
    required this.kind,
    required this.startMinutes,
    required this.endMinutes,
    required this.isBusy,
    this.occurrence,
    this.item,
  });

  factory TimelineEntry.occurrence(ClassOccurrence o) => TimelineEntry._(
    kind: TimelineEntryKind.classOccurrence,
    startMinutes: o.startMinutes,
    endMinutes: o.endMinutes,
    isBusy: o.isBusy,
    occurrence: o,
  );

  factory TimelineEntry.item(Item item, MinuteRange range) => TimelineEntry._(
    kind: item.type == ItemType.event
        ? TimelineEntryKind.event
        : TimelineEntryKind.task,
    startMinutes: range.start,
    endMinutes: range.end,
    // A finished task no longer blocks the time it was planned for.
    isBusy: !(item.type == ItemType.task && item.done),
    item: item,
  );

  factory TimelineEntry.freeSlot(MinuteRange slot) => TimelineEntry._(
    kind: TimelineEntryKind.freeSlot,
    startMinutes: slot.start,
    endMinutes: slot.end,
    isBusy: false,
  );

  final TimelineEntryKind kind;
  final int startMinutes;
  final int endMinutes;

  /// Whether this entry blocks time (for free slots and busy-ness).
  final bool isBusy;
  final ClassOccurrence? occurrence;
  final Item? item;

  MinuteRange get range => MinuteRange(startMinutes, endMinutes);
  int get durationMinutes => endMinutes - startMinutes;

  @override
  List<Object?> get props => [
    kind,
    startMinutes,
    endMinutes,
    isBusy,
    occurrence,
    item,
  ];
}

/// The part of [item]'s scheduled time that falls on [date], or null when it
/// is unscheduled, not an event/task, or on another day.
MinuteRange? itemRangeOn(Item item, LocalDate date) {
  final start = item.startAt;
  if (start == null) return null;
  if (item.type != ItemType.event && item.type != ItemType.task) return null;
  final fallback = item.type == ItemType.event
      ? defaultEventMinutes
      : (item.estimateMinutes ?? defaultTaskMinutes);
  var end = item.endAt ?? start.add(Duration(minutes: fallback));
  if (!end.isAfter(start)) end = start.add(const Duration(minutes: 1));
  final dayStart = date.toDateTime();
  final dayEnd = date.addDays(1).toDateTime();
  if (!end.isAfter(dayStart) || !start.isBefore(dayEnd)) return null;
  return MinuteRange(
    start.isBefore(dayStart) ? 0 : MinutesOfDay.fromDateTime(start),
    end.isBefore(dayEnd) ? MinutesOfDay.fromDateTime(end) : MinutesOfDay.perDay,
  );
}

/// Class occurrences, events and scheduled tasks on [date] (no free slots).
List<TimelineEntry> scheduledEntries({
  required LocalDate date,
  required Iterable<ClassOccurrence> occurrences,
  required Iterable<Item> items,
}) => [
  for (final o in occurrences)
    if (o.date == date) TimelineEntry.occurrence(o),
  for (final item in items)
    if (itemRangeOn(item, date) case final range?)
      TimelineEntry.item(item, range),
];

/// The busy ranges on [date]: non-cancelled, non-moved-away classes, events
/// and unfinished scheduled tasks.
List<MinuteRange> busyRanges({
  required LocalDate date,
  required Iterable<ClassOccurrence> occurrences,
  required Iterable<Item> items,
}) => [
  for (final e in scheduledEntries(
    date: date,
    occurrences: occurrences,
    items: items,
  ))
    if (e.isBusy) e.range,
];

/// The full, ordered timeline for [date]: classes (incl. cancelled and
/// moved-away ones, for display), events, scheduled tasks and free slots
/// within the active window. Sorted by start, then [TimelineEntryKind], then
/// end. See [findFreeSlots] for how [now] trims free slots.
List<TimelineEntry> buildTimeline({
  required LocalDate date,
  required Iterable<ClassOccurrence> occurrences,
  required Iterable<Item> items,
  required int windowStart,
  required int windowEnd,
  DateTime? now,
}) => timelineWithFreeSlots(
  date: date,
  entries: scheduledEntries(date: date, occurrences: occurrences, items: items),
  windowStart: windowStart,
  windowEnd: windowEnd,
  now: now,
);

/// [buildTimeline] from already computed [scheduledEntries] of [date], so
/// callers that cache those (the minute tick) only redo the free slots.
List<TimelineEntry> timelineWithFreeSlots({
  required LocalDate date,
  required List<TimelineEntry> entries,
  required int windowStart,
  required int windowEnd,
  DateTime? now,
}) {
  final slots = findFreeSlots(
    date: date,
    windowStart: windowStart,
    windowEnd: windowEnd,
    busy: [
      for (final e in entries)
        if (e.isBusy) e.range,
    ],
    now: now,
  );
  return [...entries, ...slots.map(TimelineEntry.freeSlot)]..sort(_compare);
}

int _compare(TimelineEntry a, TimelineEntry b) {
  final byStart = a.startMinutes.compareTo(b.startMinutes);
  if (byStart != 0) return byStart;
  final byKind = a.kind.index.compareTo(b.kind.index);
  if (byKind != 0) return byKind;
  return a.endMinutes.compareTo(b.endMinutes);
}

/// How many days ahead (after today) "due soon" reaches.
const int dueSoonDays = 3;

/// Unfinished tasks due before the end of the day [days] after today
/// (today = the date of [now]), including overdue ones; soonest first.
List<Item> dueSoon(
  Iterable<Item> items,
  DateTime now, {
  int days = dueSoonDays,
}) {
  final limit = LocalDate.fromDateTime(now).addDays(days + 1).toDateTime();
  return [
    for (final item in items)
      if (item.type == ItemType.task &&
          !item.done &&
          item.dueAt != null &&
          item.dueAt!.isBefore(limit))
        item,
  ]..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
}

/// Whether [item] is an unfinished task whose due time has passed.
bool isOverdue(Item item, DateTime now) =>
    item.type == ItemType.task &&
    !item.done &&
    item.dueAt != null &&
    item.dueAt!.isBefore(now);

/// Unfinished tasks due on [date] that have no scheduled time; by due time.
List<Item> unscheduledToday(Iterable<Item> items, LocalDate date) => [
  for (final item in items)
    if (item.type == ItemType.task &&
        !item.done &&
        item.startAt == null &&
        item.dueAt != null &&
        LocalDate.fromDateTime(item.dueAt!) == date)
      item,
]..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
