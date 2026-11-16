import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/class_occurrence.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/engines/timeline_builder.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/today/day_changes.dart';

import '../../helpers/sample_data.dart';

const _date = LocalDate(2026, 10, 19);

TimelineEntry _class(
  int start,
  OccurrenceStatus status, {
  LocalDate? originalDate,
}) => TimelineEntry.occurrence(
  ClassOccurrence(
    course: Sample.course(),
    date: _date,
    startMinutes: start,
    endMinutes: start + 60,
    status: status,
    originalDate: originalDate,
  ),
);

void main() {
  group('dayChangeCount', () {
    test('ignores regular classes and free slots', () {
      expect(
        dayChangeCount([
          _class(480, OccurrenceStatus.normal),
          TimelineEntry.freeSlot(const MinuteRange(540, 600)),
        ]),
        0,
      );
    });

    test('counts each kind of change', () {
      expect(
        dayChangeCount([
          _class(480, OccurrenceStatus.cancelled),
          _class(600, OccurrenceStatus.venueChanged),
          _class(720, OccurrenceStatus.extra),
        ]),
        3,
      );
    });

    test('a class moved within the day counts once', () {
      expect(
        dayChangeCount([
          _class(480, OccurrenceStatus.movedAway),
          _class(960, OccurrenceStatus.movedHere, originalDate: _date),
        ]),
        1,
      );
    });

    test('a class moved here from another day counts', () {
      expect(
        dayChangeCount([
          _class(
            960,
            OccurrenceStatus.movedHere,
            originalDate: const LocalDate(2026, 10, 16),
          ),
        ]),
        1,
      );
    });
  });

  group('nextClassIndex', () {
    test('skips finished, cancelled and moved-away classes', () {
      final entries = [
        _class(480, OccurrenceStatus.normal),
        _class(600, OccurrenceStatus.cancelled),
        _class(660, OccurrenceStatus.movedAway),
        _class(720, OccurrenceStatus.venueChanged),
      ];
      expect(nextClassIndex(entries, 590), 3);
    });

    test('a running class is the next one', () {
      expect(nextClassIndex([_class(480, OccurrenceStatus.normal)], 500), 0);
    });

    test('null when no class is left', () {
      expect(
        nextClassIndex([_class(480, OccurrenceStatus.normal)], 540),
        isNull,
      );
    });
  });
}
