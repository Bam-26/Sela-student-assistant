import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/academic_week.dart';
import 'package:sela/domain/entities/semester.dart';
import 'package:sela/domain/entities/time_types.dart';

void main() {
  // Monday 7 Sep 2026.
  const sem = Semester(
    id: 's',
    name: 'Sep 2026',
    week1Monday: LocalDate(2026, 9, 7),
  );
  // Calendar week 8 (26 Oct – 1 Nov) is a mid-semester break.
  final withBreak = sem.copyWith(breakWeeks: [8]);

  group('academicWeek', () {
    test('week 1 Monday is week 1', () {
      expect(const LocalDate(2026, 9, 7).weekday, 1);
      expect(academicWeek(const LocalDate(2026, 9, 7), sem), 1);
    });

    test('Sunday of week 1 is still week 1', () {
      expect(academicWeek(const LocalDate(2026, 9, 13), sem), 1);
    });

    test('next Monday is week 2', () {
      expect(academicWeek(const LocalDate(2026, 9, 14), sem), 2);
    });

    test('week 14 (last teaching week)', () {
      expect(academicWeek(const LocalDate(2026, 12, 7), sem), 14);
      expect(academicWeek(const LocalDate(2026, 12, 13), sem), 14);
    });

    test('after the semester ends → null', () {
      expect(academicWeek(const LocalDate(2026, 12, 14), sem), isNull);
      expect(academicWeek(const LocalDate(2027, 3, 1), sem), isNull);
    });

    test('before the semester starts → null', () {
      expect(academicWeek(const LocalDate(2026, 9, 6), sem), isNull);
      expect(academicWeek(const LocalDate(2026, 1, 1), sem), isNull);
    });

    test('break week → null', () {
      expect(academicWeek(const LocalDate(2026, 10, 26), withBreak), isNull);
      expect(academicWeek(const LocalDate(2026, 11, 1), withBreak), isNull);
    });

    test('week before a break is unaffected', () {
      expect(academicWeek(const LocalDate(2026, 10, 25), withBreak), 7);
    });

    test('week after a break continues the numbering', () {
      expect(academicWeek(const LocalDate(2026, 11, 2), withBreak), 8);
    });

    test('a break pushes the semester end out by one week', () {
      expect(academicWeek(const LocalDate(2026, 12, 14), withBreak), 14);
      expect(academicWeek(const LocalDate(2026, 12, 21), withBreak), isNull);
    });

    test('two breaks are both skipped', () {
      final twoBreaks = sem.copyWith(breakWeeks: [3, 8]);
      expect(academicWeek(const LocalDate(2026, 9, 21), twoBreaks), isNull);
      expect(academicWeek(const LocalDate(2026, 9, 28), twoBreaks), 3);
      expect(academicWeek(const LocalDate(2026, 11, 2), twoBreaks), 7);
    });

    test('custom week count', () {
      final short = sem.copyWith(weekCount: 2);
      expect(academicWeek(const LocalDate(2026, 9, 20), short), 2);
      expect(academicWeek(const LocalDate(2026, 9, 21), short), isNull);
    });
  });

  group('dateOf', () {
    test('week 1 Monday is week1Monday', () {
      expect(dateOf(1, 1, sem), const LocalDate(2026, 9, 7));
    });

    test('week 1 Saturday', () {
      expect(dateOf(1, 6, sem), const LocalDate(2026, 9, 12));
    });

    test('skips break weeks', () {
      expect(dateOf(7, 1, withBreak), const LocalDate(2026, 10, 19));
      expect(dateOf(8, 1, withBreak), const LocalDate(2026, 11, 2));
    });

    test('round-trips with academicWeek for every teaching day', () {
      for (var w = 1; w <= 14; w++) {
        for (var d = 1; d <= 7; d++) {
          final date = dateOf(w, d, withBreak);
          expect(date.weekday, d);
          expect(academicWeek(date, withBreak), w);
        }
      }
    });

    test('out-of-range week or weekday throws', () {
      expect(() => dateOf(0, 1, sem), throwsRangeError);
      expect(() => dateOf(15, 1, sem), throwsRangeError);
      expect(() => dateOf(1, 8, sem), throwsRangeError);
    });

    test('semesterLastDay is the Sunday of the last teaching week', () {
      expect(semesterLastDay(sem), const LocalDate(2026, 12, 13));
      expect(semesterLastDay(withBreak), const LocalDate(2026, 12, 20));
    });
  });
}
