import '../entities/expense.dart';
import '../entities/item.dart';
import '../entities/time_types.dart';
import 'class_occurrence.dart';
import 'event_recurrence.dart';

/// Tasks for the "Close the day" checklist (SPEC F10): tasks scheduled or
/// due on [date], tasks finished that day, and unfinished overdue ones —
/// unfinished first, then by time, then title.
List<Item> closeDayTasks(List<Item> items, LocalDate date) {
  bool on(DateTime? t) => t != null && LocalDate.fromDateTime(t) == date;
  bool overdue(Item i) =>
      !i.done &&
      i.dueAt != null &&
      LocalDate.fromDateTime(i.dueAt!).isBefore(date);

  final tasks = [
    for (final i in items)
      if (i.type == ItemType.task &&
          (i.sessions.any((s) => on(s.startAt)) ||
              on(i.startAt) ||
              on(i.dueAt) ||
              (i.done && on(i.doneAt)) ||
              overdue(i)))
        i,
  ];
  DateTime when(Item i) => i.startAt ?? i.dueAt ?? i.doneAt ?? i.createdAt;
  tasks.sort((a, b) {
    if (a.done != b.done) return a.done ? 1 : -1;
    final byTime = when(a).compareTo(when(b));
    return byTime != 0 ? byTime : a.title.compareTo(b.title);
  });
  return tasks;
}

/// The unfinished tasks of [tasks].
List<Item> unfinished(List<Item> tasks) => [
  for (final t in tasks)
    if (!t.done) t,
];

/// One line of the sheet's Tomorrow list.
sealed class TomorrowRow {
  const TomorrowRow(this.minutes);

  /// Minutes since midnight; null = no set time (sorted last).
  final int? minutes;
}

class TomorrowClass extends TomorrowRow {
  TomorrowClass(this.occurrence) : super(occurrence.startMinutes);
  final ClassOccurrence occurrence;
}

class TomorrowEvent extends TomorrowRow {
  const TomorrowEvent(this.item, int minutes) : super(minutes);
  final Item item;
}

/// A task scheduled or due tomorrow, or one already overdue.
class TomorrowTask extends TomorrowRow {
  const TomorrowTask(this.item, super.minutes, {required this.overdue});
  final Item item;
  final bool overdue;
}

/// What is on [tomorrow]: classes (cancelled and moved ones too, as on the
/// timeline), events, unfinished tasks scheduled or due that day, and
/// unfinished tasks whose deadline passed before [now]. By time; deadlines
/// with no set time last, overdue ones first.
List<TomorrowRow> tomorrowRows({
  required LocalDate tomorrow,
  required List<ClassOccurrence> occurrences,
  required List<Item> items,
  required DateTime now,
}) {
  bool on(DateTime? t) => t != null && LocalDate.fromDateTime(t) == tomorrow;
  int minutesOf(DateTime t) => MinutesOfDay.fromDateTime(t);
  const noSetTime = 23 * 60 + 59;

  // Repeating events expand to tomorrow's instance, as in the briefing
  // and the calendar.
  final rows = <TomorrowRow>[
    for (final o in occurrences) TomorrowClass(o),
    for (final original in items)
      if (original.type == ItemType.event)
        for (final i in eventInstances(original, tomorrow, tomorrow.addDays(1)))
          if (on(i.startAt)) TomorrowEvent(i, minutesOf(i.startAt!)),
  ];
  for (final i in items) {
    if (i.type != ItemType.task || i.done) continue;
    final due = i.dueAt;
    final overdue = due != null && due.isBefore(now);
    if (!i.sessions.any((s) => on(s.startAt)) &&
        !on(i.startAt) &&
        !on(due) &&
        !overdue) {
      continue;
    }
    final dueMinutes = on(due) && minutesOf(due!) != noSetTime
        ? minutesOf(due)
        : null;
    rows.add(
      TomorrowTask(
        i,
        on(i.startAt) ? minutesOf(i.startAt!) : dueMinutes,
        overdue: overdue,
      ),
    );
  }

  String titleOf(TomorrowRow r) => switch (r) {
    TomorrowClass(:final occurrence) => occurrence.course.code,
    TomorrowEvent(:final item) => item.title,
    TomorrowTask(:final item) => item.title,
  };
  bool isOverdue(TomorrowRow r) => r is TomorrowTask && r.overdue;
  rows.sort((a, b) {
    final (x, y) = (a.minutes, b.minutes);
    if (x != y) {
      if (x == null) return 1;
      if (y == null) return -1;
      return x.compareTo(y);
    }
    if (isOverdue(a) != isOverdue(b)) return isOverdue(a) ? -1 : 1;
    return titleOf(a).compareTo(titleOf(b));
  });
  return rows;
}

/// The spending on [date] (no income), latest first.
List<Expense> expensesOn(List<Expense> expenses, LocalDate date) => [
  for (final e in expenses)
    if (!e.isIncome && LocalDate.fromDateTime(e.spentAt) == date) e,
]..sort((a, b) => b.spentAt.compareTo(a.spentAt));

/// The sum of [expenses] in [currency] only (the rule Money and the
/// briefings use).
int totalIn(List<Expense> expenses, String currency) {
  var total = 0;
  for (final e in expenses) {
    if (e.currency.toUpperCase() == currency.toUpperCase()) {
      total += e.amountMinor;
    }
  }
  return total;
}
