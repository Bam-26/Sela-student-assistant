import '../entities/item.dart';
import '../entities/time_types.dart';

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
          (on(i.startAt) ||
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
