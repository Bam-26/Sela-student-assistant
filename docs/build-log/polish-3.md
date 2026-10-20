STATUS: DONE

Theme: **performance** (polish theme 7): stop recomputing and rebuilding everything on the minute tick, and memoize the engines.

## What was built
- **`todayProvider`** (`core/providers.dart`) holds today's date, taken with `nowProvider.select(LocalDate.fromDateTime)`.
  It only changes at midnight. These now watch it instead of the full `nowProvider`:
  - the calendar screen, the week page header and the month page
  - the Day page date, plus its mood via `select(SelaMood.forTime)`
  - `moneyViewProvider`, the smart input bar and the close-day sheet

  Before this, the month grid recomputed 42 day summaries every minute, and Money re-aggregated every expense every minute.
- **Week view:** only the today column watches the minute, through `select(MinutesOfDay.fromDateTime)` for its now-line.
  The other columns and the grid are not rebuilt.
- **`dayTimelineProvider(date)`** follows the tick only when `date` is today. Other dates (the Day page for tomorrow or
  yesterday) recompute at midnight or when their data changes. "Now" cannot change their free slots before then.
- **Memoization:**
  - `RecurrenceEngine.occurrencesOn` caches an unmodifiable list per date. The engine is immutable and is rebuilt only
    when the schedule changes.
  - `ScheduleSource.entriesOn(date)` and `busyOn(date)` cache the scheduled entries per date. The `ScheduleSource` object
    survives ticks, so a tick only redoes free slots and sorting (`timelineWithFreeSlots`, which `buildTimeline` now
    delegates to).
  - The week page and `suggestionsProvider` use the cached entries.

## Files/areas touched
- lib/core/providers.dart, lib/domain/engines/{recurrence_engine,timeline_builder}.dart
- lib/features/today/providers.dart, lib/features/suggestions/providers.dart, lib/features/money/providers.dart
- lib/features/calendar/{screens/calendar_screen,screens/day_screen,widgets/month_view,widgets/week_page}.dart
- lib/features/input/widgets/smart_input_bar.dart, lib/features/briefing/widgets/close_day_sheet.dart
- docs/ARCHITECTURE.md (new "Time & caching" paragraph), docs/DECISIONS.md

## Tests added
- recurrence_engine_test: a "memoization" group with 3 tests: the same list is returned for the same date, cached lists
  are unmodifiable, and a range equals the per-day results.
- timeline_builder_test: `timelineWithFreeSlots` from cached entries equals `buildTimeline`.
- test/features/today/timeline_tick_test.dart (new):
  - At 23:58→23:59, only today's timeline emits. Tomorrow's timeline and `todayProvider` stay quiet.
  - At midnight, both emit and tomorrow becomes `isToday`.
  - `ScheduleSource` and its cached entries are the same objects across a tick.
- The full suite has 533 tests and all pass. `flutter analyze` reports no issues.

## Decisions made
- See DECISIONS [polish-3].

## Known gaps / TODO for later increments
- Today's own timeline and the suggestions still recompute every minute (by design: now-line and slot trimming).
- `summarizeDay` in the month view is not cached per date; it now only runs on data or day changes, so this was left alone.
