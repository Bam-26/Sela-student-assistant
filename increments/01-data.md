# Increment 01 — Domain entities & data layer

## Do
1. Domain entities in `lib/domain/entities/` (immutable, `copyWith`, `==`/`hashCode`, `toJson`/`fromJson`
   for backup): Item (+ ItemType), Expense, Semester, Course, ClassSession, ClassException (+ kind enum),
   RulesDoc, AppSettings (name, locale, studyDays set<int>, activeStart/End minutes, morningBriefing,
   tomorrowSummary times, classReminderMinutes, currency, aiEnabled, themeMode, onboardingDone).
   Use `LocalDate` / minutes-of-day value types where it makes code clearer (create `domain/entities/time_types.dart`).
2. Repository interfaces in `lib/domain/repositories/`: ItemRepository, ExpenseRepository,
   ScheduleRepository (semesters, courses, sessions, exceptions), RulesRepository, SettingsRepository,
   SuggestionFeedbackRepository. Expose `watch…` streams for lists the UI shows and plain async CRUD.
3. Drift DB in `lib/data/db/`: tables per ARCHITECTURE.md, schemaVersion 1, mappers entity⇄row,
   DAOs as needed. Database opened via drift_flutter (or NativeDatabase + path_provider) in a provider.
4. Drift implementations in `lib/data/repositories/`.
5. In-memory fake implementations in `test/helpers/` (also usable by widget tests): same interfaces.
6. Riverpod providers wiring (`lib/core/providers.dart` or per feature): `databaseProvider`,
   repositories, `settingsProvider` (AsyncNotifier), `clockProvider`.
7. `main.dart`: open DB before runApp (or lazily via provider) — app still boots to the shell.
8. Backup service (domain interface + data impl): export all data to a JSON string, import (replace).
   No UI yet.

## Tests
- Entities: JSON round-trip for every entity; copyWith.
- Repository contract tests written ONCE against the interface and run against the fake;
  also run against Drift `NativeDatabase.memory()` under tag `db` (skip/exclude per DECISIONS if
  native sqlite is unavailable — try first!).
- Backup: export → import into empty store → identical data.
- Settings defaults (study days Mon–Fri, 07:00–23:00, MYR, briefing 07:00/22:00, reminder 15).

## Out of scope
UI screens beyond what's needed to keep the app booting.
