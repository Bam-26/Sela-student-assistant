import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/engines/overlap_layout.dart';

MinuteRange h(double from, double to) =>
    MinuteRange((from * 60).round(), (to * 60).round());

void main() {
  test('no overlap → every block gets one full-width column', () {
    final slots = packColumns([h(8, 10), h(10, 12), h(13, 14)]);
    expect(slots, everyElement(const OverlapSlot(0, 1)));
  });

  test('3 mutually overlapping blocks → 3 columns', () {
    final slots = packColumns([h(9, 12), h(10, 11), h(10.5, 13)]);
    expect(slots, const [
      OverlapSlot(0, 3),
      OverlapSlot(1, 3),
      OverlapSlot(2, 3),
    ]);
  });

  test('chain A–B, B–C (A and C apart) → 2 columns, C reuses A’s', () {
    final a = h(8, 10);
    final b = h(9, 11);
    final c = h(10, 12);
    expect(packColumns([a, b, c]), const [
      OverlapSlot(0, 2),
      OverlapSlot(1, 2),
      OverlapSlot(0, 2),
    ]);
  });

  test('keeps input order and separates independent clusters', () {
    final slots = packColumns([h(14, 15), h(8, 10), h(14.5, 16), h(9, 9.5)]);
    expect(slots, const [
      OverlapSlot(0, 2),
      OverlapSlot(0, 2),
      OverlapSlot(1, 2),
      OverlapSlot(1, 2),
    ]);
  });

  test('empty input and zero-length ranges', () {
    expect(packColumns(const []), isEmpty);
    expect(packColumns([h(9, 9), h(9, 10)]), const [
      OverlapSlot(0, 2),
      OverlapSlot(1, 2),
    ]);
  });
}
