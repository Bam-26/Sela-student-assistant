STATUS: DONE

Theme: **accessibility** (polish theme 5): screen-reader labels for the calendar's compact tap targets.

## What was built
- **Week blocks** now speak their status. A cancelled or moved class, or a done task, used to be shown only by
  strike-through and fading, which TalkBack does not announce. Each block is now one button node read as
  e.g. "SWE403 Data Mining, 08:00–10:00 · A4#111, Moved" or "FYP report, 13:00–15:00, Done". Tap and long-press
  still work through the semantics actions.
- **Month cells** used to read only "24" (plus a separate "Deadline"). Now they read
  "Saturday, October 24, 2026, Today, Deadline, 3 items" (or "Nothing planned"), and the tap action opens the Day page.
- **Week header days** read the full date plus "Today" instead of "Mon" and "19" as two separate nodes.
- **Semester form**: the week-count − / + icon buttons had no tooltip or label. Now they are "Fewer weeks" / "More weeks".
  These were the only `IconButton`s in `lib/` without a tooltip.
- New `Fmt.longDate` (locale-aware `yMMMMEEEEd`).
- New l10n keys (EN + ID): `semesterWeeksFewer`, `semesterWeeksMore`, `a11yToday`, `a11yDone`, `a11yDayItems`.

## Files/areas touched
- lib/features/calendar/widgets/week_block.dart
- lib/features/calendar/widgets/month_cell.dart
- lib/features/calendar/widgets/week_grid_parts.dart
- lib/features/schedule/widgets/semester_form.dart
- lib/core/format.dart
- lib/core/l10n/app_en.arb, app_id.arb (+ generated localizations)
- docs/DECISIONS.md

## Tests added
- `test/features/calendar/calendar_semantics_test.dart` (3):
  - week blocks' semantics labels include "Moved" (a rescheduled class) and "Done" (a done task)
  - week header and month cells read the full date and "Today"; a semantics tap on a month cell opens the Day page
  - the semester − / + buttons are found by their tooltips and change the week count

Full suite: 540 tests pass. `flutter analyze` reports no issues.

## Decisions made
- Compact calendar targets are one merged semantics node with a composed label (see DECISIONS, polish-6).

## Known gaps / TODO for later increments
- Tapping an empty spot in the week grid to add a task at that time has no semantics action. Screen-reader users
  can add tasks with the smart input bar or the Day page instead.
- Contrast and focus order were not audited in this pass. Contrast was checked for the course palette in 00-fondasi.
