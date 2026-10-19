STATUS: DONE

## What was built
- **Calendar tab** (SPEC F3), our own design with no calendar package:
  - The header shows the month and year ("October 2026") and, in brand color, "Week 5" or "Break week". A "Today" chip jumps back to today.
  - Below it are a compact Week | Month segmented button and, in week view, an "All days" chip.
  - Switching views cross-fades. Paging animates for nearby pages and jumps for far ones. Both are instant with reduced motion.
- **Week view**:
  - Weeks page sideways (`PageView`).
  - A sticky header shows day names and circular date badges; today's badge is filled with the brand color. Tapping a badge opens that day's Day page.
  - A 44 px time gutter covers the active hours and stretches to fit anything scheduled outside them. Hour lines are faint and 15-minute lines fainter.
  - Columns show the study days by default; "All days" shows all 7.
  - Blocks are positioned by time, with the course tint and a 4 px course-color bar (brand for events, sunny for tasks). Cancelled, moved-away and done blocks are struck through and dimmed. Overlapping blocks sit side by side using `packColumns`.
  - A now-line shows on today's column, which also gets a faint brand wash.
  - Tapping a class opens the occurrence sheet; tapping a task or event opens the edit sheet; long-pressing an item opens its menu.
  - Tapping an empty spot opens the add sheet as a task at that time (snapped to 15 minutes, 1 hour long).
- **Month view**:
  - Months page sideways in a custom Monday-first grid with a week-number gutter (the academic week, blank outside teaching weeks).
  - Rounded day cells show up to 3 dots (course colors, brand for events, sunny for tasks) plus "+n", and a red deadline marker.
  - Each cell has a heat tint (surfaceAlt → brandSoft by busy-ness). Today has a brand ring, and days outside the month are muted.
  - Tapping a day opens its Day page.
- **Day page** `/day/yyyy-mm-dd`:
  - A Today-style header (year, big date, "Week 5 · Sat", mascot) and the reusable `DayTimeline`.
  - Tasks due that day without a set time are listed, with a "Nothing planned" line when the day is empty.
  - A "+" button adds an item on that date.
- **Domain (pure Dart):**
  - `overlap_layout.dart` (`packColumns`).
  - `month_grid.dart` (`monthGrid` and page-index helpers).
  - `day_summary.dart` (`summarizeDay`: dots, overflow, deadline, busy-ness).
- **Providers:** `scheduleSourceProvider` (items, settings, semester and recurrence engine, with no "now"). `dayTimelineProvider` now uses it, with the same behavior.
- 11 new strings in EN and ID.

## Files/areas touched
- Domain: lib/domain/engines/{overlap_layout,month_grid,day_summary}.dart (new).
- Calendar: lib/features/calendar/screens/{calendar_screen,day_screen}.dart and lib/features/calendar/widgets/{calendar_paging,date_header,week_view,week_page,week_block,month_view,month_cell}.dart.
- lib/features/today/providers.dart (`scheduleSourceProvider` refactor) and lib/core/router.dart (`/day/:date`, `AppRoutes.day`).
- lib/core/l10n: the ARB files and regenerated code.
- test/features/app_shell_test.dart: Calendar is no longer a placeholder, so the test now expects "October 2026" instead of the old empty-state text. The old expectation was outdated, not a regression.
- docs/DECISIONS.md.

## Tests added
19 new tests (one existing test updated). The full suite has 256 tests and all pass; analyze reports no issues.
- `overlap_layout_test` (5):
  - No overlap → 1 column.
  - 3 overlapping → 3 columns.
  - The A–B, B–C chain → 2 columns, with C reusing A's column.
  - Separate clusters keep input order.
  - Empty and zero-length ranges.
- `month_grid_test` (5):
  - Oct 2026 starts on Thursday, so there are 3 leading September days; 5 rows ending Sun 1 Nov.
  - Rows are Monday-first.
  - 6-row months: Aug 2026, Nov 2026, May 2027.
  - Feb 2027 fits in 4 rows.
  - Page indexes round-trip.
- `day_summary_test` (3): markers in order (cancelled classes and done tasks skipped), busy-ness, 3 dots + overflow, the deadline rule.
- Widget, `calendar_screen_test` (6):
  - With Saturday as a study day, the Saturday column and the SWE407 Saturday block appear, along with the "Week 5" label and the now-line.
  - With Mon–Fri study days, Saturday is hidden until "All days" is on.
  - Tapping a block opens the occurrence sheet. Tapping an empty spot at 16:00 opens the add sheet prefilled 16:00–17:00.
  - Swiping to the next week shows Week 6; the Today chip goes back.
  - In month view, tapping 24 Oct opens the Day page ("October 24", "Week 5 · Sat", SWE407), and back returns to the month.
  - A 360 px phone in Indonesian shows no overflow in week, all-days or month view. This test caught a real overflow in the controls row, which is now fixed.

## Decisions made
See the docs/DECISIONS.md entries tagged [05-calendar]:
- the pure helpers and page indexing
- `scheduleSourceProvider`
- the header and controls layout and the mode/focus rules
- the week grid metrics and tap behavior
- the month cell visuals
- the Day page route and fallback
- the motion rules

## Known gaps / TODO for later increments
- Drag-to-reschedule is not built (out of scope).
- Blocks don't slide in on save, and the week grid doesn't auto-scroll to the current time; it opens at the start of the active hours.
- The month view computes summaries for its ~35–42 days on every schedule change. That is fine at student scale; cache it if it ever gets slow.
- Multi-day events show as separate per-day blocks; there is no all-day or multi-day banner row.
- The `emptyCalendar` string is now unused, but it stays in the ARB files.
- `week_page.dart` is about 316 lines, slightly over the ~300 guideline. The header row and gutter could move to their own file later.
- No golden tests.
