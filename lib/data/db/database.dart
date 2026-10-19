import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'database.g.dart';

/// Sela's local SQLite database.
@DriftDatabase(
  tables: [
    Items,
    Expenses,
    Semesters,
    Courses,
    ClassSessions,
    ClassExceptions,
    RulesDocTable,
    SettingsTable,
    SuggestionFeedbackTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Pass `NativeDatabase.memory()` in tests.
  AppDatabase(super.executor);

  /// The on-device database file (`sela.sqlite`), opened lazily.
  factory AppDatabase.onDevice() => AppDatabase(driftDatabase(name: 'sela'));

  @override
  int get schemaVersion => 1;
}
