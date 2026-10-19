import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/class_occurrence.dart';
import 'package:sela/domain/engines/day_summary.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';

import '../../helpers/sample_data.dart';

const day = LocalDate(2026, 10, 20);

ClassOccurrence occ(int startHour, int color, {OccurrenceStatus? status}) =>
    ClassOccurrence(
      course: Sample.course().copyWith(colorIndex: color),
      date: day,
      startMinutes: startHour * 60,
      endMinutes: startHour * 60 + 60,
      status: status ?? OccurrenceStatus.normal,
    );

Item item(
  ItemType type, {
  DateTime? startAt,
  DateTime? dueAt,
  bool done = false,
}) => Item(
  id: '$type-$startAt-$dueAt',
  type: type,
  title: 'x',
  startAt: startAt,
  dueAt: dueAt,
  done: done,
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, 1),
);

DaySummary summarize(List<ClassOccurrence> o, List<Item> items) => summarizeDay(
  date: day,
  occurrences: o,
  items: items,
  windowStart: 8 * 60,
  windowEnd: 18 * 60,
);

void main() {
  test('markers by start time; cancelled classes and done tasks skipped', () {
    final s = summarize(
      [occ(10, 3), occ(8, 1), occ(12, 5, status: OccurrenceStatus.cancelled)],
      [
        item(ItemType.event, startAt: DateTime(2026, 10, 20, 9)),
        item(ItemType.task, startAt: DateTime(2026, 10, 20, 14), done: true),
      ],
    );
    expect(s.markers, const [
      DayMarker.course(1),
      DayMarker.event(),
      DayMarker.course(3),
    ]);
    expect(s.overflow, 0);
    // 08–11 busy of 08–18.
    expect(s.busyness, closeTo(0.3, 1e-9));
  });

  test('more than 3 → 3 dots + overflow', () {
    final s = summarize(
      [occ(8, 0), occ(10, 1), occ(12, 2), occ(14, 3)],
      [item(ItemType.task, startAt: DateTime(2026, 10, 20, 16))],
    );
    expect(s.dots, hasLength(3));
    expect(s.overflow, 2);
    expect(s.markers.last, const DayMarker.task());
  });

  test('deadline only for unfinished tasks due that day', () {
    expect(
      summarize([], [
        item(ItemType.task, dueAt: DateTime(2026, 10, 20, 23, 59)),
      ]).hasDeadline,
      isTrue,
    );
    expect(
      summarize([], [
        item(ItemType.task, dueAt: DateTime(2026, 10, 20, 12), done: true),
        item(ItemType.task, dueAt: DateTime(2026, 10, 21, 12)),
      ]).hasDeadline,
      isFalse,
    );
    expect(summarize([], []), DaySummary.empty);
  });
}
