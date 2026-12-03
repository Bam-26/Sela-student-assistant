import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/free_slot_finder.dart';
import 'package:sela/domain/engines/item_draft.dart';
import 'package:sela/domain/engines/task_changes.dart';
import 'package:sela/domain/engines/timeline_builder.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/domain/entities/work_session.dart';

void main() {
  final now = DateTime(2026, 12, 2);
  final first = WorkSession(
    id: 'one',
    startAt: DateTime(2026, 12, 2, 14),
    endAt: DateTime(2026, 12, 2, 16),
  );
  final second = WorkSession(
    id: 'two',
    startAt: DateTime(2026, 12, 3, 23),
    endAt: DateTime(2026, 12, 4, 1),
  );
  Item task() => Item(
    id: 'task',
    type: ItemType.task,
    title: 'Tugas big data',
    dueAt: DateTime(2026, 12, 5, 22),
    workSessions: [first, second],
    createdAt: now,
    updatedAt: now,
  );

  test(
    'deadline edit preserves all work sessions and can clear deadline time',
    () {
      final original = task();
      final draft = ItemDraft.fromItem(original);
      expect(draft.date, const LocalDate(2026, 12, 5));
      expect(draft.startMinutes, isNull);
      expect(draft.dueMinutes, 22 * 60);
      final changed = ItemDraft(
        type: ItemType.task,
        title: original.title,
        date: const LocalDate(2026, 12, 7),
        dueMinutes: 1439,
      ).toItem(id: original.id, now: now, existing: original);
      expect(changed.dueAt, DateTime(2026, 12, 7, 23, 59));
      expect(changed.sessions, original.sessions);
      expect(changed.startAt, isNull);
    },
  );

  test(
    'legacy schedule becomes a separate session without losing duration',
    () {
      final legacy = task().copyWith(
        workSessions: [],
        startAt: first.startAt,
        endAt: first.endAt,
      );
      final saved = ItemDraft.fromItem(legacy)
          .toItem(id: legacy.id, now: now, existing: legacy);
      expect(saved.dueAt, legacy.dueAt);
      expect(saved.startAt, isNull);
      expect(saved.sessions.single.startAt, first.startAt);
      expect(saved.sessions.single.endAt, first.endAt);
      expect(saved.normalizeSchedule().sessions, saved.sessions);
      expect(Item.fromJson(saved.toJson()), saved);
      final oldJson = legacy.toJson()..remove('workSessions');
      expect(Item.fromJson(oldJson).sessions.single.startAt, first.startAt);
    },
  );

  test(
    'multiple and overnight sessions appear separately and clip at midnight',
    () {
      final entries = scheduledEntries(
        date: const LocalDate(2026, 12, 3),
        occurrences: [],
        items: [task()],
      );
      expect(entries.single.session, second);
      expect(entries.single.range, const MinuteRange(1380, 1440));
      final next = scheduledEntries(
        date: const LocalDate(2026, 12, 4),
        occurrences: [],
        items: [task()],
      );
      expect(next.single.range, const MinuteRange(0, 60));
      final sameDay = task().copyWith(
        workSessions: [
          first,
          first.copyWith(
            startAt: first.startAt.add(const Duration(hours: 3)),
            endAt: first.endAt.add(const Duration(hours: 3)),
          ),
        ],
      );
      expect(
        scheduledEntries(
          date: const LocalDate(2026, 12, 2),
          occurrences: [],
          items: [sameDay],
        ),
        hasLength(2),
      );
    },
  );

  test('finishing a session leaves task pending and deadline unchanged', () {
    final original = task();
    final changed = original.copyWith(
      workSessions: [first.copyWith(done: true), second],
    );
    final entry = scheduledEntries(
      date: const LocalDate(2026, 12, 2),
      occurrences: [],
      items: [changed],
    ).single;
    expect(entry.isBusy, isFalse);
    expect(changed.done, isFalse);
    expect(changed.dueAt, original.dueAt);
  });

  test('recurrence completion retains sessions in history and clears the next occurrence', () {
    final original = task().copyWith(
      repeat: const TaskRepeat(
        kind: RepeatKind.daily,
        anchor: LocalDate(2026, 12, 5),
      ),
    );
    final change = completionChange(original, now, 'history');
    expect(change.after.first.sessions, original.sessions);
    expect(change.after.last.sessions, isEmpty);
    expect(change.reversed.after.single, original);
  });
}
