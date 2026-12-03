import 'dart:math' as math;

import 'free_slot_finder.dart';

/// The week shares one expanded time axis. Inserted space at a cluster's
/// end reserves readable cards without changing dates or stored times.
class StackedWeekLayout {
  StackedWeekLayout(
    List<List<MinuteRange>> days, {
    this.minimumHeight = 68,
    this.pixelsPerHour = 56,
  }) {
    for (final ranges in days) {
      final order = List.generate(ranges.length, (i) => i)
        ..sort((a, b) {
          final start = ranges[a].start.compareTo(ranges[b].start);
          return start != 0 ? start : ranges[a].end.compareTo(ranges[b].end);
        });
      final groups = <WeekStack>[];
      for (final i in order) {
        final r = ranges[i];
        if (groups.isEmpty || r.start >= groups.last.end) {
          groups.add(WeekStack(r.start, math.max(r.start + 1, r.end), [i]));
        } else {
          groups.last.indices.add(i);
          groups.last.end = math.max(groups.last.end, r.end);
        }
      }
      stacks.add(groups);
    }
    final all = stacks.expand((g) => g).toList()
      ..sort((a, b) => a.end.compareTo(b.end));
    for (final group in all) {
      final missing =
          minimumHeight * group.indices.length -
          (y(group.end) - y(group.start));
      if (missing > 0) _extra[group.end] = (_extra[group.end] ?? 0) + missing;
    }
  }
  final double minimumHeight, pixelsPerHour;
  final stacks = <List<WeekStack>>[];
  final _extra = <int, double>{};
  double y(int minute) =>
      minute / 60 * pixelsPerHour +
      _extra.entries
          .where((e) => e.key <= minute)
          .fold(0.0, (s, e) => s + e.value);
  int minuteAt(double position) {
    var low = 0, high = 1440;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (y(mid) < position) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    return low;
  }
}

class WeekStack {
  WeekStack(this.start, this.end, this.indices);
  final int start;
  int end;
  final List<int> indices;
}
