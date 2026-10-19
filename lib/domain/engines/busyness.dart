import '../entities/item.dart';
import '../entities/time_types.dart';
import 'class_occurrence.dart';
import 'free_slot_finder.dart';
import 'timeline_builder.dart';

/// Share of the active window [windowStart, windowEnd) covered by [busy]
/// (overlaps counted once), from 0.0 (free) to 1.0 (fully booked).
/// An empty window gives 0.
double busyScore({
  required int windowStart,
  required int windowEnd,
  required Iterable<MinuteRange> busy,
}) {
  final window = MinuteRange(windowStart, windowEnd);
  if (window.isEmpty) return 0;
  var minutes = 0;
  for (final r in mergeRanges(busy)) {
    final overlap = r.intersect(window);
    if (!overlap.isEmpty) minutes += overlap.duration;
  }
  return minutes / window.duration;
}

/// Busy-ness of [date] for the month heat tint: busy minutes (classes that
/// happen, events, unfinished scheduled tasks) / active minutes.
double dayBusyness({
  required LocalDate date,
  required Iterable<ClassOccurrence> occurrences,
  required Iterable<Item> items,
  required int windowStart,
  required int windowEnd,
}) => busyScore(
  windowStart: windowStart,
  windowEnd: windowEnd,
  busy: busyRanges(date: date, occurrences: occurrences, items: items),
);
