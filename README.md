# Sela

**A friendly personal assistant for university students.** One input box, one "Today" timeline.
You type like you'd text a friend ("kelas pengganti SWE403 besok jam 2 di A3-204", "kopi 8.5",
"submit FYP report Friday") and Sela files it as a task, event, note, someday idea, class change
or expense. Your class timetable understands cancelled, moved and replacement classes, a
hand-built calendar shows your weeks, and Sela points out the free gaps you can actually use.

Local-first, free, no account. English + Bahasa Indonesia.

> *Sela* comes from the Indonesian *sela waktu*, a gap in time. Finding those gaps is what the
> assistant does.

<!-- Screenshots: see docs/screenshots/README.md for how to capture them. -->
| Today | Calendar (week) | Calendar (month) | Money |
|---|---|---|---|
| ![Today](docs/screenshots/today.png) | ![Week](docs/screenshots/calendar-week.png) | ![Month](docs/screenshots/calendar-month.png) | ![Money](docs/screenshots/money.png) |

## Features

- **Today**: greeting from Sela, academic week ("Week 6 · Mon"), and a timeline of classes,
  events, scheduled tasks and **free slots** ("Free 13:00–15:00 · 2h"), with a now-line. Below it
  are "Due soon" chips and the unscheduled tasks for today. Swipe a task to finish it;
  long-press to move it to tomorrow or Someday.
- **Smart input**: an offline parser for EN / ID / MS (relative days, `jam 2`, `2pm`, `10-12`,
  rooms like `A3-204`, `15rb` / `RM15`, durations). It always shows an editable preview card
  before saving. When it is unsure, Gemini can help (optional).
- **Replacement-aware timetable**: weekly sessions by academic week, with break weeks. Cancel,
  move or change the room of one occurrence, or add a replacement class. The original stays
  visible, struck through.
- **XMUM timetable import** from the portal's HTML export. The parser handles rowspans.
- **Custom calendar**: a week grid with overlap packing and a month grid with dots, deadline
  markers, a busy-ness heat tint and academic week numbers. No calendar package is used.
- **Sela suggests**: it fills free slots with the most urgent task that fits, while respecting
  **My Rules**. My Rules is a markdown note that Sela reads, for example "writing needs 2 hours"
  or "no study suggestions after 22:00".
- **Briefings and reminders**: a morning briefing, a "tomorrow" summary in the evening, class
  reminders (which follow moves and cancellations) and task reminders. All are local
  notifications.
- **Close the day**: an evening checklist to tick tasks off, move the unfinished ones to
  tomorrow and log any last spending.
- **Money (light)**: today / week / month totals, this month's spending by category as
  hand-painted bars, and a list grouped by day (swipe to delete, tap to edit).
- **Someday** ideas, **Notes** (markdown, search, `#tags`), and a **Settings** screen that covers
  everything, including JSON backup export/import and reset.

## Architecture

Feature-first clean architecture. The domain layer is pure Dart: no Flutter, no plugins.

```mermaid
flowchart TB
  subgraph presentation["Presentation (Flutter)"]
    screens["Screens & widgets<br/>Today · Calendar · Money · Settings …"]
    providers["Riverpod providers<br/>(no codegen)"]
    router["go_router<br/>StatefulShellRoute"]
  end
  subgraph domain["Domain (pure Dart)"]
    entities["Entities<br/>Item · Course · ClassException · Expense …"]
    engines["Engines<br/>recurrence · timeline · free slots<br/>suggestions · rules · briefings · money"]
    parsing["Local parser<br/>EN / ID / MS"]
    importer["XMUM HTML importer"]
    ports["Repository & service interfaces"]
  end
  subgraph data["Data"]
    drift["Drift (SQLite)<br/>repositories"]
    services["Services<br/>Gemini (Firebase AI Logic) · local notifications<br/>file picker · share · JSON backup"]
  end
  screens --> providers
  providers --> engines
  providers --> parsing
  providers --> ports
  engines --> entities
  drift -. implements .-> ports
  services -. implements .-> ports
```

```
lib/
  core/       theme tokens, l10n (EN/ID), router, clock, shared widgets, formatting
  domain/     entities, engines, parsing, importers, repository + service interfaces
  data/       Drift database, repositories, platform services
  features/   today · calendar · input · suggestions · rules · briefing · money · …
```

More detail is in [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md). The behaviour spec is in
[`docs/SPEC.md`](docs/SPEC.md) and the visual identity in [`docs/DESIGN.md`](docs/DESIGN.md).

## How it was built: incremental process

Sela was built in **increments**. Each one ends with a runnable app, `flutter analyze` clean,
all tests green, a build log in [`docs/build-log/`](docs/build-log) and a commit. Decisions are
appended to [`docs/DECISIONS.md`](docs/DECISIONS.md) so later increments follow them.

| # | Increment | One line |
|---|---|---|
| 00 | Foundation | Theme tokens, bundled font, EN/ID localization, the code-drawn mascot, a 5-tab shell |
| 01 | Data | Domain entities, a Drift database, repository interfaces with in-memory fakes, JSON backup |
| 02 | Engines | Academic weeks, replacement-aware recurrence, timeline, free slots, busy-ness |
| 03 | Timetable | The rowspan-aware XMUM importer, onboarding, course/session editors, occurrence actions |
| 04 | Today | Today timeline, add/edit sheet, swipe/long-press actions, Someday, Notes |
| 05 | Calendar | A custom week grid (overlap packing) and month grid (heat tint, week numbers), Day page |
| 06 | Smart input | Offline EN/ID/MS parser, preview card, Gemini fallback via Firebase AI Logic |
| 07 | Suggestions & rules | The My Rules extractor and a suggestion engine that moves tasks into free slots |
| 08 | Reminders & briefings | Briefing composer, 7-day notification planner, Close the day |
| 09 | Money & polish | Money tab, complete Settings (backup/reset/about), loading/error states, text scale 1.3, this README |
| 10 | Stabilize | Review pass, an end-to-end journey test, coverage top-ups, Android icons and label |

## Key engineering decisions

- **Local-first.** All data lives in SQLite (Drift) on the device. There is no login and no
  analytics. Repositories sit behind interfaces, so every widget test runs on in-memory fakes,
  and a JSON backup can be exported and imported.
- **Hybrid parser + Gemini fallback.** A deterministic pure-Dart parser handles the common cases
  offline and gives a confidence score. Gemini (structured JSON output) is asked only when
  confidence < 0.6 and the user has enabled AI. Any AI error or timeout keeps the local
  result. Nothing is saved until the user confirms the preview.
- **Replacement-aware recurrence.** A class is a weekly session plus per-occurrence exceptions:
  cancelled, rescheduled, venue changed, or extra. The engine resolves these per date with a
  clear priority, keeps the original visible as "moved", and applies the same rules everywhere:
  Today, Calendar, briefings and reminders.
- **Rowspan-aware importer.** In the XMUM HTML, multi-hour classes use `rowspan`, which shifts
  later cells to the right. The parser tracks an occupancy grid so a Saturday class doesn't
  land on Thursday. It returns warnings instead of throwing.
- **Custom calendar.** The week and month views are built from plain widgets and pure layout
  helpers (`packColumns`, `monthGrid`), with no calendar package. They follow the design
  language: course tints, a 4 px color bar, a heat tint and a today ring.
- **Testable time.** A `Clock` is injected everywhere "now" matters, so engines and widget
  tests run at fixed dates.

## Run it

Requirements: Flutter 3.47+ (Dart 3.13+), Android SDK for device builds.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # Drift code (already committed)
flutter run                                                # Android device or emulator
```

The app works fully without Firebase. AI just shows as "not configured".

## Configure AI (Firebase AI Logic, optional)

Sela's smart input asks Gemini only for sentences the local parser is unsure about. To turn it
on (the free Spark plan is enough):

1. Create a Firebase project at <https://console.firebase.google.com> on the **Spark** plan.
2. In the console, open **AI Logic**, click *Get started* and choose the **Gemini Developer API**.
3. Install the FlutterFire CLI: `dart pub global activate flutterfire_cli`
   (and the Firebase CLI, `npm i -g firebase-tools`, then `firebase login`).
4. In this folder run `flutterfire configure`, pick your project and the Android (and iOS)
   apps. It replaces the placeholder `lib/firebase_options.dart` and adds
   `android/app/google-services.json`.
5. If `flutterfire configure` did not add it, add the Google Services Gradle plugin:
   `id("com.google.gms.google-services") version "4.4.4" apply false` in
   `android/settings.gradle.kts` and `id("com.google.gms.google-services")` in
   `android/app/build.gradle.kts`.
6. Optionally update the model id in [`lib/core/ai_config.dart`](lib/core/ai_config.dart)
   (default `gemini-2.5-flash`).
7. Rebuild. **Settings → AI** should say "Ready". You can switch AI off there at any time.

There is a step-by-step guide in Indonesian, with troubleshooting, in
[`docs/FIREBASE_SETUP.md`](docs/FIREBASE_SETUP.md). Only the typed sentence and minimal
context (current date and time, currency, your course codes and titles, and any My Rules lines
Sela couldn't turn into rules) are sent, never the database.

## Tests

```bash
flutter analyze
flutter test                 # unit + widget tests, no network
flutter test test/domain     # just the pure-Dart engines and parser
```

- **Domain**: academic weeks, recurrence with every exception kind, free slots, timeline,
  suggestion scoring, rule extraction, briefing texts, notification planning, money totals, and
  the local parser (about 85 table-driven sentences).
- **Importer**: compared field by field with the real XMUM fixture in `test/fixtures/`.
- **Data**: a repository contract suite runs against both the in-memory fakes and Drift
  (in-memory SQLite, tag `db`), plus backup round-trips.
- **Widgets**: every screen, run against fake repositories, a fake clock, and fake AI,
  notification and file services. There are also overflow checks on a 360 dp phone at text
  scale 1.3 in both languages.
- **Journey** (`test/features/journey_test.dart`): fresh install → onboarding with the XMUM
  fixture → Today on a Saturday shows SWE407 → "besok jam 2 rapat di A3-204" is saved and shows
  on tomorrow's Day page → a task due tomorrow is suggested and "Put it here" moves it.
- Domain line coverage is about 95% (`flutter test --coverage`).

## Known limitations

- **Not yet run on a real device.** The overnight build machine had no Android SDK, so
  `flutter build apk` was never run. The Gradle setup (core library desugaring, notification
  receivers, adaptive icon) follows the plugin docs but is unverified, as are the system share
  sheet, the file picker and real notification delivery. Tests use fakes for all of them.
- **Notifications are inexact** (no exact-alarm permission), so a reminder can arrive a few
  minutes late. Their text is fixed when scheduled; Sela re-plans on every change and on resume.
  There are no per-type switches beyond "class reminders off". Android settings can mute a
  channel.
- **AI is off until you configure Firebase** (see above). The Gemini service is not covered by
  automated tests (no network in tests); only the pipeline around it is.
- **The rule extractor is heuristic.** Unusual phrasings in My Rules are shown as "not
  understood" and only reach the AI (when enabled) as free-text context.
- **One active semester.** You can't switch between or keep several semesters. Re-importing a
  timetable replaces the imported courses' weekly classes and drops their one-off changes.
- **Money is single-currency.** Totals only count expenses in your main currency, with no
  conversion. There are no budgets (by design).
- **Calendar**: no drag-to-reschedule, no all-day or multi-day banner row, and the week grid
  doesn't auto-scroll to the current time. The Today timeline is list-style, not proportional
  to duration.
- **Backup import/reset** are validated first, but they are not one database transaction across
  all tables. The "Replace all data?" confirmation comes before the file is validated. An
  invalid file is rejected with your data untouched.
- **iOS** builds are untested (Android is the primary target). Pre-Android 8 launchers use a
  generated PNG icon; Android 8+ uses the vector adaptive icon.
- **No screenshots yet.** Capture them with the guide in `docs/screenshots/README.md`.

## License & credits

The font is Plus Jakarta Sans (SIL Open Font License, by Tokotype, an Indonesian type foundry).
The mascot is drawn in code. Third-party licenses are in Settings → About.
