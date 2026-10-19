STATUS: DONE

## What was built
- **Domain entities** (`lib/domain/entities/`, pure Dart, Equatable, `copyWith` with clearable nullables, `toJson`/`fromJson`):
  `Item` (+ `ItemType`, `ItemSource`), `Expense` (+ `ExpenseCategory`, integer minor units), `Semester`, `Course`,
  `ClassSession`, `ClassException` (+ `ClassExceptionKind`), `RulesDoc`, `AppSettings` (+ `AppThemeMode`),
  `SuggestionFeedback` (+ `SuggestionAction`). Value types in `time_types.dart`: `LocalDate`
  (ISO parse/format, weekday, addDays, differenceInDays, mondayOfWeek) and `MinutesOfDay` helpers.
- **Repository interfaces** (`lib/domain/repositories/`): Item, Expense, Schedule (semesters/courses/sessions/exceptions,
  one active semester, cascading deletes, snapshot/replaceAll), Rules, Settings, SuggestionFeedback. `watch…` streams + async CRUD.
- **Drift DB** (`lib/data/db/`): 9 tables per ARCHITECTURE (`items`, `expenses`, `semesters`, `courses`, `class_sessions`,
  `class_exceptions`, `rules_doc`, `settings`, `suggestion_feedback`), schemaVersion 1, entity⇄row mappers.
- **Drift repositories** (`lib/data/repositories/drift_*.dart`).
- **Backup**: `BackupService` interface (`domain/services`) + `JsonBackupService` (`data/services`): export all data to a
  versioned JSON string; import = validate fully, then replace everything.
- **Providers** (`lib/core/providers.dart`): `clockProvider`, `databaseProvider` (lazy, closed on dispose), one provider per
  repository, `backupServiceProvider`, `settingsProvider` (AsyncNotifier with `save`/`edit`).
- **App wiring**: `SelaApp` applies saved theme mode and locale; Today greets by saved name; `main.dart` boots as before
  (DB opens lazily).
- **Test helpers**: in-memory fakes for every repository (`test/helpers/fake_repositories.dart`), `FakeData` bundle with
  provider overrides, `Sample` entities; `pumpSelaApp` now injects fakes and forbids the real DB.

## Files/areas touched
pubspec.yaml/lock (equatable, collection), lib/domain/{entities,repositories,services}/*, lib/data/{db,repositories,services}/*,
lib/core/providers.dart, lib/app.dart, lib/main.dart, lib/features/today/screens/today_screen.dart,
test/helpers/{fake_repositories,fake_data,sample_data,pump_app}.dart, test/domain/entities/*, test/data/*,
test/core/settings_provider_test.dart, docs/DECISIONS.md.

## Tests added
- Entities: JSON round-trip (through a real JSON string) for every entity incl. minimal/null variants and every exception kind;
  unknown enum fallback; copyWith (change, keep, clear-to-null) for all entities; deep equality for lists/sets.
- `LocalDate` / `MinutesOfDay` behaviour.
- Settings defaults (Mon–Fri, 07:00–23:00, MYR, 07:00/22:00, reminder 15) at entity and repository level.
- Repository contract (`test/data/repository_contract.dart`, 15 cases) run against the fakes and against Drift
  `NativeDatabase.memory()` (tag `db`, runs on this machine) + schema/table check.
- Backup: export → import into empty store → identical data (and identical re-export); import replaces instead of merging;
  format/version tags; invalid inputs throw `BackupFormatException` and leave data untouched.
- settingsProvider load/edit persists; widget test: Today greets with the saved name.
Total suite: 93 tests passing; analyze: no issues.

## Decisions made
See docs/DECISIONS.md entries tagged [01-data] (equatable, copyWith sentinel, time representation, enum storage, row
naming/cascades, SuggestionFeedback entity, tags storage, settings defaults incl. aiEnabled=true, backup design,
lazy DB + test overrides, db tests not excluded).

## Known gaps / TODO for later increments
- No UI for backup export/import yet (increment 09; share_plus / file_picker).
- Backup import is not a single DB transaction across repositories (each repository's replaceAll is atomic; input is validated first).
- No migrations beyond schemaVersion 1 yet; add `MigrationStrategy` when the schema changes.
- `onboardingDone` exists but does not gate the router yet (increment 03).
