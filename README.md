# Sela

**A friendly personal assistant for university students.** One input box, one "Today" timeline.
You type like you'd text a friend ("kelas pengganti SWE403 besok jam 2 di A3-204", "kopi 8.5",
"submit FYP report Friday") and Sela files it as a task, event, note, someday idea, class change
or expense. Your class timetable understands cancelled, moved and replacement classes, a
hand-built calendar shows your weeks, and Sela points out the free gaps you can actually use.

Local-first, free, no account. English interface with English / Indonesian / Malay text input.

> *Sela* comes from the Indonesian *sela waktu*, a gap in time. Finding those gaps is what the
> assistant does.

<!-- Screenshots: see docs/screenshots/README.md for how to capture them. -->
| Today | Calendar (week) | Calendar (month) | Money |
|---|---|---|---|
| ![Today](docs/screenshots/today.png) | ![Week](docs/screenshots/calendar-week.png) | ![Month](docs/screenshots/calendar-month.png) | ![Money](docs/screenshots/money.png) |

## Portfolio summary

### Sela — Personal Planning Assistant

Sela adalah aplikasi mobile untuk membantu mahasiswa mengelola tugas, catatan,
jadwal kuliah, aktivitas, dan keuangan harian. Pengguna dapat memasukkan rencana
melalui teks atau suara, lalu melihat jadwal dan waktu luang dalam satu timeline.

**Functional requirements**

- Mengelola tugas, deadline, pengulangan, riwayat penyelesaian, dan Undo.
- Menampilkan agenda harian serta kalender mingguan dan bulanan.
- Mengelola jadwal semester, kelas batal, perubahan ruangan, dan kelas pengganti.
- Mengimpor jadwal XMUM dari HTML melalui preview dan penyimpanan transaksional.
- Mengubah input bahasa alami menjadi tugas, event, catatan, wishlist, atau transaksi uang.
- Menyimpan catatan Markdown dan menyediakan pencarian lokal beserta filter.
- Menyarankan aktivitas pada waktu kosong berdasarkan deadline dan aturan pribadi.
- Menyediakan briefing, pengingat lokal, dan evaluasi tugas pada akhir hari.
- Mencatat pemasukan/pengeluaran serta menampilkan ringkasan keuangan.
- Menyediakan preferensi pengguna, backup/restore JSON, serta AI dan voice opsional.

**Kontribusi software engineering**

Perumusan requirement dan kriteria penerimaan, perancangan arsitektur berlapis dan
model data, implementasi parser serta algoritma penjadwalan, pengelolaan transaksi
dan pemulihan kegagalan, pengujian unit/widget/integrasi SQLite, dan perancangan
antarmuka Stempel.

**Tech stack**

Flutter, Dart, Riverpod, go_router, Drift/SQLite, local notifications, secure storage,
speech recognition, dan integrasi API AI opsional.

Acceptance criteria, pending changes, and verification status are maintained in
[the requirements specification](docs/SPEC.md) and [the progress log](docs/PROGRESS.md).

## Features

- **Today and Calendar** — academic weeks, classes, events, tasks, free slots, deadlines,
  a current-time indicator, custom Week / Month views, and a Day detail page.
- **Inbox and repeating tasks** — Open / No date / Upcoming / Overdue / Done filters,
  daily/weekday/weekly/monthly recurrence, completion history, scoped deletion, and Undo.
- **Class timetable** — semester weeks and breaks, course/session editors, cancellations,
  room changes, reschedules, and replacement classes shared across calendar and reminders.
- **XMUM HTML import** — a rowspan-aware parser, preview and warnings, course matching,
  and atomic session replacement with rollback on failure.
- **Smart input** — an offline EN / ID / MS parser for dates, times, money, spoken numbers,
  course names, locations, tags, and item types. Typing shows an editable preview.
  Explicit submit can save a high-confidence result.
- **Natural-language recurrence** — capture tasks/events with tiap/setiap/every, named weekdays,
  daily/weekday/monthly rules, intervals, and end dates. Existing preview/Edit controls retain
  the rule. Recurring events appear in calendar, briefings, and reminders. Event edits apply
  to the stored series; deletion offers This occurrence or This and following with Undo.
- **Optional AI and voice** — bring-your-own-key text providers,
  custom endpoints, engine tests, phone speech, cloud transcription, quota/error status,
  and phone fallback.
- **Suggestions and My Rules** — suggestions fit free slots and personal rules, with
  Put it here / Later / Dismiss. Tasks use a 30-minute block or the longer My Rules minimum.
  Wishlist activities may use their own duration.
- **Briefings and Close the day** — local morning/evening summaries and reminders,
  a task checklist, moving unfinished work, quick spending, and tomorrow's agenda.
- **Money** — expenses and income, spending totals, category summaries, and dated entries
  in the selected main currency.
- **Wishlist and Notes** — things/activities with prices, links and favourites,
  immediate Bought with atomic expense logging and Undo, promotion to plans, Markdown notes,
  tags, and local global search.
- **Daily inspiration** — quotes, NLT verses, mixed/off modes, cached content, and offline fallback.
- **Settings and recovery** — theme, profile, study hours/days, semester and currency,
  AI/voice preferences, Terms, licences, JSON export/import, and database reset.

The main tabs are Today → Tasks → Calendar → Money. Tasks provides the task Inbox filters.
The Today mascot menu opens Notes, Wishlist, Timetable, My Rules, and Settings; Search stays in the toolbar.
Task-estimate controls have been removed. Asking AI status is a future enhancement.
Acceptance criteria are in [SPEC.md](docs/SPEC.md).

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
    services["Services<br/>BYOK AI · voice · local notifications<br/>file picker · share · JSON backup"]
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
| 06 | Smart input | Offline EN/ID/MS parser, preview card, optional provider AI with user-supplied keys |
| 07 | Suggestions & rules | The My Rules extractor and a suggestion engine that moves tasks into free slots |
| 08 | Reminders & briefings | Briefing composer, 7-day notification planner, Close the day |
| 09 | Money & polish | Money tab, complete Settings (backup/reset/about), loading/error states, text scale 1.3, this README |
| 10 | Stabilize | Review pass, an end-to-end journey test, coverage top-ups, Android icons and label |

## Key engineering decisions

- **Local-first.** All data lives in SQLite (Drift) on the device. There is no login and no
  analytics. Repositories sit behind interfaces, so every widget test runs on in-memory fakes,
  and a JSON backup can be exported and imported.
- **Hybrid parser + optional AI.** A deterministic pure-Dart parser handles common cases
  offline and gives a confidence score. The configured text AI is asked when confidence < 0.6
  and AI is enabled. Errors and timeouts keep the local result. Users can review the preview
  or explicitly submit a high-confidence result.
- **Replacement-aware recurrence.** A class is a weekly session plus per-occurrence exceptions:
  cancelled, rescheduled, venue changed, or extra. The engine resolves these per date with a
  clear priority, keeps the original visible as "moved", and applies the same rules everywhere:
  Today, Calendar, briefings and reminders.
- **Rowspan-aware importer.** In the XMUM HTML, multi-hour classes use `rowspan`, which shifts
  later cells to the right. The parser tracks an occupancy grid so a Saturday class doesn't
  land on Thursday. It returns warnings for malformed timetable rows. Confirmed imports activate the semester and
  replace affected sessions/exceptions in one database transaction. Failed writes roll back.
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

The core app works with local storage. Optional text and voice providers can be configured
in Settings → AI & Voice using the student's own key.

## Configure optional AI

1. Open Today → Menu → Settings → AI & Voice.
2. Choose a text or voice provider and enter your own API key.
3. Select the model or enter a custom endpoint/model where required.
4. Use Test to check the configuration, then save it.

Keys are stored in device secure storage. JSON backups contain the selected provider/model,
and exclude credentials. With typing, local parsing runs first and the chosen text provider
is called for uncertain input when AI is enabled. Phone speech is available through the
device's recognition service. Cloud voice uses the chosen voice provider.

Cross-device synchronization is recorded as a [future enhancement](docs/IMPROVEMENTS.md).
The current app stores plans locally and is distributed as an APK download on the owner's website.

## Tests

```bash
flutter analyze
flutter test                 # unit + widget tests, no network
flutter test test/domain     # just the pure-Dart engines and parser
```

- **Domain**: academic weeks, recurrence with every exception kind, free slots, timeline,
  suggestion scoring, rule extraction, briefing texts, notification planning, money totals, and
  the local parser (including table-driven sentences).
- **Importer**: compared field by field with the real XMUM fixture in `test/fixtures/`.
- **Data**: a repository contract suite runs against both the in-memory fakes and Drift
  (in-memory SQLite, tag `db`), plus backup round-trips.
- **Widgets**: every screen, run against fake repositories, a fake clock, and fake AI,
  notification and file services. There are also overflow checks on a 360 dp phone at text
  scale 1.3 in both languages.
- **Journey** (`test/features/journey_test.dart`): fresh install → onboarding with the XMUM
  fixture → Today on a Saturday shows SWE407 → "besok jam 2 rapat di A3-204" is saved and shows
  on tomorrow's Day page → a task due tomorrow is suggested and "Put it here" moves it.
- Generate a current coverage report with `flutter test --coverage` before quoting coverage metrics.

## Known limitations

- **Device verification is pending.** Real notification delivery, microphone permissions,
  file picking, backup sharing, live AI providers, and the startup target require recorded
  Android-device results. Unit/widget tests use injected services.
- **Notifications are inexact** (no exact-alarm permission), so a reminder can arrive a few
  minutes late. Their text is fixed when scheduled; Sela re-plans on every change and on resume.
  There are no per-type switches beyond "class reminders off". Android settings can mute a
  channel.
- **AI integrations need live-provider verification.** BYOK and voice transports have mocked
  tests. Real provider responses require configured credentials and device checks.
- **The rule extractor is heuristic.** Unusual phrasings in My Rules are shown as "not
  understood" and only reach the AI (when enabled) as free-text context.
- **One active semester.** Re-importing replaces the imported courses' sessions in the selected
  semester and removes changes attached to those sessions. Other schedule records are retained
  by the import contract.
- **Money is single-currency.** Totals only count expenses in your main currency, with no
  conversion. There are no budgets (by design).
- **Calendar**: no drag-to-reschedule, no all-day or multi-day banner row, and the week grid
  doesn't auto-scroll to the current time. The Today timeline is list-style, not proportional
  to duration.
- **Backup and reset** use database transactions. Backup input is validated before writes and
  restore preserves local AI destination consent. Secure keys are cleared before a reset's
  database transaction, so a failed database reset can require keys to be entered again.
- **iOS** builds are untested (Android is the primary target). Pre-Android 8 launchers use a
  generated PNG icon; Android 8+ uses the vector adaptive icon.
- **No screenshots yet.** Capture them with the guide in `docs/screenshots/README.md`.

## License & credits

The bundled fonts are Barlow, Barlow Condensed, and DM Mono (SIL Open Font License).
The mascot is drawn in code. Third-party licenses are in Settings → About.
