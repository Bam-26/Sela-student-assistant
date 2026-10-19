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

  test('schema version is 1 and every table exists', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, 1);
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
