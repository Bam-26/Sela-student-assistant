@Tags(['db'])
library;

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
import 'package:sela/domain/entities/expense.dart';
import 'package:sela/domain/entities/item.dart';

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

  runRepositoryContract(
    () async => driftRepoSet(AppDatabase(NativeDatabase.memory())),
  );

  test('v1 → v3: wishes, other rows and old expenses stay right', () async {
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

  test('schema version is 3 and every table exists', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, 3);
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
