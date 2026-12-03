import '../entities/item.dart';
import '../entities/item_change.dart';
import '../entities/task_repeat.dart';
import '../entities/time_types.dart';

/// Splits a series around the selected day, preserving its original phase.
/// Both parts are applied atomically and can be restored with one Undo.
ItemChange eventDeletionChange(
  Item item,
  LocalDate day,
  DateTime now, {
  required bool onlyOccurrence,
  required String followingId,
}) {
  final rule = item.repeat!;
  final start = item.startAt!;
  final first = LocalDate.fromDateTime(start);
  if (day.isBefore(first) || rule.onOrAfter(day) != day) {
    throw const FormatException('Not an event occurrence');
  }
  final hasPrevious = first.isBefore(day);
  final next = onlyOccurrence ? rule.after(day) : null;
  return ItemChange(
    before: [item],
    after: [
      if (hasPrevious)
        item.copyWith(
          repeat: TaskRepeat(
            kind: rule.kind,
            anchor: rule.anchor,
            interval: rule.interval,
            weekdays: rule.weekdays,
            until: day.addDays(-1),
          ),
          updatedAt: now,
        ),
      if (next != null)
        item.copyWith(
          id: hasPrevious ? followingId : item.id,
          startAt: next.toDateTime(MinutesOfDay.fromDateTime(start)),
          endAt: item.endAt == null
              ? null
              : next
                    .toDateTime(MinutesOfDay.fromDateTime(start))
                    .add(item.endAt!.difference(start)),
          updatedAt: now,
        ),
    ],
  );
}
