@Tags(['db'])
library;

import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/db/database.dart';
import 'package:sela/data/repositories/drift_expense_repository.dart';
import 'package:sela/data/repositories/drift_item_repository.dart';
import 'package:sela/data/repositories/drift_rules_repository.dart';
import 'package:sela/data/repositories/drift_schedule_repository.dart';
import 'package:sela/data/repositories/drift_settings_repository.dart';
import 'package:sela/data/repositories/drift_suggestion_feedback_repository.dart';
import 'package:sela/data/services/json_backup_service.dart';
import 'package:sela/domain/entities/app_settings.dart';
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';
import 'package:sela/domain/entities/task_repeat.dart';
import 'package:sela/domain/entities/time_types.dart';

import '../helpers/fake_clock.dart';
import '../helpers/sample_data.dart';
import 'repository_contract.dart';

/// Runs the repository contract against Drift on in-memory native sqlite.
RepoSet driftRepoSet(AppDatabase db) => RepoSet(
  items: DriftItemRepository(db),
  expenses: DriftExpenseRepository(db),
  schedule: DriftScheduleRepository(db),
  rules: DriftRulesRepository(db),
  settings: DriftSettingsRepository(db),
  feedback: DriftSuggestionFeedbackRepository(db),
  dispose: db.close,
);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test(
    'v3 → v4 adds nullable recurrence columns without losing an existing task',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute('''CREATE TABLE items (
        id TEXT NOT NULL PRIMARY KEY, type TEXT NOT NULL, title TEXT NOT NULL,
        body TEXT NOT NULL DEFAULT '', start_at INTEGER, end_at INTEGER, due_at INTEGER,
        estimate_minutes INTEGER, done INTEGER NOT NULL DEFAULT 0, done_at INTEGER,
        tags TEXT NOT NULL DEFAULT '', course_id TEXT, location TEXT,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, source TEXT NOT NULL,
        wish_kind TEXT, price_minor INTEGER, price_currency TEXT, link TEXT,
        starred INTEGER NOT NULL DEFAULT 0, bought_at INTEGER
      )''');
            raw.execute(
              "INSERT INTO items (id,type,title,created_at,updated_at,source) VALUES ('old','task','Existing',1,1,'manual')",
            );
            raw.execute('PRAGMA user_version = 3');
          },
        ),
      );
      addTearDown(db.close);
      final repo = DriftItemRepository(db);
      final old = (await repo.getById('old'))!;
      expect(old.title, 'Existing');
      expect(old.repeat, isNull);
      expect(old.seriesId, isNull);
      final updated = old.copyWith(
        dueAt: DateTime(2026, 11, 17),
        repeat: const TaskRepeat(
          kind: RepeatKind.daily,
          anchor: LocalDate(2026, 11, 17),
        ),
      );
      await repo.save(updated);
      expect(await repo.getById('old'), updated);
    },
  );

  test(
    'a failure after backup writes rolls back items and settings together',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repos = driftRepoSet(db);
      final original = Sample.task();
      await repos.items.save(original);
      const settings = AppSettings(name: 'Original', aiEnabled: false);
      await repos.settings.save(settings);
      final service = JsonBackupService(
        items: repos.items,
        expenses: repos.expenses,
        schedule: repos.schedule,
        rules: repos.rules,
        settings: repos.settings,
        feedback: repos.feedback,
        clock: FakeClock(DateTime(2026, 11, 17)),
        transaction: (action) => db.transaction(() async {
          await action();
          throw StateError('Injected transaction failure');
        }),
      );
      final json =
          jsonDecode(await service.exportJson()) as Map<String, dynamic>;
      json['settings'] = {...settings.toJson(), 'name': 'Replacement'};
      json['items'] = [original.copyWith(title: 'Replacement').toJson()];
      await expectLater(service.importJson(jsonEncode(json)), throwsStateError);
      expect(await repos.items.getAll(), [original]);
      expect(await repos.settings.load(), settings);
    },
  );

  runRepositoryContract(
    () async => driftRepoSet(AppDatabase(NativeDatabase.memory())),
  );

  test('v1 → v4: wishes, other rows and old expenses stay right', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE items (
              id TEXT NOT NULL PRIMARY KEY,
              type TEXT NOT NULL,
              title TEXT NOT NULL,
              body TEXT NOT NULL DEFAULT '',
              start_at INTEGER,
              end_at INTEGER,
              due_at INTEGER,
              estimate_minutes INTEGER,
              done INTEGER NOT NULL DEFAULT 0 CHECK (done IN (0, 1)),
              done_at INTEGER,
              tags TEXT NOT NULL DEFAULT '',
              course_id TEXT,
              location TEXT,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              source TEXT NOT NULL
            );
          ''');
          raw.execute('''
            CREATE TABLE expenses (
              id TEXT NOT NULL PRIMARY KEY,
              amount_minor INTEGER NOT NULL,
              currency TEXT NOT NULL,
              category TEXT NOT NULL,
              note TEXT,
              spent_at INTEGER NOT NULL,
              created_at INTEGER NOT NULL
            );
          ''');
          raw.execute(
            'INSERT INTO expenses (id, amount_minor, currency, category, '
            "spent_at, created_at) VALUES ('e', 100, 'MYR', 'food', 1, 1)",
          );
          for (final (id, type) in [('i', 'someday'), ('t', 'task')]) {
            raw.execute(
              'INSERT INTO items (id, type, title, created_at, updated_at, '
              "source) VALUES ('$id', '$type', 'x', 1, 1, 'manual')",
            );
          }
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(db.close);
    final repo = DriftItemRepository(db);
    final idea = (await repo.getById('i'))!;
    expect(idea.wishKind, WishKind.activity);
    expect(idea.starred, isFalse);
    expect(idea.priceMinor, isNull);
    expect((await repo.getById('t'))!.wishKind, isNull);
    expect((await repo.getById('t'))!.repeat, isNull);
    expect((await repo.getById('t'))!.seriesId, isNull);
    final spent = (await DriftExpenseRepository(db).getById('e'))!;
    expect(spent.kind, MoneyKind.expense);
    expect(spent.amountMinor, 100);
  });

  test('a backup from before the wishlist reads as activities', () {
    Map<String, Object?> json(String type) => {
      'id': 'x',
      'type': type,
      'title': 'x',
      'createdAt': 1,
      'updatedAt': 1,
    };
    final idea = Item.fromJson(json('someday'));
    expect(idea.wishKind, WishKind.activity);
    expect(idea.starred, isFalse);
    expect(Item.fromJson(json('task')).wishKind, isNull);
  });

  test('schema version is 5 and every table exists', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, 5);
    final rows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
        .get();
    final names = rows.map((r) => r.read<String>('name')).toSet();
    expect(
      names,
      containsAll(<String>[
        'items',
        'expenses',
        'semesters',
        'courses',
        'class_sessions',
        'class_exceptions',
        'rules_doc',
        'settings',
        'suggestion_feedback',
      ]),
    );
  });
}
