import '../entities/item.dart';
import '../entities/time_types.dart';

/// Materializes only occurrences overlapping the requested local-date window.
Iterable<Item> eventInstances(Item item, LocalDate from, LocalDate to) sync* {
  final rule = item.repeat;
  final start = item.startAt;
  if (item.type != ItemType.event || rule == null || start == null) {
    yield item;
    return;
  }
  final end = item.endAt ?? start.add(const Duration(hours: 1));
  final length = end.difference(start);
  final overlapDays = (length.inMinutes / 1440).ceil();
  var day = rule.onOrAfter(from.addDays(-overlapDays));
  final original = LocalDate.fromDateTime(start);
  while (day != null && day.isBefore(to)) {
    if (!day.isBefore(original)) {
      final at = day.toDateTime(MinutesOfDay.fromDateTime(start));
      final until = at.add(length);
      if (until.isAfter(from.toDateTime())) {
        yield item.copyWith(
          startAt: at,
          endAt: item.endAt == null ? null : until,
        );
      }
    }
    day = rule.after(day);
  }
}
