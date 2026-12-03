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
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(items, items.wishKind);
        await m.addColumn(items, items.priceMinor);
        await m.addColumn(items, items.priceCurrency);
        await m.addColumn(items, items.link);
        await m.addColumn(items, items.starred);
        await m.addColumn(items, items.boughtAt);
        // Existing someday ideas were all things to do.
        await customStatement(
          "UPDATE items SET wish_kind = 'activity' WHERE type = 'someday'",
        );
      }
      if (from < 3) {
        await m.addColumn(expenses, expenses.kind);
      }
      if (from < 5) {
        await m.addColumn(items, items.workSessionsJson);
      }
      if (from < 4) {
        await m.addColumn(items, items.repeatJson);
        await m.addColumn(items, items.seriesId);
      }
    },
  );
}
