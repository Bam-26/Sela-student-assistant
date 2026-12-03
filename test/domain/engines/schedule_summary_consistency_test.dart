import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/briefing_composer.dart';
import 'package:sela/domain/engines/close_day.dart';
import 'package:sela/domain/engines/recurrence_engine.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/entities/work_session.dart';

/// Monday 19 Oct 2026, 20:00, no timetable.
final now = DateTime(2026, 10, 19, 20);
const today = LocalDate(2026, 10, 19);
const tomorrow = LocalDate(2026, 10, 20);
final created = DateTime(2026, 10, 1);

Item dailyStandup() => Item(
  id: 'standup',
  type: ItemType.event,
  title: 'Standup',
  startAt: DateTime(2026, 10, 19, 9),
  endAt: DateTime(2026, 10, 19, 9, 30),
  repeat: const TaskRepeat(kind: RepeatKind.daily, anchor: today),
  createdAt: created,
  updatedAt: created,
);

Item report({bool done = false, bool sessionDone = false}) => Item(
  id: 'report',
  type: ItemType.task,
  title: 'Report',
  done: done,
  workSessions: [
    WorkSession(
      id: 'w',
      startAt: DateTime(2026, 10, 20, 14),
      endAt: DateTime(2026, 10, 20, 16),
      done: sessionDone,
    ),
  ],
  createdAt: created,
  updatedAt: created,
);

BriefingComposer composer(List<Item> items, {String language = 'en'}) =>
    BriefingComposer(
      engine: RecurrenceEngine(
        semester: null,
        courses: const [],
        sessions: const [],
      ),
      items: items,
      languageCode: language,
    );

void main() {
  test("a daily event that started today is in Close the day's Tomorrow", () {
    final rows = tomorrowRows(
      tomorrow: tomorrow,
      occurrences: const [],
      items: [dailyStandup()],
      now: now,
    );
    final event = rows.whereType<TomorrowEvent>().single;
    expect(event.item.id, 'standup');
    expect(event.item.startAt, DateTime(2026, 10, 20, 9));
    expect(event.minutes, 9 * 60);

    // The tomorrow briefing lists the same event.
    expect(composer([dailyStandup()]).tomorrowSummary(today).body,
        contains('Standup 09:00'));
  });

  test('a one-off event on another day is not in Tomorrow', () {
    final once = dailyStandup().copyWith(repeat: null);
    expect(
      tomorrowRows(
        tomorrow: tomorrow,
        occurrences: const [],
        items: [once],
        now: now,
      ),
      isEmpty,
    );
  });

  test('a day with only a work session is not a free day', () {
    final facts = composer([report()]).factsOf(tomorrow);
    expect(facts.isFree, isFalse);
    expect(facts.work.single.session.id, 'w');

    final en = composer([report()]).morning(tomorrow).body;
    expect(en, contains('Work sessions: Report 14:00.'));
    expect(en, isNot(contains('Free day')));

    final id = composer([report()], language: 'id').morning(tomorrow).body;
    expect(id, contains('Sesi kerja: Report 14:00.'));

    expect(
      composer([report()]).tomorrowSummary(today).body,
      contains('Work sessions: Report 14:00.'),
    );
  });

  test('finished sessions and finished tasks keep the day free', () {
    expect(composer([report(sessionDone: true)]).factsOf(tomorrow).isFree,
        isTrue);
    expect(composer([report(done: true)]).factsOf(tomorrow).isFree, isTrue);
  });
}
