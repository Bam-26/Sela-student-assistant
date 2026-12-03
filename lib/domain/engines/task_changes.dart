import '../entities/item.dart';
import '../entities/item_change.dart';
import '../entities/time_types.dart';
import 'item_actions.dart' as actions;

Item? nextTaskOccurrence(Item item, DateTime now) {
  final due = item.dueAt;
  final rule = item.repeat;
  if (due == null || rule == null) return null;
  final date = rule.after(LocalDate.fromDateTime(due));
  if (date == null) return null;
  return item.copyWith(
    dueAt: date.toDateTime(MinutesOfDay.fromDateTime(due)),
    workSessions: const [],
    startAt: null,
    endAt: null,
    done: false,
    doneAt: null,
    updatedAt: now,
  );
}

/// One pending occurrence per series, plus independent completion history.
/// Advancing one step retains missed work as overdue instead of skipping it.
ItemChange completionChange(Item item, DateTime now, String historyId) {
  if (item.done || item.repeat == null) {
    return ItemChange(
      before: [item],
      after: [
        actions
            .toggleDone(item, now)
            .copyWith(seriesId: item.done ? null : item.seriesId),
      ],
    );
  }
  final next = nextTaskOccurrence(item, now);
  final completed = item.copyWith(
    id: next == null ? item.id : historyId,
    done: true,
    doneAt: now,
    repeat: null,
    seriesId: item.id,
    updatedAt: now,
  );
  return ItemChange(before: [item], after: [completed, ?next]);
}

ItemChange deletionChange(
  Item item,
  DateTime now, {
  bool onlyOccurrence = false,
}) {
  final next = onlyOccurrence ? nextTaskOccurrence(item, now) : null;
  return ItemChange(before: [item], after: [?next]);
}
