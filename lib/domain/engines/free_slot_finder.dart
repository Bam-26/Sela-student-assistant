import 'package:equatable/equatable.dart';

import '../entities/time_types.dart';

/// A half-open range of minutes since midnight on one day: [start, end).
class MinuteRange extends Equatable {
  const MinuteRange(this.start, this.end);

  final int start;
  final int end;

  int get duration => end - start;
  bool get isEmpty => end <= start;

  bool overlaps(MinuteRange other) => start < other.end && other.start < end;

  /// The overlap with [other] (may be empty).
  MinuteRange intersect(MinuteRange other) => MinuteRange(
    start > other.start ? start : other.start,
    end < other.end ? end : other.end,
  );

  @override
  List<Object?> get props => [start, end];

  @override
  String toString() =>
      '${MinutesOfDay.format(start)}–${MinutesOfDay.format(end)}';
}

/// Sorts [ranges] and merges overlapping or touching ones; empty ranges are
/// dropped.
List<MinuteRange> mergeRanges(Iterable<MinuteRange> ranges) {
  final sorted = ranges.where((r) => !r.isEmpty).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  final merged = <MinuteRange>[];
  for (final r in sorted) {
    if (merged.isNotEmpty && r.start <= merged.last.end) {
      final last = merged.removeLast();
      merged.add(MinuteRange(last.start, r.end > last.end ? r.end : last.end));
    } else {
      merged.add(r);
    }
  }
  return merged;
}

/// Default shortest gap worth showing as a free slot.
const int minFreeSlotMinutes = 15;

/// Free slots on [date] inside the active window [windowStart, windowEnd)
/// (minutes of day), minus the union of [busy] ranges.
///
/// When [now] falls on [date], time before it is dropped; when [now] is on a
/// later date, there are no free slots; on an earlier date it is ignored.
/// Slots shorter than [minMinutes] are dropped.
List<MinuteRange> findFreeSlots({
  required LocalDate date,
  required int windowStart,
  required int windowEnd,
  required Iterable<MinuteRange> busy,
  DateTime? now,
  int minMinutes = minFreeSlotMinutes,
}) {
  var start = windowStart;
  if (now != null) {
    final today = LocalDate.fromDateTime(now);
    if (today.isAfter(date)) return const [];
    if (today == date) {
      final nowMinutes = MinutesOfDay.fromDateTime(now);
      if (nowMinutes > start) start = nowMinutes;
    }
  }
  final window = MinuteRange(start, windowEnd);
  if (window.isEmpty) return const [];

  final slots = <MinuteRange>[];
  var cursor = window.start;
  for (final b in mergeRanges(busy)) {
    if (b.end <= cursor) continue;
    if (b.start >= window.end) break;
    if (b.start > cursor) slots.add(MinuteRange(cursor, b.start));
    cursor = b.end;
  }
  if (cursor < window.end) slots.add(MinuteRange(cursor, window.end));
  return [
    for (final s in slots)
      if (s.duration >= minMinutes) s,
  ];
}
