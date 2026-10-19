import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/month_grid.dart';
import 'package:sela/domain/entities/time_types.dart';

void main() {
  test('Oct 2026 starts on Thursday → 3 leading September days', () {
    final rows = monthGrid(2026, 10);
    expect(rows.first.first, const LocalDate(2026, 9, 28));
    expect(rows.first.take(3).every((d) => d.month == 9), isTrue);
    expect(rows.first[3], const LocalDate(2026, 10, 1));
    expect(rows.first[3].weekday, DateTime.thursday);
    expect(rows, hasLength(5));
    expect(rows.last.last, const LocalDate(2026, 11, 1));
  });

  test('rows are Monday-first weeks of 7 consecutive days', () {
    for (final row in monthGrid(2026, 10)) {
      expect(row, hasLength(7));
      expect(row.first.weekday, DateTime.monday);
      for (var i = 1; i < 7; i++) {
        expect(row[i], row[i - 1].addDays(1));
      }
    }
  });

  test('6-row months', () {
    // Aug 2026: starts Saturday, 31 days. Nov 2026: starts Sunday, 30 days.
    for (final (y, m) in [(2026, 8), (2026, 11), (2027, 5)]) {
      final rows = monthGrid(y, m);
      expect(rows, hasLength(6), reason: '$y-$m');
      expect(
        rows.expand((r) => r).where((d) => d.month == m).length,
        DateTime(y, m + 1, 0).day,
      );
    }
  });

  test('February 2027 starting Monday fits in 4 rows', () {
    final rows = monthGrid(2027, 2);
    expect(rows, hasLength(4));
    expect(rows.first.first, const LocalDate(2027, 2, 1));
    expect(rows.last.last, const LocalDate(2027, 2, 28));
  });

  test('page indexes round-trip', () {
    expect(monthOfIndex(monthIndex(2026, 10)), (2026, 10));
    expect(monthIndex(2027, 1) - monthIndex(2026, 12), 1);
    const date = LocalDate(2026, 10, 22);
    expect(mondayOfIndex(weekIndex(date)), const LocalDate(2026, 10, 19));
    expect(weekIndex(const LocalDate(2026, 10, 26)) - weekIndex(date), 1);
  });
}
