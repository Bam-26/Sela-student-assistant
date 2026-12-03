# Inbox, repeating tasks and search — proposed design

2026-11-17. Design proposal only; app implementation has not started.

## Design reference

Extend the current Stempel implementation in `docs/DESIGN.md`. Use the existing Barlow / Barlow Condensed / DM Mono fonts, `SelaTokens`, radii, spacing, five-tab shell, navy input strip, task rows, tickets, fields and editor sheets. The preview embeds the font files already in this repository.

The current `TaskTile` is a flat outlined row, not a class ticket: Inbox reuses that row. More entry points reuse `Ticket`. No mascot redraw, new palette, gradients, shadows, sixth tab, or replacement design language. UI remains English, with implementation strings localized in EN/ID.

## Entry points

- Keep Today / Calendar / Wishlist / Money / More in their current positions for this proposal. The previously discussed Notes-tab change is a separate pending navigation change.
- Today: an `All tasks` text action beside the existing Unscheduled today heading opens Inbox. A small Without a date summary leads to Inbox's No date filter, without mixing undated tasks into dated daily work.
- More: add Inbox and Search entry tickets above the existing entries, using the same stub/tear line/arrow arrangement.
- Inbox and Search live under More's existing navigation branch; More remains selected while viewing those pages. Opening Inbox from Today leads to the same destination.
- Search icon on Today and Inbox opens the same global search screen.
- Keep Today as the daily schedule, Inbox as the complete task collection, and Wishlist as things/activities the user may want later.

## Inbox

- Standard back/title/search/add app bar, with title `Inbox`.
- A short count line: `6 open · 2 without a date` (example data).
- Existing-style wrapping chips: Open, No date, Upcoming, Overdue, Done. Open is the default and includes unfinished dated and undated tasks. Done is separate.
- Open groups: Overdue, Today, No date, Upcoming; each has a quiet count. Sort dated groups by due date; No date by most recently updated. No duplicated task across groups.
- Reuse the existing checkbox, title, metadata and tap-to-edit behavior from `TaskTile`. Due date, course/tag and optional repeat icon/summary fit on wrapping metadata lines. Overdue text uses the existing danger color.
- Check completes a task; show Undo. Done rows remain available through Done. Reopening returns a task to its original group.
- No date empty state: `No undated tasks.` Overdue empty: `You're all caught up.` Done empty: `Completed tasks will appear here.`

## Repeating tasks

- Add one `Repeat` row after Due in the existing task editor. Default `Doesn't repeat`; no change for ordinary tasks or other item types. Remove the task estimate controls when implementing the already-approved estimate removal, independently of recurrence.
- Repeat opens a familiar bottom sheet: Doesn't repeat, Daily, Weekdays, Weekly, Monthly. Daily/weekly/monthly allow every 1–12 periods. Weekly has Mon–Sun day buttons with at least one selected day. Ends: Never or On a date.
- Summary examples: `Weekly · Fri`, `Every 2 weeks · Mon, Thu`, `Monthly · day 19`. Monthly dates missing in a shorter month use its last day while retaining the original day for subsequent months.
- Repeating tasks need a first due date. Weekly selected days start on/after that date, rather than producing a task on a mismatched start weekday. End date cannot precede the first due date.
- Done saves completion history for that occurrence and advances the series to its next due occurrence. Undo restores both the completed occurrence and next-date change. Missed occurrences must not silently disappear or create an unbounded backlog.
- Editing a series changes the current and future occurrences, while past completed occurrences stay intact. The editor states this scope. A future per-occurrence exception editor can be added later without changing the visual design.
- Delete a repeating task opens `This occurrence` / `This and following`; explain that the first keeps upcoming occurrences. Both support Undo. Ended series keep their completed history.
- Parser additions such as `every Friday` come after the editor/data behavior is implemented; the preview does not imply those commands already work.

## Global search

- Standard back/title app bar, existing filled outlined search field, clear action, and wrapping All / Tasks / Events / Notes chips.
- Search local titles, notes/body, tags and course codes. Keep results grouped by type. Existing local note search remains usable.
- Show task due/completion metadata, event date/time/place, note excerpt. Use the existing brandSoft for a quiet matching-word highlight.
- Tapping a task opens its editor; events and notes open their existing detail/editor destinations. Preserve query and type filter on return.
- Empty query: `Find a task, event or note.` No matches: `No matches. Try another word.` No AI request or voice upload is involved in searching.

## Preview coverage and review

The interactive design shows Inbox filters and checkboxes/Undo, task editing, recurrence settings and scoped deletion, and local search with item-type results. Today/More entry points preserve the existing shell. Existing secondary pages are represented as entry points, not redesigned.

Example records are local demonstration data; the preview never reads or writes the app database. Changes to preview tasks reset when reloaded. This is an HTML approximation of Flutter components, not a running Flutter build.

Review at 390 and 360 dp, plus 320 px and text scale 1.3: wrapping filters, long titles, repeated-task summaries, keyboard focus, bottom-sheet actions, light/dark contrast. The full app still requires its normal analyze/tests/device checks after implementation. No Flutter app files are changed for this design proposal.

Checks performed: JavaScript syntax, embedded-font/fragment-size validation, unique static IDs and source review. Browser layout/interaction checks could not run: local connections are denied in the execution environment and Browser Use blocks local-file navigation. Responsive visual checks therefore remain unverified.
