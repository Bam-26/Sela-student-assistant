import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/recurrence_engine.dart';
import 'package:sela/domain/entities/class_exception.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/parsing/local_parser.dart';
import 'package:sela/domain/parsing/parse_outcome.dart';
import 'package:sela/domain/parsing/parse_result.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/sample_data.dart';

/// Monday 19 Oct 2026, 10:00. Data Mining meets Monday 08–10 and twice on
/// Wednesday: 09–11 and 14–16.
final now = DateTime(2026, 10, 19, 10);
final course = Sample.course();
final sessions = [
  Sample.session(),
  Sample.session(id: 'wed-am', weekday: 3, startMinutes: 9 * 60),
  Sample.session(id: 'wed-pm', weekday: 3, startMinutes: 14 * 60),
];
final engine = RecurrenceEngine(
  semester: Sample.semester(),
  courses: [course],
  sessions: sessions,
);

ParseResult parse(String text) =>
    LocalParser(clock: FakeClock(now), courses: [course]).parse(text);

ParseOutcome outcome(String text) => outcomeOf(
  parse(text),
  now: now,
  id: 'new',
  sessions: sessions,
  occurrencesOn: engine.occurrencesOn,
);

ClassException cancelled(String text) {
  final result = outcome(text);
  expect(result, isA<ClassChangeOutcome>(), reason: text);
  return (result as ClassChangeOutcome).exception;
}

ParseProblem problem(String text) {
  final result = outcome(text);
  expect(result, isA<ProblemOutcome>(), reason: text);
  return (result as ProblemOutcome).problem;
}

void main() {
  test('the parser keeps the typed time of a class cancellation', () {
    final r = parse('batal kelas Data Mining rabu jam 14:00');
    expect(r.type, ParseType.classCancel);
    expect(r.date, const LocalDate(2026, 10, 21));
    expect(r.start, 14 * 60);
  });

  test('the typed time picks that session, not the first one', () {
    final pm = cancelled('batal kelas Data Mining rabu jam 14:00');
    expect(pm.kind, ClassExceptionKind.cancelled);
    expect(pm.sessionId, 'wed-pm');
    expect(pm.date, const LocalDate(2026, 10, 21));

    expect(cancelled('batal kelas Data Mining rabu jam 09:00').sessionId,
        'wed-am');
  });

  test('a time inside a session picks the session running then', () {
    expect(cancelled('batal kelas Data Mining rabu jam 15:00').sessionId,
        'wed-pm');
  });

  test('a time with no session that day finds no class', () {
    expect(
      problem('batal kelas Data Mining rabu jam 12:00'),
      ParseProblem.noClass,
    );
  });

  test('two sessions that day and no time: ask for the time', () {
    expect(problem('Data Mining batal rabu'), ParseProblem.needsTime);
  });

  test('no date: the next session at the typed time', () {
    expect(cancelled('kelas data mining libur jam 14:00').sessionId, 'wed-pm');
  });

  test('no date and no time: still the next class not yet over', () {
    expect(cancelled('kelas data mining libur').sessionId, 'wed-am');
  });
}
