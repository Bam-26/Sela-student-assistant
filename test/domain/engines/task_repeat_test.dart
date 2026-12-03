import 'package:flutter_test/flutter_test.dart';
import 'package:sela/domain/engines/item_draft.dart';
import 'package:sela/domain/engines/task_changes.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';
import 'package:sela/features/items/providers.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_repositories.dart';
import '../../helpers/sample_data.dart';

void main() {
  test('editing preserves a scheduled occurrence ending at midnight', () {
    final item = Sample.task().copyWith(
      startAt: DateTime(2026, 11, 17, 23),
      endAt: DateTime(2026, 11, 18),
      repeat: const TaskRepeat(
        kind: RepeatKind.daily,
        anchor: LocalDate(2026, 11, 20),
      ),
      dueAt: DateTime(2026, 11, 20, 23, 59),
    );
    final draft = ItemDraft.fromItem(item);
    expect(draft.endMinutes, isNull);
    expect(draft.workSessions!.single.endAt, item.endAt);
    expect(
      draft
          .toItem(id: item.id, now: DateTime(2026, 11, 17), existing: item)
          .sessions
          .single
          .endAt,
      item.endAt,
    );
  });

  test(
    'editing a recurring task preserves work scheduled before its deadline',
    () {
      const rule = TaskRepeat(
        kind: RepeatKind.weekly,
        anchor: LocalDate(2026, 11, 20),
        weekdays: [5],
      );
      final item = Sample.task().copyWith(
        done: false,
        doneAt: null,
        repeat: rule,
        dueAt: DateTime(2026, 11, 20, 23, 59),
        startAt: DateTime(2026, 11, 18, 13),
        endAt: DateTime(2026, 11, 18, 15),
      );
      final draft = ItemDraft.fromItem(item);
      expect(draft.date, const LocalDate(2026, 11, 20));
      expect(draft.scheduledDate, const LocalDate(2026, 11, 18));
      final saved = draft.toItem(
        id: item.id,
        now: DateTime(2026, 11, 17),
        existing: item,
      );
      expect(saved.dueAt, item.dueAt);
      expect(saved.startAt, isNull);
      expect(saved.sessions.single.startAt, item.startAt);
      expect(saved.endAt, isNull);
      expect(saved.sessions.single.endAt, item.endAt);
      expect(saved.repeat, rule);
    },
  );

  test('monthly clamp preserves the original day across short/leap months', () {
    const rule = TaskRepeat(
      kind: RepeatKind.monthly,
      anchor: LocalDate(2026, 1, 31),
    );
    expect(
      rule.after(const LocalDate(2026, 1, 31)),
      const LocalDate(2026, 2, 28),
    );
    expect(
      rule.after(const LocalDate(2026, 2, 28)),
      const LocalDate(2026, 3, 31),
    );
    const leap = TaskRepeat(
      kind: RepeatKind.monthly,
      anchor: LocalDate(2028, 1, 31),
    );
    expect(leap.after(leap.anchor), const LocalDate(2028, 2, 29));
  });

  test('multi-week rules retain Monday-based phase and selected weekdays', () {
    const rule = TaskRepeat(
      kind: RepeatKind.weekly,
      interval: 2,
      anchor: LocalDate(2026, 11, 16),
      weekdays: [1, 4],
    );
    expect(rule.after(rule.anchor), const LocalDate(2026, 11, 19));
    expect(
      rule.after(const LocalDate(2026, 11, 19)),
      const LocalDate(2026, 11, 30),
    );
    expect(
      rule.onOrAfter(const LocalDate(2026, 11, 25)),
      const LocalDate(2026, 11, 30),
    );
  });

  test('weekdays skip weekends; intervals/end dates are bounded', () {
    const rule = TaskRepeat(
      kind: RepeatKind.weekdays,
      anchor: LocalDate(2026, 11, 20),
    );
    expect(rule.after(rule.anchor), const LocalDate(2026, 11, 23));
    const ended = TaskRepeat(
      kind: RepeatKind.daily,
      interval: 3,
      anchor: LocalDate(2026, 11, 17),
      until: LocalDate(2026, 11, 20),
    );
    expect(ended.after(ended.anchor), const LocalDate(2026, 11, 20));
    expect(ended.after(const LocalDate(2026, 11, 20)), isNull);
    expect(TaskRepeat.fromJson(ended.toJson()), ended);
    expect(
      () => TaskRepeat.fromJson({...ended.toJson(), 'interval': 0}),
      throwsFormatException,
    );
    expect(
      () => TaskRepeat.fromJson({
        ...ended.toJson(),
        'weekdays': const [100],
      }),
      throwsFormatException,
    );
  });

  test(
    'completion preserves overdue work and a history snapshot; Undo is atomic',
    () async {
      final item = Sample.task().copyWith(
        done: false,
        doneAt: null,
        dueAt: DateTime(2026, 11, 1, 23, 59),
        repeat: const TaskRepeat(
          kind: RepeatKind.daily,
          anchor: LocalDate(2026, 11, 1),
        ),
      );
      final repo = FakeItemRepository([item]);
      final actions = ItemActions(
        repo,
        FakeClock(DateTime(2026, 11, 17)),
        () => 'history',
      );
      final change = (await actions.changeDone(item))!;
      final head = (await repo.getById(item.id))!;
      expect(head.dueAt, DateTime(2026, 11, 2, 23, 59));
      expect(head.done, isFalse);
      expect((await repo.getById('history'))!.done, isTrue);
      expect((await repo.getById('history'))!.repeat, isNull);
      expect((await repo.getById('history'))!.seriesId, item.id);
      expect(await actions.undo(change), isTrue);
      expect(await repo.getAll(), [item]);
    },
  );

  test('stale completion and stale Undo cannot overwrite newer work', () async {
    final item = Sample.task().copyWith(done: false, doneAt: null);
    final repo = FakeItemRepository([item]);
    final actions = ItemActions(
      repo,
      FakeClock(DateTime(2026, 11, 17)),
      () => 'history',
    );
    final change = (await actions.changeDone(item))!;
    expect(await actions.changeDone(item), isNull);
    final updated = (await repo.getById(item.id))!
        .copyWith(title: 'Newer edit');
    await repo.save(updated);
    expect(await actions.undo(change), isFalse);
    expect(await repo.getById(item.id), updated);
  });

  test('skip occurrence preserves series, delete following preserves history, end remains done', () async {
    final item = Sample.task().copyWith(
      done: false,
      doneAt: null,
      dueAt: DateTime(2026, 11, 17),
      repeat: const TaskRepeat(
        kind: RepeatKind.daily,
        anchor: LocalDate(2026, 11, 17),
        until: LocalDate(2026, 11, 18),
      ),
    );
    final skipped = deletionChange(
      item,
      DateTime(2026, 11, 17),
      onlyOccurrence: true,
    );
    expect(skipped.after.single.dueAt, DateTime(2026, 11, 18));
    final ended = completionChange(
      skipped.after.single,
      DateTime(2026, 11, 18),
      'unused',
    );
    expect(ended.after.single.done, isTrue);
    expect(ended.after.single.repeat, isNull);
    expect(deletionChange(item, DateTime(2026, 11, 17)).after, isEmpty);
  });

  test('draft requires a date; title edits preserve the monthly anchor', () {
    const rule = TaskRepeat(
      kind: RepeatKind.monthly,
      anchor: LocalDate(2026, 1, 31),
    );
    expect(
      const ItemDraft(
        type: ItemType.task,
        title: 'Pay',
        repeat: rule,
      ).validate(),
      DraftError.repeatNeedsDate,
    );
    final item = Sample.task().copyWith(
      repeat: rule,
      dueAt: DateTime(2026, 2, 28),
    );
    final saved = ItemDraft.fromItem(item)
        .toItem(id: item.id, now: DateTime(2026, 2, 20), existing: item);
    expect(saved.repeat!.anchor, const LocalDate(2026, 1, 31));
    expect(
      saved.repeat!.after(const LocalDate(2026, 2, 28)),
      const LocalDate(2026, 3, 31),
    );
  });
}
