import '../entities/expense.dart';
import '../entities/item.dart';
import '../entities/time_types.dart';
import '../entities/work_session.dart';
import 'event_recurrence.dart';
import 'recurrence_engine.dart';

/// How one class differs from the regular timetable on a day.
enum ClassChangeKind { cancelled, moved, movedHere, roomChanged, replacement }

/// A change worth mentioning in a briefing ("SWE403 moved to B2").
class ClassChange {
  const ClassChange({
    required this.kind,
    required this.code,
    this.newDate,
    this.startMinutes,
    this.venue,
  });

  final ClassChangeKind kind;
  final String code;

  /// [ClassChangeKind.moved]: the date it moved to.
  final LocalDate? newDate;

  /// The new start (moved / movedHere / replacement).
  final int? startMinutes;

  /// The new room, when known.
  final String? venue;
}

/// An unfinished task due soon.
class Deadline {
  const Deadline(this.item, this.date);

  final Item item;

  /// The local date it is due.
  final LocalDate date;
}

/// An unfinished work session of an unfinished task.
class PlannedWork {
  const PlannedWork(this.item, this.session);

  final Item item;
  final WorkSession session;
}

/// Everything a briefing says about one day.
class DayFacts {
  const DayFacts({
    required this.date,
    required this.classCount,
    required this.changes,
    required this.events,
    required this.deadlines,
    required this.spentMinor,
    this.work = const [],
  });

  final LocalDate date;

  /// Classes that actually happen (cancelled / moved-away not counted).
  final int classCount;
  final List<ClassChange> changes;

  /// Events starting on [date], by start time.
  final List<Item> events;

  /// Unfinished tasks due on [date] … [date] + [deadlineDays], soonest first.
  final List<Deadline> deadlines;

  /// Expenses logged on [date] in the main currency (minor units).
  final int spentMinor;

  /// Unfinished work sessions starting on [date], by start time.
  final List<PlannedWork> work;

  /// Nothing scheduled, changed or due.
  bool get isFree =>
      classCount == 0 &&
      changes.isEmpty &&
      events.isEmpty &&
      deadlines.isEmpty &&
      work.isEmpty;
}

/// How many days ahead (after the day itself) deadlines are mentioned.
const deadlineDays = 2;

/// Collects the [DayFacts] of [date].
DayFacts collectDayFacts({
  required LocalDate date,
  required RecurrenceEngine engine,
  required List<Item> items,
  List<Expense> expenses = const [],
  String currency = 'MYR',
}) {
  final occurrences = engine.occurrencesOn(date);
  final start = date.toDateTime();
  final dayEnd = date.addDays(1).toDateTime();
  final deadlineEnd = date.addDays(deadlineDays + 1).toDateTime();
  bool within(DateTime t, DateTime to) => !t.isBefore(start) && t.isBefore(to);

  final events = [
    for (final original in items)
      for (final i in eventInstances(original, date, date.addDays(1)))
        if (i.type == ItemType.event &&
            i.startAt != null &&
            within(i.startAt!, dayEnd))
          i,
  ]..sort((a, b) => a.startAt!.compareTo(b.startAt!));

  final due = [
    for (final i in items)
      if (i.type == ItemType.task &&
          !i.done &&
          i.dueAt != null &&
          within(i.dueAt!, deadlineEnd))
        i,
  ]..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));

  final work = [
    for (final i in items)
      if (i.type == ItemType.task && !i.done)
        for (final s in i.sessions)
          if (!s.done && within(s.startAt, dayEnd)) PlannedWork(i, s),
  ]..sort((a, b) => a.session.startAt.compareTo(b.session.startAt));

  var spent = 0;
  for (final e in expenses) {
    if (!e.isIncome &&
        within(e.spentAt, dayEnd) &&
        e.currency.toUpperCase() == currency.toUpperCase()) {
      spent += e.amountMinor;
    }
  }

  return DayFacts(
    date: date,
    classCount: occurrences.where((o) => o.isBusy).length,
    changes: classChanges(occurrences),
    events: events,
    deadlines: [
      for (final i in due) Deadline(i, LocalDate.fromDateTime(i.dueAt!)),
    ],
    spentMinor: spent,
    work: work,
  );
}

/// The changes among one day's [occurrences], in time order. A same-day
/// reschedule is reported once (as "moved").
List<ClassChange> classChanges(List<ClassOccurrence> occurrences) {
  final movedAwayIds = {
    for (final o in occurrences)
      if (o.status == OccurrenceStatus.movedAway) o.exceptionId,
  };
  final result = <ClassChange>[];
  for (final o in occurrences) {
    final code = o.course.code;
    final e = o.exception;
    switch (o.status) {
      case OccurrenceStatus.normal:
        break;
      case OccurrenceStatus.cancelled:
        result.add(ClassChange(kind: ClassChangeKind.cancelled, code: code));
      case OccurrenceStatus.movedAway:
        result.add(
          ClassChange(
            kind: ClassChangeKind.moved,
            code: code,
            newDate: e?.newDate ?? o.date,
            startMinutes: e?.newStartMinutes ?? o.startMinutes,
            venue: e?.newVenue,
          ),
        );
      case OccurrenceStatus.movedHere:
        if (movedAwayIds.contains(o.exceptionId)) break;
        result.add(
          ClassChange(
            kind: ClassChangeKind.movedHere,
            code: code,
            startMinutes: o.startMinutes,
            venue: o.venue,
          ),
        );
      case OccurrenceStatus.venueChanged:
        result.add(
          ClassChange(
            kind: ClassChangeKind.roomChanged,
            code: code,
            venue: o.venue,
          ),
        );
      case OccurrenceStatus.extra:
        result.add(
          ClassChange(
            kind: ClassChangeKind.replacement,
            code: code,
            startMinutes: o.startMinutes,
            venue: o.venue,
          ),
        );
    }
  }
  return result;
}
