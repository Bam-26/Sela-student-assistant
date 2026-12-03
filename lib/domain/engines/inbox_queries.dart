import '../entities/item.dart';
import '../entities/time_types.dart';

enum InboxFilter { open, undated, upcoming, overdue, done }

enum TaskGroup { overdue, today, undated, upcoming, completed }

DateTime? taskDate(Item item) => item.dueAt ?? item.startAt;

TaskGroup taskGroup(Item item, DateTime now) {
  if (item.done) return TaskGroup.completed;
  final date = taskDate(item);
  if (date == null) return TaskGroup.undated;
  if (date.isBefore(now)) return TaskGroup.overdue;
  return LocalDate.fromDateTime(date) == LocalDate.fromDateTime(now)
      ? TaskGroup.today
      : TaskGroup.upcoming;
}

List<Item> inboxItems(Iterable<Item> items, InboxFilter filter, DateTime now) {
  final result = items.where((item) {
    if (item.type != ItemType.task) return false;
    final group = taskGroup(item, now);
    return switch (filter) {
      InboxFilter.open => !item.done,
      InboxFilter.done => item.done,
      InboxFilter.undated => group == TaskGroup.undated,
      InboxFilter.upcoming => group == TaskGroup.upcoming,
      InboxFilter.overdue => group == TaskGroup.overdue,
    };
  }).toList();
  result.sort((a, b) {
    final group = taskGroup(a, now).index.compareTo(taskGroup(b, now).index);
    if (group != 0) return group;
    final int order;
    if (a.done) {
      order = (b.doneAt ?? b.updatedAt).compareTo(a.doneAt ?? a.updatedAt);
    } else if (taskDate(a) == null) {
      order = b.updatedAt.compareTo(a.updatedAt);
    } else {
      order = taskDate(a)!.compareTo(taskDate(b)!);
    }
    return order == 0 ? a.id.compareTo(b.id) : order;
  });
  return result;
}
