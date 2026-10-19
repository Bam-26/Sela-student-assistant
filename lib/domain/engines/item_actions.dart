import '../entities/item.dart';
import '../entities/time_types.dart';

/// Time used for a due date picked without a time (end of that day).
const int endOfDayMinutes = 23 * 60 + 59;

/// Flips a task's done flag (sets/clears `doneAt`).
Item toggleDone(Item item, DateTime now) => item.copyWith(
  done: !item.done,
  doneAt: item.done ? null : now,
  updatedAt: now,
);

/// Moves [item] to tomorrow (the day after [now]'s date), keeping times of day.
///
/// - Scheduled items: start (and end, by the same shift) move to tomorrow.
///   A due date stays unless it would now be before tomorrow, then it moves to
///   tomorrow too (same time of day).
/// - Unscheduled items: the due date moves to tomorrow (same time of day, or
///   end of day when there was none).
Item moveToTomorrow(Item item, DateTime now) {
  final tomorrow = LocalDate.fromDateTime(now).addDays(1);
  DateTime onTomorrow(DateTime t) =>
      tomorrow.toDateTime(MinutesOfDay.fromDateTime(t));

  final start = item.startAt;
  final due = item.dueAt;
  if (start != null) {
    final newStart = onTomorrow(start);
    final shift = newStart.difference(start);
    return item.copyWith(
      startAt: newStart,
      endAt: item.endAt?.add(shift),
      dueAt: due != null && due.isBefore(tomorrow.toDateTime())
          ? onTomorrow(due)
          : due,
      done: false,
      doneAt: null,
      updatedAt: now,
    );
  }
  return item.copyWith(
    dueAt: due == null ? tomorrow.toDateTime(endOfDayMinutes) : onTomorrow(due),
    done: false,
    doneAt: null,
    updatedAt: now,
  );
}

/// Turns [item] into an undated Someday idea.
Item moveToSomeday(Item item, DateTime now) => item.copyWith(
  type: ItemType.someday,
  startAt: null,
  endAt: null,
  dueAt: null,
  done: false,
  doneAt: null,
  updatedAt: now,
);

/// Turns a Someday idea into a task due at the end of [due].
Item promoteToTask(Item item, LocalDate due, DateTime now) => item.copyWith(
  type: ItemType.task,
  dueAt: due.toDateTime(endOfDayMinutes),
  startAt: null,
  endAt: null,
  done: false,
  doneAt: null,
  updatedAt: now,
);
