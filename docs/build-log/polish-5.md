STATUS: DONE

Theme: **bugs in the core loop** (polish theme 2), in the onboarding/settings → Today → suggestions path.

## What was built
- **Fixed: night-owl active hours gave no free time.** Onboarding and Settings let the user set active hours
  that end after midnight (From 07:00, To 01:00). That end is before the start, so the active window had zero
  length. As a result:
  - Today and the Day page had no free slots.
  - `suggestionsProvider` never suggested anything.
  - The month view showed no free time.
  - The week grid shrank to one hour.

  No error was shown anywhere.
- New `AppSettings.activeWindowEnd`: it is the end time when the end is after the start, and midnight (24:00)
  otherwise. All four places that use the window now read it: `dayTimelineProvider`, `suggestionsProvider`,
  `MonthView` day summaries and the `WeekPage` grid range. The stored setting is not changed.
- Also re-read for bugs, with nothing found: the reminder planner, `ReminderSync`, notification taps, and the
  onboarding draft and finish flow. An empty set of study days was already handled (the week view shows all days).

## Files/areas touched
- lib/domain/entities/app_settings.dart
- lib/features/today/providers.dart, lib/features/suggestions/providers.dart
- lib/features/calendar/widgets/{month_view,week_page}.dart
- test/domain/entities/entities_json_test.dart, test/features/today/active_window_test.dart (new)
- docs/DECISIONS.md

## Tests added
- entities_json_test: `activeWindowEnd` returns the normal end, returns 24:00 when the end is before the start,
  and returns 24:00 when the end equals the start.
- active_window_test: on a day with no classes and active hours 09:00 → 01:00, Today's timeline has one free
  slot from 09:00 to 24:00. This test fails without the fix.
- The full suite has 537 tests and all pass. `flutter analyze` reports no issues.

## Decisions made
- See DECISIONS [polish-5].

## Known gaps / TODO for later increments
- Free time after midnight (00:00–01:00 in the example) is not offered on the next day. Free slots are still
  found within one day.
- The hours pickers don't explain that an end before the start means "until midnight". A hint needs new
  EN/ID strings, which were left out to keep this pass small.
