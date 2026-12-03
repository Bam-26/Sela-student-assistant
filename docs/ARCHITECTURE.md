# Sela — Architecture

Process model: **Incremental** (see `increments/`). Each increment ends with a runnable app,
green tests, and a git commit made by the runner script.

## Layers (feature-first clean architecture)

```
presentation  (Flutter widgets, Riverpod providers/notifiers, go_router)
      │  depends on
      ▼
domain        (pure Dart: entities, value objects, engines, repository interfaces)
      ▲  implemented by
      │
data          (Drift database, repository implementations, services: AI, notifications,
               timetable importer, settings, backup)
```

Rules:
- `domain/` imports **no Flutter and no packages** except `meta`/`collection`/`equatable` (optional).
  Everything there is unit-testable with `dart test` semantics.
- `presentation/` never talks to Drift or plugins directly — only through providers that expose
  domain interfaces.
- Services with side effects (AI, notifications, file picking, clock) are behind interfaces in
  `domain/` (or `core/`) so tests can inject fakes. Inject a `Clock` everywhere "now" matters.

## Folder layout

```
lib/
  main.dart                     # bootstrap: Flutter bindings, font licences, ProviderScope
  app.dart                      # MaterialApp.router, theme, l10n
  core/
    clock.dart                  # Clock interface + SystemClock
    theme/                      # tokens.dart, app_theme.dart, course_palette.dart
    l10n/                       # ARB files (app_en.arb, app_id.arb) → generated
    router.dart
    ai_config.dart              # model name constant, feature flag
    widgets/                    # shared widgets (SelaMascot, SectionHeader, EmptyState…)
  domain/
    entities/                   # item.dart, course.dart, class_session.dart, class_exception.dart,
                                # semester.dart, expense.dart, rule.dart, settings.dart, …
    engines/
      recurrence_engine.dart    # occurrences for a date/range incl. exceptions & break weeks
      academic_week.dart        # week number from semester
      timeline_builder.dart     # builds ordered TimelineEntry list for a day
      free_slot_finder.dart
      suggestion_engine.dart
      rule_extractor.dart       # markdown → structured rules
      briefing_composer.dart    # morning / tomorrow / close-day texts
    parsing/
      local_parser.dart         # NL → ParseResult (split into helpers: dates, times, money…)
      parse_result.dart
    importers/
      xmum_timetable_parser.dart   # pure Dart, takes HTML string (use package:html)
    repositories/               # abstract interfaces
    services/                   # abstract AiService, NotificationScheduler, FilePicker…
  data/
    db/                         # Drift tables, database.dart, daos, mappers
    repositories/               # Drift implementations
    services/
      byok_text_ai.dart         # user's chosen provider over HTTPS
      disabled_ai_service.dart  # used without a configured text provider
      local_notification_scheduler.dart
  features/
    onboarding/  today/  calendar/  schedule/  input/  suggestions/
    notes/  someday/  money/  rules/  briefing/  settings/
    items/  (shared item UI: add/edit sheet, long-press menu, swipe-to-done, providers)
      (each: screens/, widgets/, providers.dart)
test/
  domain/ … unit tests mirroring lib/domain
  data/   … repository tests (in-memory Drift or fakes)
  features/ … widget tests
  fixtures/ … (read-only) sample inputs
  helpers/  … fakes: FakeClock, FakeAiService, FakeNotificationScheduler, in-memory repos
```

Note: `package:html` is a pure-Dart HTML parser — allowed in `domain/importers` as an exception.

## Packages (pick latest compatible versions)

| Purpose | Package |
|---|---|
| State | flutter_riverpod (no code generation) |
| Routing | go_router |
| DB | drift, drift_flutter (or sqlite3_flutter_libs + path_provider), drift_dev + build_runner (dev) |
| HTML parsing | html |
| IDs | uuid |
| Dates/i18n | intl, flutter_localizations (gen-l10n) |
| Notifications | flutter_local_notifications, timezone, flutter_timezone |
| Files | file_picker (import), share_plus (export backup) |
| App info | package_info_plus (Settings → About version) |
| Markdown | flutter_markdown (or markdown_widget if the former is discontinued) |
| AI | Provider HTTPS APIs, user keys in flutter_secure_storage |
| Fonts | bundled TTF in assets/fonts (no runtime fetching) |
| Tests | flutter_test, mocktail (optional) |

## Data model (Drift tables, ids are UUID strings, times stored as UTC ISO or epoch ms)

- `items`: id, type (task|event|note|someday), title, body (markdown), startAt, endAt, dueAt,
  estimateMinutes, done, doneAt, tags (comma list), courseId?, location?, createdAt, updatedAt, source (manual|parser|ai|import)
- `expenses`: id, amountMinor (int, e.g. sen/cents), currency, category, note, spentAt, createdAt
- `semesters`: id, name, week1Monday (date), weekCount, breakWeeks (comma list of academic-calendar week indexes), isActive
- `courses`: id, code, title, lecturer, colorIndex, isElective
- `class_sessions`: id, courseId, semesterId, weekday (1=Mon..7=Sun), startMinutes, endMinutes, venue?, weekStart, weekEnd
- `class_exceptions`: id, sessionId?, courseId, date (local date of the ORIGINAL occurrence; for extra = the new date),
  kind (cancelled|rescheduled|venueChanged|extra), newDate?, newStartMinutes?, newEndMinutes?, newVenue?, note?
- `rules_doc`: single row: markdown text, updatedAt
- `settings`: key/value table (typed accessors in a SettingsRepository)
- `suggestion_feedback`: date, slotStart, itemId, action (accepted|later|dismissed) — so dismissed ones don't come back today

## Key algorithms

**Academic week**: `week = floor((date - week1Monday).inDays / 7) + 1`, then subtract the number
of break weeks before it; break weeks themselves → `null` (no classes). Outside semester → `null`.

**Recurrence**: for date D with academic week W (non-null), for each session with weekday == D.weekday
and weekStart ≤ W ≤ weekEnd → occurrence. Then apply exceptions keyed by (sessionId, D):
cancelled → mark cancelled (keep visible); venueChanged → override venue; rescheduled → original marked
"moved" (struck-through) + new occurrence on newDate/newTime; extra exceptions dated D → add occurrence
flagged replacement. Rescheduled occurrences landing on D from other dates must appear on D.

**Free slots**: active window [activeStart, activeEnd] ∩ (if date is today: [now, …]) minus union of busy
blocks (non-cancelled classes, events, scheduled tasks). Merge overlaps. Drop slots < 15 min.

**Time & caching**: `nowProvider` ticks at each minute boundary; `todayProvider` is its date only
(changes at midnight). Widgets that need just the date (calendar headers, month cells, Money) watch
`todayProvider`; only today's timeline, the week view's today column (now-line) and suggestions follow
the minute. `RecurrenceEngine.occurrencesOn` and `ScheduleSource.entriesOn` are memoized per date
(both are immutable and rebuilt only when their data changes), so a tick only redoes free slots.

**Suggestions**: for each slot (soonest first) pick the best candidate: tasks not done, unscheduled,
due within 7 days, allocation ≤ slot length, rule-compatible (minBlock, quiet hours). Task allocation is 30 minutes or the larger minBlock. Score = urgency
(due soon) + fit (allocation/slot ratio close to 1) − penalty if dismissed earlier today. Fallback: Someday items
tagged short. Meal suggestions only if slot ≥ rule `noMealSuggestionUnder` (default 75 min) and slot overlaps 11:30–14:00 or 18:00–20:30.

## Optional provider AI

- Text AI is selected in Settings → AI & Voice and uses the student's own API key.
  Provider choices and model ids live in settings. Keys live in secure storage.
- `aiServiceProvider` creates `ByokTextAi` for a selected provider, or
  `DisabledAiService` when a text provider has not been configured.
- The local parser runs first. Text AI is called for low-confidence input when enabled.
  Errors and timeouts return the local result.
- Gemini is supported through its direct API using the user's key.
- App startup initializes Flutter and the provider scope. Platform services initialize lazily.
- Cross-device synchronization is a future enhancement recorded in `docs/IMPROVEMENTS.md`.
