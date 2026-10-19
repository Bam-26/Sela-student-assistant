STATUS: DONE

## What was built
- **Today screen** (SPEC F2):
  - Header with the greeting (by time of day and name), a big date, "Week 5 · Mon" / "Minggu 5 · Sen" (the full weekday outside teaching weeks) and the mascot in the time-of-day mood.
  - Timeline fed by `dayTimelineProvider(date)`, which recomputes when items, the schedule or settings change and on every minute tick (`nowProvider`).
  - "Due soon" chips scroll sideways; overdue chips are red. "Unscheduled today" is a task list. Pull to refresh re-reads the clock.
  - Empty state shows the mascot, a line and an "Add something" button.
  - A pinned placeholder input bar ("Tell Sela anything…", 56 px pill with the mascot and a send arrow) plus a "+" button. Both open the manual sheet.
- **`DayTimeline` widget** (`features/today/widgets/day_timeline.dart`), reusable for any date:
  - Time gutter on the left.
  - Class blocks use the course tint with a 4 px bar. Badges mark Cancelled, Moved, Room changed and Replacement. Cancelled and moved-away classes are struck through.
  - Detail lines: "Moved to Fri 23 Oct 14:00 · B2-101", "Moved from …", "Usually A4#111".
  - Event blocks use brand tint. Task blocks have a done check with a dot burst of 400 ms or less (skipped under reduce-motion).
  - Free slots are dashed blocks: "Free 10:00–12:00 · 2h".
  - A red now-line shows the current time.
- **Interactions:**
  - Tap a class → the occurrence sheet from inc 03. Tap a task or event → the edit sheet.
  - Swipe a task right → done or undone.
  - Long-press → menu with Mark done, Edit, Move to tomorrow, Move to Someday and Delete. Moves and deletes show a snackbar with Undo.
  - Tap a free slot → the add sheet, preset to that time.
- **Manual add/edit sheet** (`features/items/widgets/item_editor_sheet.dart`):
  - Segmented type control (Task, Event, Note, Someday) and a title.
  - Note body (notes only).
  - Optional date with clear, an "at a set time" switch with start and end, estimate chips and tags.
  - Validation for a missing title, events without a time, and end before start.
- **Someday tab** (SPEC F12): a newest-first list of ideas showing estimate and #tags. You can add (FAB or the empty-state action), edit, delete, and "Make it a task…" (date picker starting on tomorrow; snackbar confirmation). Empty state with the mascot.
- **Notes** (More → Notes, SPEC F13):
  - The list has a search field (text, or `#tag`), tag chips that fill the search, and a "no match" line. Empty state with a "New note" action.
  - The editor (`/more/notes/new`, `/more/notes/:id`) has title, tags and a markdown body, with a preview toggle (`flutter_markdown_plus`) and delete with confirmation. Back or ✓ saves; an empty new note is discarded.
- **Domain (pure Dart):**
  - `item_actions.dart`: toggleDone, moveToTomorrow, moveToSomeday, promoteToTask.
  - `item_draft.dart`: sheet draft → Item, plus validation.
  - `note_search.dart`: searchNotes, parseTags.
- About 65 new EN and ID strings.

## Files/areas touched
- Dependencies: pubspec.yaml and the lock file (flutter_markdown_plus).
- Core: lib/core/{providers.dart (nowProvider), router.dart (note routes), format.dart (duration, dateTime)}, plus the l10n ARB files and regenerated code.
- Domain: lib/domain/engines/{item_actions,item_draft,note_search}.dart.
- Shared item UI: lib/features/items/** (new).
- Today: lib/features/today/{providers.dart, screens/today_screen.dart, widgets/*}.
- Someday and Notes: lib/features/someday/screens/someday_screen.dart and lib/features/notes/screens/{notes_screen,note_editor_screen}.dart.
- Docs: docs/DECISIONS.md, docs/ARCHITECTURE.md (items/ folder).
- `dart format` reflowed one line in test/core/settings_provider_test.dart. Formatting only.

## Tests added
35 new tests. The full suite has 237 tests and all pass; analyze reports no issues.
- **Unit:**
  - `item_actions_test` (8): toggle; move to tomorrow for scheduled, overdue, due-date-kept or bumped, unscheduled, and no-date items; someday; promote.
  - `item_draft_test` (10): validation, date/time → due vs scheduled, someday and note field dropping, editing keeps id/created/done/due time, type change resets done, fromItem round-trip.
  - `note_search_test` (5): ordering, text, `#tag` exact match, words on tags with AND logic, parseTags.
  - `now_provider_test` (1): `nowProvider` ticks exactly at the minute boundary and re-arms.
- **Widget, Today (7):**
  - With fake repos and a FakeClock: classes in order. The cancelled class is struck through with a "Cancelled" badge. "Free 10:00–12:00 · 2h" and "Free 14:00–23:00" appear. "Week 5 · Mon" shows, and the now-line sits between the 08:00 and 10:00 blocks.
  - Swiping a scheduled task marks it done in the repo, struck through. Swiping an unscheduled task works too.
  - Long-press → "Move to tomorrow" changes the due date, it moves to "Due soon" and the snackbar shows.
  - "+" → Event → save puts it on the timeline at the next full hour.
  - Tapping a class opens the occurrence sheet, and cancelling there updates the timeline.
  - Indonesian labels, and a rescheduled class showing both the struck original and the new copy.
- **Widget, Someday (2):** add (with estimate) then promote via the date picker to a task due tomorrow 23:59; delete from the menu.
- **Widget, Notes (2):** create two notes (via ✓ and via back), then search by text, by `#tag` and with no match. An existing note opens in preview, toggles to edit and saves.

## Decisions made
See the docs/DECISIONS.md entries tagged [04-today]:
- the markdown package
- the `features/items` shared UI
- `nowProvider` and `dayTimelineProvider`
- the manual sheet rules
- move to tomorrow, move to Someday and promote semantics
- the Today layout and empty-state rule
- the Notes search and save-on-leave behaviour

## Known gaps / TODO for later increments
- The input bar is a placeholder that opens the manual sheet. Smart input (parser + preview card) comes in inc 06, and the floating Sela suggestion card in inc 07.
- Timeline rows are list-style, not height-proportional to duration. Overlapping items are listed in start order, not side by side.
- Items do not slide in when saved; only the done dot burst is animated.
- The manual sheet does not edit `location` or `courseId` (both are kept when editing). Note tags are free text with no tag picker.
- "Close the day", notifications and the Calendar views are out of scope. Calendar should reuse `DayTimeline` and `dayTimelineProvider(date)`.
- No golden tests (not required).
