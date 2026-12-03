import '../entities/item.dart';
import '../entities/time_types.dart';
import '../entities/work_session.dart';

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
/// - Tasks with work sessions: unfinished sessions before tomorrow move to
///   tomorrow (same time of day and length); finished ones stay as history.
///   The due date follows the scheduled-item rule above; with no due date
///   and no session to move, it becomes the end of tomorrow.
Item moveToTomorrow(Item item, DateTime now) {
  final tomorrow = LocalDate.fromDateTime(now).addDays(1);
  final tomorrowStart = tomorrow.toDateTime();
  DateTime onTomorrow(DateTime t) =>
      tomorrow.toDateTime(MinutesOfDay.fromDateTime(t));

  final start = item.startAt;
  final due = item.dueAt;
  if (item.type == ItemType.task && item.workSessions.isNotEmpty) {
    bool movable(WorkSession s) =>
        !s.done && s.startAt.isBefore(tomorrowStart);
    WorkSession shifted(WorkSession s) {
      final newStart = onTomorrow(s.startAt);
      return s.copyWith(
        startAt: newStart,
        endAt: s.endAt.add(newStart.difference(s.startAt)),
      );
    }

    final movedAny = item.workSessions.any(movable);
    final sessions = [
      for (final s in item.workSessions) movable(s) ? shifted(s) : s,
    ];
    // A legacy start alongside sessions moves with them.
    final shift = start == null ? null : onTomorrow(start).difference(start);
    return item.copyWith(
      workSessions: sessions,
      startAt: shift == null ? start : start!.add(shift),
      endAt: shift == null ? item.endAt : item.endAt?.add(shift),
      dueAt: due == null
          ? (movedAny || shift != null
                ? null
                : tomorrow.toDateTime(endOfDayMinutes))
          : (due.isBefore(tomorrowStart) ? onTomorrow(due) : due),
      done: false,
      doneAt: null,
      updatedAt: now,
    );
  }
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

/// [item] without its wishlist fields, for when it stops being a wish.
Item clearWishFields(Item item) => item.copyWith(
  wishKind: null,
  priceMinor: null,
  priceCurrency: null,
  link: null,
  starred: false,
  boughtAt: null,
);

/// Turns [item] into an undated wishlist activity.
Item moveToSomeday(Item item, DateTime now) => item.copyWith(
  type: ItemType.someday,
  workSessions: const [],
  repeat: null,
  seriesId: null,
  wishKind: WishKind.activity,
  startAt: null,
  endAt: null,
  dueAt: null,
  done: false,
  doneAt: null,
  updatedAt: now,
);

/// Turns a wishlist activity into an event at [start] on [date], as long as
/// its activity duration (else an hour), ending within that day.
Item promoteToEvent(Item item, LocalDate date, int start, DateTime now) {
  final end = start + (item.estimateMinutes ?? 60);
  return clearWishFields(item).copyWith(
    type: ItemType.event,
    startAt: date.toDateTime(start),
    endAt: date.toDateTime(end < endOfDayMinutes ? end : endOfDayMinutes),
    dueAt: null,
    done: false,
    doneAt: null,
    updatedAt: now,
  );
}

/// Turns a wishlist activity into a task due at the end of [due].
Item promoteToTask(Item item, LocalDate due, DateTime now) =>
    clearWishFields(item).copyWith(
      type: ItemType.task,
      dueAt: due.toDateTime(endOfDayMinutes),
      estimateMinutes: null,
      startAt: null,
      endAt: null,
      done: false,
      doneAt: null,
      updatedAt: now,
    );
