# Decisions log

Format: `- [date] [increment] Decision — reason`. Append new ones at the bottom. Follow all of these.

## Made before the build (with the user)
- [2026-10-19] [plan] Process model: Incremental, 11 increments, each ends green + committed — safe unattended build, demonstrable for portfolio.
- [2026-10-19] [plan] Platform: Flutter, Android primary (android + ios folders only).
- [2026-10-19] [plan] Local-first, no login, no sync in v1 (Supabase sync is a later version).
- [2026-10-19] [plan] Calendar is fully custom-built; no Google Calendar integration, no third-party calendar widget — user dislikes Google Calendar's design.
- [2026-10-19] [plan] AI: Gemini via Firebase AI Logic (Gemini Developer API, free tier). Firebase is set up by the user AFTER the overnight build: ship a placeholder `firebase_options.dart`, try/catch init, fall back to DisabledAiService. Local parser always runs first.
- [2026-10-19] [plan] Assistant name: Sela (from "sela waktu" = gap in time).
- [2026-10-19] [plan] Suggestions MOVE a task into a slot (set scheduled time), never copy.
- [2026-10-19] [plan] Study days are user-configurable incl. Saturday (the first user has a Saturday class: SWE407 Sat 09:00–15:00).
- [2026-10-19] [plan] Languages: English + Bahasa Indonesia UI (gen-l10n); parser understands EN/ID/MS.
- [2026-10-19] [plan] State: Riverpod without codegen. DB: Drift. Routing: go_router.
- [2026-10-19] [plan] Notifications: local only, inexact scheduling (no SCHEDULE_EXACT_ALARM).
- [2026-10-19] [plan] If Drift tests cannot load native sqlite on the Windows dev machine, tag them `db`, exclude via `dart_test.yaml`, and test repository logic through in-memory fakes implementing the same interface.
- [2026-10-19] [plan] Bare hour 1–7 without am/pm in input = afternoon (13:00–19:00).
- [2026-10-19] [plan] Money stored as integer minor units; default currency MYR.

## Made during the build
- [2026-10-20] [00-fondasi] Bottom-nav shell uses go_router `StatefulShellRoute.indexedStack` (a ShellRoute variant) — each tab keeps its own stack/scroll state. More's sub-pages (notes, rules, timetable, settings) are nested routes under `/more/...` inside the More branch; route paths live in `AppRoutes`.
- [2026-10-20] [00-fondasi] Plus Jakarta Sans bundled as the single variable TTF (`assets/fonts/PlusJakartaSans.ttf`, wght 200–800) + OFL.txt; family name `PlusJakartaSans` (`selaFontFamily`).
- [2026-10-20] [00-fondasi] gen-l10n outputs to `lib/core/l10n/` (no synthetic package; `nullable-getter: false`) and the generated `app_localizations*.dart` files are committed so analyze works before generation. Import `core/l10n/app_localizations.dart`.
- [2026-10-20] [00-fondasi] Riverpod 3.x (flutter_riverpod ^3.4), go_router ^18, drift ^2.35 + drift_flutter ^0.3 — latest compatible with Flutter 3.47 / Dart 3.13.
- [2026-10-20] [00-fondasi] `clockProvider` lives in `lib/core/providers.dart`; tests override it with `FakeClock`. `routerProvider` builds the GoRouter; tests override it with a fresh `createRouter()`.
- [2026-10-20] [00-fondasi] Greeting periods (`DayPeriod`): morning 05–11, afternoon 11–15, evening 15–19, night 19–05; distinct from mascot moods (`SelaMood.forTime`: morning 05–11, day 11–17, night 17–05, per DESIGN.md).
- [2026-10-20] [00-fondasi] Dark-mode `brandSoft` (not in DESIGN.md) = `#2E2D52`.
- [2026-10-20] [00-fondasi] Course block tint = full color at 14% alpha blended over the surface (`CoursePalette.tint`); text color chosen by WCAG contrast between dark ink and white (`CoursePalette.onColor`).
- [2026-10-20] [00-fondasi] Added `lib/features/more/` for the More tab hub (not in ARCHITECTURE's feature list).
- [2026-10-20] [01-data] Added `equatable` (value equality incl. deep list/set props) and `collection` as direct deps; domain entities extend `Equatable`.
- [2026-10-20] [01-data] `copyWith` on entities uses an `unset` sentinel (`domain/entities/json_helpers.dart`) for nullable fields, so `copyWith(startAt: null)` clears a value and omitting it keeps it.
- [2026-10-20] [01-data] Time types: `LocalDate` (calendar date, ISO `YYYY-MM-DD`) for dates; times of day stay plain `int` minutes since midnight (`startMinutes`, `activeStartMinutes`, …) with helpers in `MinutesOfDay`. Instants are local `DateTime`s, stored as epoch ms (INTEGER columns, not Drift's DateTimeColumn which is second precision); JSON uses epoch ms too.
- [2026-10-20] [01-data] Enum values are stored by `name` (DB and JSON); unknown names fall back to a default (task/manual/other/cancelled/dismissed/system) instead of throwing.
- [2026-10-20] [01-data] Drift row classes are named `*Row` (`ItemRow`, …) to avoid clashing with domain entities. Single-row/odd tables: `rules_doc` (id = 1), `settings` (key/value, value = JSON-encoded field of `AppSettings.toJson`), `suggestion_feedback`. No SQL foreign keys; cascades (course → sessions + exceptions, session → exceptions, semester → its sessions + their exceptions) are done in the repositories.
- [2026-10-20] [01-data] Added a `SuggestionFeedback` entity (id, date, slotStartMinutes, itemId?, action) for the `suggestion_feedback` table.
- [2026-10-20] [01-data] Item tags are stored comma-separated in the DB (per ARCHITECTURE), so commas inside a tag become spaces.
- [2026-10-20] [01-data] AppSettings defaults: name '', locale null (= device), Mon–Fri, 07:00–23:00, briefing 07:00 / summary 22:00, reminder 15 min, MYR, `aiEnabled: true` (harmless until Firebase is configured; the AI status shows "not configured"), theme system, onboardingDone false. `AppThemeMode` is a domain enum mapped to Flutter's ThemeMode in `app.dart`; the app already applies the saved theme mode and locale.
- [2026-10-20] [01-data] Repositories expose `replaceAll` (and `ScheduleRepository.snapshot`) for backup. `JsonBackupService` (data/services) works on the repository interfaces (fakes or Drift); it fully parses and validates the JSON (`format: sela-backup`, `version: 1`) before deleting anything and throws `BackupFormatException` on bad input. Each Drift `replaceAll` is a transaction; the whole import is not one transaction (optional `transaction` runner param exists if needed later).
- [2026-10-20] [01-data] Database opens lazily via `databaseProvider` (`AppDatabase.onDevice()` → drift_flutter `driftDatabase(name: 'sela')`); `main.dart` just runs the app. Widget tests use `FakeData` (`test/helpers/fake_data.dart`) overrides; `pumpSelaApp` overrides `databaseProvider` to throw so tests can never touch a real DB.
- [2026-10-20] [01-data] Native sqlite works in `flutter test` on the Windows dev machine (sqlite3 3.x bundles it via build hooks), so `db`-tagged Drift tests are NOT excluded. The generated `database.g.dart` is committed.
- [2026-10-20] [02-engines] Engines are top-level pure functions (plus a `RecurrenceEngine` class that indexes courses/sessions once); `ClassOccurrence` lives in `engines/class_occurrence.dart` and is re-exported by `recurrence_engine.dart`. Occurrence times are minutes of day (`startMinutes`/`endMinutes`) with `start`/`end` DateTime getters; it keeps the whole `ClassException` (`exception`, `exceptionId` getter) so a movedAway class can show its new date/time/venue.
- [2026-10-20] [02-engines] Exception priority for one (session, date): cancelled > rescheduled > venueChanged; a cancellation also suppresses the movedHere copy. Rescheduled/extra classes appear on their target date regardless of break weeks or semester bounds; missing new times fall back to the session's (keeping its duration); an extra with no times and no session is skipped; unknown courses are skipped. A same-day reschedule shows movedAway + movedHere on the same date.
- [2026-10-20] [02-engines] `dateOf(week, weekday, s)` throws `RangeError` outside 1..weekCount / 1..7. Break weeks extend the semester's calendar end (14 teaching weeks + breaks).
- [2026-10-20] [02-engines] Timeline: events without `endAt` last 60 min; scheduled tasks without `endAt` use `estimateMinutes` or 30 min; multi-day items are clipped to the day. Done tasks stay on the timeline but are NOT busy. Same-start tie-break order: class, event, task, free slot. Free slots use minutes of day (`MinuteRange`, half-open); `now` on the date trims the past, `now` on a later date → no slots.
- [2026-10-20] [02-engines] `dueSoon(items, now)` = unfinished tasks with `dueAt` before 00:00 of today+4 days (i.e. through the end of today+3), overdue included, soonest first. `unscheduledToday` = unfinished tasks due on that date with no `startAt`. Busy-ness = merged busy minutes inside the active window / window minutes (0..1), in `engines/busyness.dart`.
