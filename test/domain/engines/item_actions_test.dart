import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/item_actions.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/time_types.dart';

final now = DateTime(2026, 10, 19, 9, 30);

Item task({
  DateTime? startAt,
  DateTime? endAt,
  DateTime? dueAt,
  bool done = false,
}) => Item(
  id: 't',
  type: ItemType.task,
  title: 'Read paper',
  startAt: startAt,
  endAt: endAt,
  dueAt: dueAt,
  done: done,
  doneAt: done ? DateTime(2026, 10, 18) : null,
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, 1),
);

void main() {
  group('toggleDone', () {
    test('marks done with doneAt = now, and back', () {
      final done = toggleDone(task(), now);
      expect(done.done, isTrue);
      expect(done.doneAt, now);
      expect(done.updatedAt, now);
      final undone = toggleDone(done, now);
      expect(undone.done, isFalse);
      expect(undone.doneAt, isNull);
    });
  });

  group('moveToTomorrow', () {
    test('scheduled item keeps its time of day and length', () {
      final moved = moveToTomorrow(
        task(
          startAt: DateTime(2026, 10, 19, 13),
          endAt: DateTime(2026, 10, 19, 15),
        ),
        now,
      );
      expect(moved.startAt, DateTime(2026, 10, 20, 13));
      expect(moved.endAt, DateTime(2026, 10, 20, 15));
      expect(moved.updatedAt, now);
    });

    test('an overdue scheduled item goes to tomorrow, not the day after', () {
      final moved = moveToTomorrow(
        task(startAt: DateTime(2026, 10, 15, 8)),
        now,
      );
      expect(moved.startAt, DateTime(2026, 10, 20, 8));
    });

    test('a later due date stays; an earlier one moves to tomorrow', () {
      final keep = moveToTomorrow(
        task(
          startAt: DateTime(2026, 10, 19, 13),
          dueAt: DateTime(2026, 10, 23, 23, 59),
        ),
        now,
      );
      expect(keep.dueAt, DateTime(2026, 10, 23, 23, 59));
      final bump = moveToTomorrow(
        task(
          startAt: DateTime(2026, 10, 19, 13),
          dueAt: DateTime(2026, 10, 19, 17),
        ),
        now,
      );
      expect(bump.dueAt, DateTime(2026, 10, 20, 17));
    });

    test('unscheduled task: due date moves to tomorrow, same time', () {
      final moved = moveToTomorrow(
        task(dueAt: DateTime(2026, 10, 19, 23, 59)),
        now,
      );
      expect(moved.dueAt, DateTime(2026, 10, 20, 23, 59));
      expect(moved.startAt, isNull);
    });

    test('no dates at all: due end of tomorrow; done is cleared', () {
      final moved = moveToTomorrow(task(done: true), now);
      expect(moved.dueAt, DateTime(2026, 10, 20, 23, 59));
      expect(moved.done, isFalse);
      expect(moved.doneAt, isNull);
    });
  });

  test('moveToSomeday clears dates and done', () {
    final idea = moveToSomeday(
      task(
        startAt: DateTime(2026, 10, 19, 13),
        endAt: DateTime(2026, 10, 19, 14),
        dueAt: DateTime(2026, 10, 20),
        done: true,
      ),
      now,
    );
    expect(idea.type, ItemType.someday);
    expect(
      [idea.startAt, idea.endAt, idea.dueAt, idea.doneAt],
      [null, null, null, null],
    );
    expect(idea.done, isFalse);
    expect(idea.title, 'Read paper');
  });

  test('promoteToTask makes a task due at the end of the picked day', () {
    final idea = moveToSomeday(task(), now);
    final promoted = promoteToTask(idea, const LocalDate(2026, 10, 24), now);
    expect(promoted.type, ItemType.task);
    expect(promoted.dueAt, DateTime(2026, 10, 24, 23, 59));
    expect(promoted.startAt, isNull);
    expect(promoted.updatedAt, now);
  });
}
