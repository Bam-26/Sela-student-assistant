import '../entities/time_types.dart';
import 'parse_result.dart';

/// How a parsed task, event or replacement class lies in the past.
enum PastKind {
  /// Today, at a time that has already gone ("jam 7" typed at 21:00).
  earlierToday,

  /// On a day before today.
  earlierDay,
}

/// Whether [r] points to a moment before [now], so the preview can warn
/// before it is saved. A missing date with a time means today (as on save).
/// Only tasks, events and replacement classes are checked: notes, wishes and
/// money have no "when", and a cancelled class may be logged afterwards.
PastKind? pastKind(ParseResult r, DateTime now) {
  if (r.cancelExisting) return null;
  final checked =
      r.type == ParseType.task ||
      r.type == ParseType.event ||
      r.type == ParseType.classExtra;
  if (!checked) return null;
  final today = LocalDate.fromDateTime(now);
  final start = r.start;
  final date = r.date ?? (start != null ? today : null);
  if (date == null) return null;
  if (date.isBefore(today)) return PastKind.earlierDay;
  if (date != today || start == null) return null;
  return date.toDateTime(start).isBefore(now) ? PastKind.earlierToday : null;
}
