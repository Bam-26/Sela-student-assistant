import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/close_day.dart';
import 'package:sela/domain/engines/item_actions.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/entities/work_session.dart';

/// Monday 19 Oct 2026, 20:00.
final now = DateTime(2026, 10, 19, 20);
const today = LocalDate(2026, 10, 19);
const tomorrow = LocalDate(2026, 10, 20);

WorkSession session(String id, DateTime start, {bool done = false}) =>
    WorkSession(
      id: id,
      startAt: start,
      endAt: start.add(const Duration(hours: 2)),
      done: done,
    );

Item task(List<WorkSession> sessions, {DateTime? dueAt}) => Item(
  id: 't',
  type: ItemType.task,
  title: 'Big data report',
  dueAt: dueAt,
  workSessions: sessions,
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, 1),
);

void main() {
  test("today's unfinished session moves to tomorrow, same time and length",
      () {
    final moved = moveToTomorrow(
      task([session('a', DateTime(2026, 10, 19, 14))]),
      now,
    );
    final s = moved.workSessions.single;
    expect(s.id, 'a');
    expect(s.startAt, DateTime(2026, 10, 20, 14));
    expect(s.endAt, DateTime(2026, 10, 20, 16));
    expect(moved.startAt, isNull);
    expect(moved.dueAt, isNull);
    expect(moved.updatedAt, now);
  });

  test('an overdue session goes to tomorrow, not the day after', () {
    final moved = moveToTomorrow(
      task([session('a', DateTime(2026, 10, 15, 9))]),
      now,
    );
    expect(moved.workSessions.single.startAt, DateTime(2026, 10, 20, 9));
  });

  test('finished and future sessions stay where they are', () {
    final done = session('done', DateTime(2026, 10, 19, 8), done: true);
    final later = session('later', DateTime(2026, 10, 22, 10));
    final moved = moveToTomorrow(
      task([done, session('open', DateTime(2026, 10, 19, 14)), later]),
      now,
    );
    expect(moved.workSessions[0], done);
    expect(moved.workSessions[1].startAt, DateTime(2026, 10, 20, 14));
    expect(moved.workSessions[2], later);
  });

  test('deadline: a later one stays, an earlier one moves to tomorrow', () {
    final open = [session('a', DateTime(2026, 10, 19, 14))];
    expect(
      moveToTomorrow(task(open, dueAt: DateTime(2026, 10, 23, 23, 59)), now)
          .dueAt,
      DateTime(2026, 10, 23, 23, 59),
    );
    expect(
      moveToTomorrow(task(open, dueAt: DateTime(2026, 10, 19, 17)), now).dueAt,
      DateTime(2026, 10, 20, 17),
    );
  });

  test('only finished sessions and no deadline: due end of tomorrow', () {
    final moved = moveToTomorrow(
      task([session('done', DateTime(2026, 10, 18, 8), done: true)]),
      now,
    );
    expect(moved.dueAt, DateTime(2026, 10, 20, 23, 59));
    expect(moved.workSessions.single.done, isTrue);
  });

  test("a moved task leaves today's checklist and shows up tomorrow", () {
    final original = task([session('a', DateTime(2026, 10, 19, 14))]);
    expect(closeDayTasks([original], today), [original]);

    final moved = moveToTomorrow(original, now);
    expect(closeDayTasks([moved], today), isEmpty);
    expect(
      tomorrowRows(
        tomorrow: tomorrow,
        occurrences: const [],
        items: [moved],
        now: now,
      ).whereType<TomorrowTask>().single.item,
      moved,
    );
  });
}
