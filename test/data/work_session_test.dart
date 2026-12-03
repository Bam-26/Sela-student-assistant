@Tags(['db'])
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/data/db/database.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/work_session.dart';
import 'package:sela/features/items/work_session_actions.dart';

void main() {
  final now = DateTime(2026, 12, 2);
  final task = Item(
    id: 'task',
    type: ItemType.task,
    title: 'Tugas big data',
    dueAt: DateTime(2026, 12, 5, 22),
    createdAt: now,
    updatedAt: now,
  );
  final first = WorkSession(
    id: 'first',
    startAt: DateTime(2026, 12, 2, 14),
    endAt: DateTime(2026, 12, 2, 16),
  );
  late AppDatabase db;
  late ProviderContainer scope;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    scope = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      scope.dispose();
      await db.close();
    });
  });

  test('sessions persist, support edits/completion/removal, and reject stale writes', () async {
    final repo = scope.read(itemRepositoryProvider);
    await repo.save(task);
    final action = scope.read(workSessionActionsProvider);
    final planned = await action.save(task, first);
    final loaded = (await repo.getById(task.id))!;
    expect(loaded.sessions, [first]);
    expect(loaded.dueAt, task.dueAt);
    await expectLater(
      action.save(task, first.copyWith(done: true)),
      throwsStateError,
    );
    expect((await repo.getById(task.id))!.sessions, [first]);
    final finished = await action.save(loaded, first.copyWith(done: true));
    expect(finished.done, isFalse);
    final current = (await repo.getById(task.id))!;
    await action.remove(current, first.id);
    expect((await repo.getById(task.id))!.sessions, isEmpty);
    expect((await repo.getById(task.id))!.dueAt, planned.dueAt);
  });

  test(
    'busy and late warnings do not write; explicit confirmation permits both',
    () async {
      final repo = scope.read(itemRepositoryProvider);
      await repo.save(task);
      await repo.save(
        task.copyWith(
          id: 'meeting',
          type: ItemType.event,
          startAt: first.startAt,
          endAt: first.endAt,
          dueAt: null,
        ),
      );
      final action = scope.read(workSessionActionsProvider);
      await expectLater(
        action.save(task, first),
        throwsA(
          isA<WorkSessionWarning>().having((w) => w.conflict, 'conflict', true),
        ),
      );
      expect((await repo.getById(task.id))!.sessions, isEmpty);
      final late = WorkSession(
        id: 'late',
        startAt: DateTime(2026, 12, 5, 23),
        endAt: DateTime(2026, 12, 6, 1),
      );
      await expectLater(
        action.save(task, late),
        throwsA(
          isA<WorkSessionWarning>().having(
            (w) => w.afterDeadline,
            'afterDeadline',
            true,
          ),
        ),
      );
      expect((await repo.getById(task.id))!.sessions, isEmpty);
      await action.save(task, late, allowWarnings: true);
      expect((await repo.getById(task.id))!.sessions, [late]);
    },
  );

  test(
    'upgrading a v4 database retains the old deadline and work interval',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'sela-work-migration-',
      );
      final file = File('${directory.path}/migration.sqlite');
      final old = AppDatabase(NativeDatabase(file));
      final oldScope = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(old)],
      );
      final legacy = task.copyWith(startAt: first.startAt, endAt: first.endAt);
      await oldScope.read(itemRepositoryProvider).save(legacy);
      await old.customStatement(
        'ALTER TABLE items DROP COLUMN work_sessions_json',
      );
      await old.customStatement('PRAGMA user_version = 4');
      oldScope.dispose();
      await old.close();
      final upgraded = AppDatabase(NativeDatabase(file));
      final upgradedScope = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(upgraded)],
      );
      try {
        final restored = (await upgradedScope
            .read(itemRepositoryProvider)
            .getById(task.id))!;
        expect(restored.dueAt, task.dueAt);
        expect(restored.sessions.single.startAt, first.startAt);
        expect(restored.sessions.single.endAt, first.endAt);
        expect(upgraded.schemaVersion, 5);
      } finally {
        upgradedScope.dispose();
        await upgraded.close();
        await directory.delete(recursive: true);
      }
    },
  );
}
