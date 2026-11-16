import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/domain/parsing/past_check.dart';

void main() {
  final now = DateTime(2026, 11, 6, 21, 14);
  const today = LocalDate(2026, 11, 6);

  ParseResult r(ParseType type, {LocalDate? date, int? start}) =>
      ParseResult(type: type, title: 'x', date: date, start: start);

  test('a time earlier today is in the past', () {
    expect(
      pastKind(r(ParseType.event, date: today, start: 7 * 60), now),
      PastKind.earlierToday,
    );
  });

  test('a time without a date means today', () {
    expect(
      pastKind(r(ParseType.event, start: 7 * 60), now),
      PastKind.earlierToday,
    );
  });

  test('later today, tomorrow or no date at all is fine', () {
    expect(
      pastKind(r(ParseType.event, date: today, start: 22 * 60), now),
      null,
    );
    expect(
      pastKind(r(ParseType.event, date: today.addDays(1), start: 7 * 60), now),
      null,
    );
    expect(pastKind(r(ParseType.task), now), null);
    expect(pastKind(r(ParseType.task, date: today), now), null);
  });

  test('a day before today is in the past', () {
    expect(
      pastKind(r(ParseType.task, date: today.addDays(-1)), now),
      PastKind.earlierDay,
    );
  });

  test('notes, money and cancelled classes are not checked', () {
    for (final type in [
      ParseType.note,
      ParseType.someday,
      ParseType.expense,
      ParseType.income,
      ParseType.classCancel,
    ]) {
      expect(pastKind(r(type, date: today.addDays(-1), start: 60), now), null);
    }
  });
}
