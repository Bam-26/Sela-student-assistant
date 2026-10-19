import 'package:equatable/equatable.dart';

import '../entities/item.dart';
import '../entities/time_types.dart';
import 'busyness.dart';
import 'class_occurrence.dart';
import 'timeline_builder.dart';

/// What a month-cell dot stands for.
enum DayMarkerKind { course, event, task }

/// One dot in a month cell. [colorIndex] is the course palette index for
/// [DayMarkerKind.course] (null otherwise).
class DayMarker extends Equatable {
  const DayMarker.course(int this.colorIndex) : kind = DayMarkerKind.course;
  const DayMarker.event() : kind = DayMarkerKind.event, colorIndex = null;
  const DayMarker.task() : kind = DayMarkerKind.task, colorIndex = null;

  final DayMarkerKind kind;
  final int? colorIndex;

  @override
  List<Object?> get props => [kind, colorIndex];
}

/// Most dots a month cell shows before "+n".
const int maxDayDots = 3;

/// A compact summary of one date for the month grid.
class DaySummary extends Equatable {
  const DaySummary({
    required this.markers,
    required this.hasDeadline,
    required this.busyness,
  });

  static const empty = DaySummary(markers: [], hasDeadline: false, busyness: 0);

  /// Classes that happen, events and unfinished scheduled tasks, by start.
  final List<DayMarker> markers;

  /// Whether an unfinished task is due on this date.
  final bool hasDeadline;

  /// 0..1, see [dayBusyness].
  final double busyness;

  /// The first [maxDayDots] markers.
  List<DayMarker> get dots => markers.take(maxDayDots).toList();

  /// How many markers do not fit ("+n").
  int get overflow =>
      markers.length > maxDayDots ? markers.length - maxDayDots : 0;

  @override
  List<Object?> get props => [markers, hasDeadline, busyness];
}

/// Summarizes [date]: one marker per busy class / event / unfinished
/// scheduled task (by start time), the deadline flag and busy-ness within
/// the active window.
DaySummary summarizeDay({
  required LocalDate date,
  required Iterable<ClassOccurrence> occurrences,
  required Iterable<Item> items,
  required int windowStart,
  required int windowEnd,
}) {
  final entries =
      scheduledEntries(
          date: date,
          occurrences: occurrences,
          items: items,
        ).where((e) => e.isBusy).toList()
        ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
  final markers = [
    for (final e in entries)
      switch (e.kind) {
        TimelineEntryKind.classOccurrence => DayMarker.course(
          e.occurrence!.course.colorIndex,
        ),
        TimelineEntryKind.event => const DayMarker.event(),
        _ => const DayMarker.task(),
      },
  ];
  final hasDeadline = items.any(
    (i) =>
        i.type == ItemType.task &&
        !i.done &&
        i.dueAt != null &&
        LocalDate.fromDateTime(i.dueAt!) == date,
  );
  return DaySummary(
    markers: markers,
    hasDeadline: hasDeadline,
    busyness: busyScore(
      windowStart: windowStart,
      windowEnd: windowEnd,
      busy: [for (final e in entries) e.range],
    ),
  );
}
