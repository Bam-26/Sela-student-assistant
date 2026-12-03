import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/engines/stacked_week_layout.dart';

void main() {
  test(
    'overlaps share a full-width vertical cluster and a readable shared scale',
    () {
      final layout = StackedWeekLayout([
        [
          const MinuteRange(420, 450),
          const MinuteRange(420, 540),
          const MinuteRange(600, 615),
        ],
        [const MinuteRange(430, 440)],
      ]);
      final cluster = layout.stacks[0].first;
      expect(cluster.indices, [0, 1]);
      expect(
        layout.y(cluster.end) - layout.y(cluster.start),
        greaterThanOrEqualTo(136),
      );
      expect(layout.y(615) - layout.y(600), greaterThanOrEqualTo(68));
      for (var minute = 0; minute <= 1440; minute++) {
        expect(layout.minuteAt(layout.y(minute)), minute);
        if (minute > 0) {
          expect(layout.y(minute), greaterThan(layout.y(minute - 1)));
        }
      }
    },
  );
  test(
    'adjacent appointments stay separate and late events fit in the day',
    () {
      final layout = StackedWeekLayout([
        [
          const MinuteRange(420, 450),
          const MinuteRange(450, 480),
          const MinuteRange(1430, 1440),
        ],
      ]);
      expect(layout.stacks.single.length, 3);
      expect(layout.y(1440) - layout.y(1430), greaterThanOrEqualTo(68));
    },
  );
}
