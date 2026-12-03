import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/recurrence_engine.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/sample_data.dart';

final now = DateTime(2026, 10, 19, 10);
final clock = FakeClock(now);

/// Sample course "Data Mining" (SWE403) meets Mondays 08–10 and
/// Wednesdays 14–16.
final course = Sample.course();
final sessions = [
  Sample.session(),
  Sample.session(id: 'session-wed', weekday: 3, startMinutes: 14 * 60),
];
final engine = RecurrenceEngine(
  semester: Sample.semester(),
  courses: [course],
  sessions: sessions,
);

ParseOutcome outcome(String text, {String currency = 'MYR'}) {
  final r = LocalParser(clock: clock, courses: [course]).parse(text);
  return outcomeOf(
    r,
    now: now,
    id: 'new',
    sessions: sessions,
    occurrencesOn: engine.occurrencesOn,
  );
}

void main() {
  test('task with a date has a deadline and ignores legacy estimates', () {
    final item =
        (outcome('submit report next friday 2 jam') as ItemOutcome).item;
    expect(item.type, ItemType.task);
    expect(item.title, 'submit report');
    expect(item.dueAt, DateTime(2026, 10, 30, 23, 59));
    expect(item.estimateMinutes, isNull);
    expect(item.startAt, isNull);
    expect(item.source, ItemSource.parser);
  });

  test('event → start/end on the date, venue as location', () {
    final item = (outcome('meeting 10-12 sabtu @library') as ItemOutcome).item;
    expect(item.type, ItemType.event);
    expect(item.startAt, DateTime(2026, 10, 24, 10));
    expect(item.endAt, DateTime(2026, 10, 24, 12));
    expect(item.location, 'library');
  });

  test('event without a time cannot be saved', () {
    const r = ParseResult(type: ParseType.event, title: 'Party');
    expect(
      (outcomeOf(r, now: now, id: 'x') as ProblemOutcome).problem,
      ParseProblem.needsTime,
    );
  });

  test('expense → amount, currency, category, spent now', () {
    final e = (outcome('RM12 lunch') as ExpenseOutcome).expense;
    expect(e.amountMinor, 1200);
    expect(e.currency, 'MYR');
    expect(e.category, ExpenseCategory.food);
    expect(e.note, 'lunch');
    expect(e.spentAt, now);
  });

  test('expense without an amount cannot be saved', () {
    const r = ParseResult(type: ParseType.expense, title: 'lunch');
    expect(
      (outcomeOf(r, now: now, id: 'x') as ProblemOutcome).problem,
      ParseProblem.needsAmount,
    );
  });

  test('class cancel → cancels that weekday occurrence', () {
    final e =
        (outcome('Data Mining batal rabu') as ClassChangeOutcome).exception;
    expect(e.kind, ClassExceptionKind.cancelled);
    expect(e.sessionId, 'session-wed');
    expect(e.date, const LocalDate(2026, 10, 21));
  });

  test('class cancel without a date → the next class not yet over', () {
    // Monday's 08–10 class ended at 10:00, so Wednesday's is next.
    final e =
        (outcome('kelas data mining libur') as ClassChangeOutcome).exception;
    expect(e.date, const LocalDate(2026, 10, 21));
  });

  test('class cancel on a day without that class → noClass', () {
    expect(
      (outcome('Data Mining batal jumat') as ProblemOutcome).problem,
      ParseProblem.noClass,
    );
  });

  test('replacement class → extra exception, usual length', () {
    final e = (outcome(
      'kelas pengganti Data Mining besok jam 3 di A3-204',
    ) as ClassChangeOutcome).exception;
    expect(e.kind, ClassExceptionKind.extra);
    expect(e.date, const LocalDate(2026, 10, 20));
    expect(e.newDate, const LocalDate(2026, 10, 20));
    expect(e.newStartMinutes, 15 * 60);
    expect(e.newEndMinutes, 17 * 60);
    expect(e.newVenue, 'A3-204');
    expect(e.sessionId, isNull);
  });

  test('note and someday', () {
    final note = (outcome('ide: fitur filter wifi') as ItemOutcome).item;
    expect(note.type, ItemType.note);
    expect(note.title, 'fitur filter wifi');
    final idea = (outcome('mau coba cafe Y nanti') as ItemOutcome).item;
    expect(idea.type, ItemType.someday);
    expect(idea.dueAt, isNull);
  });

  test('AI results are saved with source ai', () {
    const r = ParseResult(
      type: ParseType.task,
      title: 'x',
      origin: ParseOrigin.ai,
    );
    expect(
      (outcomeOf(r, now: now, id: 'x') as ItemOutcome).item.source,
      ItemSource.ai,
    );
  });
}
