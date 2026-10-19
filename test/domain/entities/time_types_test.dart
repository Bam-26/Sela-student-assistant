import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/time_types.dart';

void main() {
  group('LocalDate', () {
    test('ISO round-trip and validation', () {
      const date = LocalDate(2026, 3, 7);
      expect(date.toIso(), '2026-03-07');
      expect(LocalDate.parse('2026-03-07'), date);
      expect(() => LocalDate.parse('2026-02-30'), throwsFormatException);
      expect(() => LocalDate.parse('7/3/2026'), throwsFormatException);
    });

    test('weekday, addDays across month/year, mondayOfWeek', () {
      const sat = LocalDate(2026, 10, 24);
      expect(sat.weekday, DateTime.saturday);
      expect(sat.addDays(8), const LocalDate(2026, 11, 1));
      expect(
        const LocalDate(2026, 12, 31).addDays(1),
        const LocalDate(2027, 1, 1),
      );
      expect(sat.mondayOfWeek, const LocalDate(2026, 10, 19));
      expect(
        const LocalDate(2026, 10, 19).mondayOfWeek,
        const LocalDate(2026, 10, 19),
      );
    });

    test('differenceInDays and ordering', () {
      const a = LocalDate(2026, 9, 21);
      const b = LocalDate(2026, 10, 19);
      expect(b.differenceInDays(a), 28);
      expect(a.differenceInDays(b), -28);
      expect(a.isBefore(b), isTrue);
      expect(b.isAfter(a), isTrue);
      expect([b, a]..sort(), [a, b]);
    });

    test('fromDateTime drops the time; toDateTime adds minutes', () {
      final date = LocalDate.fromDateTime(DateTime(2026, 10, 19, 23, 59));
      expect(date, const LocalDate(2026, 10, 19));
      expect(date.toDateTime(14 * 60 + 30), DateTime(2026, 10, 19, 14, 30));
    });
  });

  group('MinutesOfDay', () {
    test('format and parse', () {
      expect(MinutesOfDay.format(7 * 60), '07:00');
      expect(MinutesOfDay.format(22 * 60 + 5), '22:05');
      expect(MinutesOfDay.parse('9:30'), 570);
      expect(MinutesOfDay.parse('24:00'), MinutesOfDay.perDay);
      expect(() => MinutesOfDay.parse('25:00'), throwsFormatException);
      expect(() => MinutesOfDay.parse('noon'), throwsFormatException);
    });

    test('of and fromDateTime', () {
      expect(MinutesOfDay.of(13, 15), 795);
      expect(MinutesOfDay.fromDateTime(DateTime(2026, 1, 1, 13, 15)), 795);
    });
  });
}
