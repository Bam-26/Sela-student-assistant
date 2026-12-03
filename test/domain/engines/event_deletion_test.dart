import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/db/database.dart';
import 'package:sela/data/repositories/drift_item_repository.dart';
import 'package:sela/domain/engines/event_deletion.dart';
import 'package:sela/domain/engines/event_recurrence.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';

import '../../helpers/fake_repositories.dart';

final now = DateTime(2026, 12, 2);
Item event(TaskRepeat rule) => Item(
  id: 'series',
  type: ItemType.event,
  title: 'Meeting',
  startAt: rule.anchor.toDateTime(22 * 60),
  endAt: rule.anchor.toDateTime().add(const Duration(days: 1, hours: 2)),
  repeat: rule,
  createdAt: now,
  updatedAt: now,
);
List<DateTime?> dates(Iterable<Item> items, LocalDate from, LocalDate to) => [
  for (final item in items)
    for (final occurrence in eventInstances(item, from, to)) occurrence.startAt,
]..sort((a, b) => a!.compareTo(b!));

void main() {
  test('split series persists and restores atomically in SQLite', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = DriftItemRepository(db);
    final item = event(
      const TaskRepeat(
        kind: RepeatKind.daily,
        anchor: LocalDate(2026, 12, 2),
        until: LocalDate(2026, 12, 6),
      ),
    );
    await repo.save(item);
    final stored = (await repo.getById(item.id))!;
    final change = eventDeletionChange(
      stored,
      const LocalDate(2026, 12, 4),
      now,
      onlyOccurrence: true,
      followingId: 'following',
    );
    expect(await repo.apply(change), isTrue);
    final parts = await repo.getAll();
    expect(parts.length, 2);
    expect(
      dates(
        parts.map((part) => Item.fromJson(part.toJson())),
        const LocalDate(2026, 12, 2),
        const LocalDate(2026, 12, 8),
      ),
      [
        for (final d in [2, 3, 5, 6]) DateTime(2026, 12, d, 22),
      ],
    );
    expect(await repo.apply(change.reversed), isTrue);
    expect(await repo.getAll(), [stored]);
  });
  for (final only in [true, false]) {
    for (final day in [2, 4, 6]) {
      test(
        'daily delete $day only=$only preserves history, bounds and Undo',
        () async {
          final item = event(
            const TaskRepeat(
              kind: RepeatKind.daily,
              anchor: LocalDate(2026, 12, 2),
              until: LocalDate(2026, 12, 6),
            ),
          );
          final repo = FakeItemRepository([item]);
          final change = eventDeletionChange(
            item,
            LocalDate(2026, 12, day),
            now,
            onlyOccurrence: only,
            followingId: 'following',
          );
          expect(await repo.apply(change), isTrue);
          final saved = await repo.getAll();
          expect(
            dates(
              saved,
              const LocalDate(2026, 12, 2),
              const LocalDate(2026, 12, 8),
            ),
            [
              for (var d = 2; d <= 6; d++)
                if (only ? d != day : d < day) DateTime(2026, 12, d, 22),
            ],
          );
          for (final part in saved) {
            expect(
              part.endAt!.difference(part.startAt!),
              const Duration(hours: 4),
            );
          }
          expect(await repo.apply(change.reversed), isTrue);
          expect(await repo.getAll(), [item]);
        },
      );
    }
  }
  for (final rule in [
    const TaskRepeat(kind: RepeatKind.monthly, anchor: LocalDate(2026, 1, 31)),
    const TaskRepeat(
      kind: RepeatKind.weekly,
      anchor: LocalDate(2026, 1, 5),
      interval: 2,
      weekdays: [1, 4],
    ),
  ]) {
    test(
      'single deletion preserves ${rule.kind} phase after repeated splitting',
      () {
        final item = event(rule);
        final from = rule.anchor;
        final to = from.addDays(180);
        final original = eventInstances(item, from, to).toList();
        final selected = LocalDate.fromDateTime(original[2].startAt!);
        final change = eventDeletionChange(
          item,
          selected,
          now,
          onlyOccurrence: true,
          followingId: 'following',
        );
        final suffix = change.after.last;
        final selectedAgain = LocalDate.fromDateTime(original[4].startAt!);
        final second = eventDeletionChange(
          suffix,
          selectedAgain,
          now,
          onlyOccurrence: true,
          followingId: 'following-again',
        );
        expect(dates([change.after.first, ...second.after], from, to), [
          for (var i = 0; i < original.length; i++)
            if (i != 2 && i != 4) original[i].startAt,
        ]);
      },
    );
  }
  test(
    'rejects non-occurrence and stale changes; Undo does not overwrite edits',
    () async {
      final item = event(
        const TaskRepeat(
          kind: RepeatKind.daily,
          anchor: LocalDate(2026, 12, 2),
          interval: 2,
        ),
      );
      expect(
        () => eventDeletionChange(
          item,
          const LocalDate(2026, 12, 3),
          now,
          onlyOccurrence: true,
          followingId: 'following',
        ),
        throwsFormatException,
      );
      final repo = FakeItemRepository([item]);
      final change = eventDeletionChange(
        item,
        const LocalDate(2026, 12, 4),
        now,
        onlyOccurrence: true,
        followingId: 'following',
      );
      expect(await repo.apply(change), isTrue);
      expect(await repo.apply(change), isFalse);
      await repo.save(change.after.last.copyWith(title: 'New title'));
      expect(await repo.apply(change.reversed), isFalse);
    },
  );
}
