# Progress

Last updated 2026-12-02. Requirements and acceptance criteria are in `docs/SPEC.md`. A concise Indonesian portfolio summary and current feature list are in `README.md`.

## Remaining bar fix, 0.1.4+5 (2026-12-04)

- The "88%" tag on the Money remaining bar stretched across the whole card (a `Container` with `alignment` fills its width), so it looked like a second bar. Now `Center(widthFactor: 1)` keeps it as wide as its text, over the end of the fill.
- New `test/features/money/remaining_bar_test.dart` (tag width, tag position). The user ran `flutter test test/features/money`: all passed.
- Version bumped to 0.1.4+5 for the release with this fix.

## Money page redesign, step 1 (2026-12-03)

- Version bumped to 0.1.3+4 for the release with these Money changes.
- Money now has a "Today's damage" receipt (today's total and today's expenses) and a "This month" card ("Remaining this month" bar that shrinks to the left, navy / warning / danger, then By category with percentages).
- New: `domain/engines/month_remaining.dart`, `todaySpending()` in `money_summary.dart`, widgets `today_damage_card.dart`, `month_remaining_card.dart`, `remaining_bar.dart`. Removed `money_totals.dart`. New strings in EN + ID.
- Tests: added `test/domain/engines/month_remaining_test.dart` and two Money widget tests; updated Money tests for the new layout.
- Step 2 done: Transactions is its own page (`screens/transactions_screen.dart`, route `/transactions`), opened from the "All transactions" row at the bottom of Money. Money tests open it for history checks; the text-scale test opens it too.
- Edit expense/income sheet: Delete button (closes the sheet, Undo in a snackbar, like the swipe). Shared `expense_delete.dart`; one new widget test.
- Categories: Drink and Entertainment added (7 in total; Other is labelled Others). Coffee/tea words now give Drink, Netflix/Spotify give Entertainment. Six tests changed from Food to Drink on purpose; five parser cases added.
- Verified 2026-12-03 by the user: `flutter analyze` 0 errors (7 infos in older files); full `flutter test` 1015 passed, 1 failed (text-scale Money in Indonesian, `pageBack()` needs the English tooltip). Fixed in 81924ef; the user then re-ran `flutter analyze` (0 errors, same 7 infos) and the full `flutter test`: 1016 passed, 0 failed.

## Last touches before the GitHub upload (2026-12-03, version 0.1.2+3)

- Onboarding is 4 steps; step 4 "Last touches" has briefings, inspiration, currency (MYR, IDR, SGD, CNY) and notifications. The Money step is removed.
- Today: every class ticket lines up (same stub and time size); the course name is the title, the code follows the venue. No NEXT label.
- Pick course is a Stempel card (course-colour code stubs, PICKED stamp, dashed "No course"). The class sheet opens with the class ticket and one small ticket per action, each with a hint.
- Navigation: the active tab is an inset rounded box on every page.
- Typing a task: one shared word ("big data") no longer picks a course; the Class field shows "+ Add" for tasks and events.
- Money: Week | Month switch beside Transactions (remembered); removed from Settings.
- Calendar week: now-marker with the time in the hour column, a faint line across days and a bold line over today.
- Tasks: receipt with Open / No date / Overdue counts and one-row filters (shared `SegmentSwitch`).
- Notes, Wishlist, Timetable, My Rules and Settings have the Today (home) button in the top bar, like AI & Voice.
- Opening an editor sheet closes the previous "Saved — Undo" snackbar, which covered the sheet's Save button for 3 seconds.
- After a save from "What's on your mind?" (Save, or Edit then Save) the keyboard closes. A problem (e.g. a clash) keeps it open so the text can be fixed. Only the new test was run after this change.
- "What I understood" type picker is a ticket sheet (navy header, icon stubs, PICKED stamp), option A. Category picker unchanged.
- Pick course is now a bottom sheet like the Type sheet (colour dot + code stub, navy stub when picked, no stamp).
- "dicancel" / "dicancelkan" now mean a cancelled class.
- First full test run: 4 failures. Fixed two of my own test mistakes (course picker, journey) and the two above.
- The user ran `flutter analyze` (0 errors, 7 infos) and `flutter test` (1000 passed) on 2026-12-03, after all of the changes above.

## Documentation conflicts resolved (2026-12-03)

- DESIGN.md date picker: month/year dropdowns, manual typing (pencil mode) removed, matching SPEC and the code.
- DESIGN.md Today header: the mascot menu lists Notes, Wishlist, Timetable, My Rules and Settings; Inbox is in the Tasks tab, matching the navigation section, SPEC and the app.
- CLAUDE.md Hard rules: the Firebase line now says there is no Firebase and AI uses the user's own on-device key. Edited with the user's explicit approval (2026-12-03).
- With this, every item from the 2026-12-03 audit (2 P1, 6 P2, 3 doc conflicts) is handled. The user ran the tests after each code fix and reported them passing.

## Partly understood repeats are flagged (2026-12-03)

- "meeting tiap Senin dan Funday jam 9 pagi" no longer saves as "every Monday" with "dan Funday" in the title; it shows the existing repeat problem so the user fixes the days first. Correct lists ("Senin dan Rabu") and ordinary words ("dan teman") are unchanged.
- Changed `repeat_parser.dart` only; no UI, strings or design. Added `test/domain/parsing/partial_repeat_test.dart`. Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Notes are not read as commands (2026-12-03)

- "note: ubah format laporan" (and `catat`, `ide:`, `wishlist` entries) is saved as a note/wish again, instead of being treated as a change, cancel or work command on a task.
- Changed `local_parser.dart` (shared `isNoteOrWishEntry`) and `features/input/providers.dart`; no UI, strings or design. Added `test/features/note_command_words_test.dart`. Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Put here checks work sessions (2026-12-03)

- The Sela card no longer suggests working on a task in a slot that ends after its deadline. Overdue tasks are still suggested (marked overdue).
- Put here re-checks the session against the latest timetable before saving; a clash or a late session is not saved (existing "Couldn't save" message).
- Changed `suggestion_engine.dart` and `features/suggestions/providers.dart`; no UI, strings or design. Added `test/features/suggestions/put_here_checks_test.dart`. Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Schedule summaries match Calendar (2026-12-03)

- Close the day's Tomorrow list now shows repeating events (e.g. a daily event that started today), matching the tomorrow briefing and Calendar.
- Morning and tomorrow briefings no longer call a day "free" when it has an unfinished work session; they add "Work sessions: Report 14:00." / "Sesi kerja: Report 14:00." (new copy approved by the user).
- Changed `close_day.dart`, `briefing_facts.dart`, `briefing_texts.dart`, `briefing_composer.dart`; no screen or design change. Added `test/domain/engines/schedule_summary_consistency_test.dart`. Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Move to tomorrow moves work sessions (2026-12-03)

- "Move to tomorrow" on a task with work sessions now moves its unfinished sessions from today or earlier to tomorrow (same time and length), so the task leaves today's Today/Close the day lists. Finished and future sessions stay. Deadline: kept if later, moved to tomorrow if earlier.
- Changed `item_actions.dart` only; no UI, strings or design. Added `test/domain/engines/move_to_tomorrow_sessions_test.dart`. Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Class cancel picks the right session (2026-12-03)

- "batal kelas SWE403 besok jam 14:00" now cancels the 14:00 session, not the first session of the day. A time inside a session also works; a time with no session gives "couldn't find that class".
- With two sessions that day and no time, Smart Input asks "When should it happen?" (existing message) and saves nothing, instead of cancelling the first one.
- Changed `local_parser.dart` and `parse_outcome.dart` only; no UI, strings or design. Added `test/domain/parsing/class_cancel_session_test.dart`. Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Backup restore fixes (2026-12-03)

- Restore now rejects a file missing any backup section (for example only `format` and `version`) instead of treating it as an empty backup and wiping local data.
- Restore now accepts repeating events, so a backup SELA made with a repeating event no longer fails with "Malformed backup". A repeating event without a start time is still rejected.
- Only `json_backup_service.dart` and `backup_validation.dart` changed; no UI, strings or design. Added `test/data/backup_restore_regression_test.dart`. Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Manual test pass on the device (2026-12-03)

- The user ran 8 manual cases and all passed: expense from "makan 15rb", Undo on the Saved snackbar, typed cancel with confirm and Undo, overdue task in Overdue, category sheet delete with Undo, note list showing 3 lines and "+7 more", note search by body text, and empty input not saving.
- This confirms the Undo, category detail and Notes B-A changes by hand. `flutter analyze` and `flutter test` for these changes are still not reported.

## Notes list redesign B-A (2026-12-03)

- Note cards are now "Kepala berlubang" tickets: navy header with tags or a NOTE stamp and the date, perforation with notches, title and up to 3 lines of the note, then "+N more". New `note_card.dart` and `note_snippet.dart`; EN/ID string `noteMoreLines`.
- Tests added: `note_snippet_test.dart` and a Notes screen widget test (stamp vs tags, 3-line limit). Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Category detail in Money (2026-12-02)

- Category bars and the month card's category rows open a sheet listing that category's expenses for the month (e.g. Shopping: clothes, kettle), with a total. Rows edit on tap and delete on swipe. New `categoryDays` in `money_summary.dart`, `category_detail_sheet.dart`, EN/ID string `categoryDetailEmpty`.
- 2026-12-03 fix: deleting a row inside the sheet now shows Undo inside the sheet (it was hidden behind it). Original category spacing restored, no chevrons.
- Tests added: `categoryDays` unit test and two Money screen widget tests (sheet contents; Undo reachable in the sheet). Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Undo on every saved snackbar (2026-12-02)

- The smart-input "Saved · …" snackbar now has Undo for every outcome (items, money, class changes, reschedules, work sessions, cancellations). Wishlist Plan and the Sela card's Put here also gained Undo. Class-change undo restores the previous exception. Decision logged in DECISIONS.md.
- Added `test/features/schedule/undo_exception_test.dart`. Not run yet: `flutter analyze` and `flutter test` (the user runs them).

## Separate task deadline and work sessions (2026-12-02)

- Applied the approved Stempel bersih date picker, deadline-only task editing and separate perforated Work Session form. Other screen designs remain unchanged.
- Added linked multi-session work planning, custom hours/minutes, session editing/completion/removal, timeline/calendar/free-slot/reminder integration and Undo for session completion. Finishing a session leaves the task pending.
- Added schema v5 compatibility for existing scheduled tasks and backup validation. Session writes and task-editor saves check stale snapshots and use transactions; overlap/deadline warnings require an explicit override.
- Added confirmed local work commands and colloquial deadline postponement. Ambiguous task time changes ask for deadline versus session; missing/duplicate titles or stale previews do not create tasks.
- Verification: all 927 Flutter tests passed; all 6 final work-session UI/command regressions also passed, including the single deadline-time picker and reopening custom duration. Analyzer over lib/test and the visual review tool reported no issues. Schema-v4 upgrade, stale writes, session conflicts, overnight sessions, recurring history, backup validation, custom duration, Undo and input commands are covered. Rendered task/date/work-session screens were visually inspected in `build/review/` using `tool/work_session_visual_review_test.dart`. Native-device notification delivery is not part of this verification.

## Deadline parsing and explicit comma titles (2026-12-02)

- Recognize deadline/due/tenggat as metadata before date/time instructions, rather than leaving the marker in a new task title. Both comma and no-comma forms remain supported.
- A comma followed by recognized instructions separates a literal title from metadata. The title portion is protected from date/time extraction, including title numbers, and ordinary commas/notes/wishes retain existing behaviour. Tags and input-span offsets remain supported.
- Explicit task deadline times now reach the preview and update resolver through ParseResult.start; persistence still writes dueAt only and does not schedule a work session. The existing bare-hour convention remains; “7 pagi” explicitly means 07:00.
- Deadline postponement accepts “tugas laporan, deadline diundur jam 9 pagi” and the form without a comma. Existing task titles with an accidentally retained trailing deadline/due/tenggat marker can be matched without renaming them; ambiguous matches and stale changes remain rejected.
- Added parser and complete preview/save/postponement regressions, including English due dates, literal-title commas and numeric titles. Verification: the full Flutter suite passed all 913 tests; the final 8-case parser/UI regression also passed, including metadata tags. Flutter analyze reported no issues; whitespace checks passed. No UI layout or styling files were changed for this fix.

## Compact Wishlist and manual acceptance update (2026-12-02)

- Reduced Wishlist ticket inner/top/bottom spacing, star control space and action-row gap. Retained ticket styling, type stub, fonts, outlined/tilted actions, favourites and all behaviour. Star and action controls retain 44px targets; long titles and metadata may still grow the ticket.
- Verified the existing Today smart-input draft survives Today → Calendar/Tasks/Money → Today without saving an item. Added a navigation regression; no application input/navigation logic change was needed.
- User reported manual test 26 (overdue deadline edits), test 37 (Bible inspiration) and Search Back navigation passed. Time/room changes and deadline postponement remain under manual testing.
- Verification: all 24 Wishlist/navigation/assistant-command tests passed. Flutter analyze reported no issues.

## Meal suggestion identity and current-time marker (2026-12-02)

- Root cause of repeated Lunch: accepting the first meal splits the free slot, while feedback only suppresses the original slot. The next gap then qualified for the same meal again.
- Seed the suggestion engine with Got it meals already scheduled on that date. Lunch and Dinner are tracked independently; a new day can receive its own suggestions. Recognize both old minute-based meal ids and new typed ids, including renamed or moved meal events. No backup/schema migration is needed.
- Meal acceptance checks again inside the database transaction. A stale suggestion with a changed slot reuses the existing meal, and concurrent acceptance cannot create a second copy. Existing saved duplicate events are retained for the user to review/delete.
- The current-time marker now sits above the first timeline row whose end time has not passed. It stays above a 12:10–12:40 task at 12:11/12:39 and moves below it at 12:40, including the adjacent-event boundary. Row visuals are unchanged.
- Verification: all 80 related suggestion, Today, Calendar, text-scale, SQLite transaction and journey tests passed, including legacy meals, next-day suggestions, Dinner availability and concurrent acceptance. Flutter analyze reported no issues.

## Smart-input task/event cancellation (2026-12-02)

- Fixed the reported “Party di hari jumat di cancel” command being treated as a new task. Local cancellation recognizes di cancel/dicancel, cancel/cancelled/canceled, batal/batalkan/dibatalkan/dibatalin and resolves the existing item by title, date and optional time. Existing class cancellation remains separate.
- Cancellation always stays in the existing preview for Confirm, including when Enter is pressed. The preview adds explanatory text; ticket styling is retained. Unknown, ambiguous, date-mismatched or stale targets report a problem and never insert a replacement task.
- Dated recurring events cancel just that occurrence while preserving earlier/later dates. Recurring tasks skip just the pending date. Changes use the existing compare-and-swap transaction and three-second Undo. Cancellation metadata is local-only and is not accepted from AI JSON.
- Added end-to-end confirmation/Undo, same-title date resolution, missing/ambiguous/stale targets, repeated event and repeated task regressions. Final verification: all 901 Flutter tests passed; Flutter analyze reported no issues. This run also covers the notification toggle/Android bridge, currency picker and separate Overdue section.

## Notification switch, currency and overdue sections (2026-12-02)

- Settings > Reminders now has a persistent notification master switch. Enabling checks native permission and requests it if needed; denial keeps the switch off and explains the phone-settings route. Disabling applies an empty plan, cancelling pending reminders. Permission and the in-app preference are both reflected in the switch.
- Onboarding already invokes the native permission API. Setup/backup restore now replans explicitly after that request; restoring a disabled notification preference does not request permission. Production Android scheduling checks permission before installing alarms. POST_NOTIFICATIONS, boot rescheduling receivers and the notification icon remain configured.
- Removed the Currency Other text field from the shared picker; MYR, IDR, SGD, USD and CNY remain. Existing stored currency values are preserved.
- Today separates Overdue above Due soon, using the existing ticket visuals and title style. Empty sections stay hidden. Tasks with deadlines earlier today also belong in Overdue rather than Unscheduled today.
- Automated coverage includes permission grant/denial, switch cancellation/re-enable, planner off, JSON compatibility, populated deadline sections and both ticket themes. The three production scheduler Android-bridge tests and all 14 Today screen tests passed. Android debug APK compilation passed before the subsequent cancellation-parser change. Device delivery remains to be verified on a physical phone.

## Optional Got it suggestions (2026-12-02)

- Added the Got it suggestions switch under Settings > Reminders. Enabled by default, it controls meal/rest suggestions on Today; task suggestions and existing events are retained.
- The preference persists in settings JSON and backup/restore. Older settings/backups default to enabled. No database schema change is needed.
- Verification: 34 focused settings/suggestion/entity/backup tests passed, including switching meal/rest suggestions off and on while retaining tasks. Flutter analyze reported no issues.

## Approved designs implemented (2026-12-02)

- Applied the approved Calendar week grid, Wishlist compact tickets, Notes ticket editor/list, grouped Settings tickets and AI & Voice language/privacy styling. Other pages retain their existing design.
- Calendar keeps centred Week/Month + All days controls and the upper-right Today action. Conflicts use full-width vertically stacked cards and one shared expanded hour axis, including matching grid lines, now-line and empty-slot picking. The per-day page is unchanged.
- Wishlist uses compact type/icon stubs, outlined Plan it and Bought actions, and a single-line Bought/check layout. Existing favourite, planning, purchase, Undo and delete behaviour remains available.
- Notes keeps editable title, optional tags, Markdown preview, perforations and Save. List cards have dates/snippets/tags without a boxed NOTE stamp. Home saves valid edits before returning to Today.
- Settings groups existing controls into Your space, Your day, Reminders and Tools & data. AI & Voice uses Auto/Indonesian/English, explanatory language hints, vertically centred icons and a clearly outlined Terms & privacy link.
- Fixed meal/rest Got it: create a timed event and acceptance feedback in one database transaction. Repeated acceptance reuses its stable event identity; feedback failure rolls back the event. Lunch acceptance is tested through the actual button.
- Rendered the changed Flutter screens at 390px using the bundled fonts and inspected them. Final verification: all 889 Flutter tests passed, Flutter analyze reported no issues, and git diff --check passed. Coverage includes Calendar/text scale, Notes/Home saving, Wishlist purchase/Undo/planning, Settings/AI/voice navigation, actual Got it acceptance and SQLite meal/rest rollback. Native phone-only checks keep their earlier status.

## Manual review follow-up 26–43 (2026-12-02)

- Fixed explicit date edits for scheduled tasks so their deadlines change as well as their work dates. Added optional expense time selection; omitting it retains the current time for new entries and the old time for edited entries.
- Smart input recognizes explicit update commands (diundur / undur / dipindah / pindah / reschedule / postpone / diganti / ubah). A uniquely matched task/event is updated via compare-and-swap, with no duplicate item. Missing/ambiguous/stale targets are rejected. Class changes create/update one occurrence exception; subsequent changes and cancellation of a moved occurrence are covered. Course names/codes must resolve to an existing timetable course and occurrence. Unknown class cancellation now remains a cancellation preview requiring a course, never an ordinary task.
- Added explicit Today buttons to Notes, Wishlist, Timetable, My Rules, Settings and AI & Voice. Search toolbar Back follows its Today/Tasks entry point. Wishlist suggestions are disabled in the app provider; wishes stay available for explicit planning. Wishlist deletion requires confirmation through both editor and swipe paths.
- Bible mode no longer silently becomes a quote when NLT is unavailable: it uses a clearly credited public-domain WEB verse offline. Cached quote fallbacks in Bible mode are replaced. Notifications permission row and Allow action invoke the native request and replan reminders after it.
- Close-the-day logic reviewed and tested with simulated time: hidden before 18:00; evening review, unfinished-task moves, tomorrow content and notification entry paths pass. Actual Android permission dialogs and delivery still require the user's phone.
- Design approval pending: Calendar overlapping entries stacked vertically, editable Notes title above optional tags, Wishlist tickets, grouped Settings and compact AI & Voice language/privacy sections. These appear only in the separate review visual; their application layouts have not been replaced.
- Verification: the complete Flutter run passed 881 tests. After final changes, focused navigation/settings/command regression passed 18 tests and command/parser regression passed 13 tests. Analyzer is clean. Manual passes reported for 27, 30, 34–36, 38 and 43; 29/40/42 and native notification delivery await phone testing. Backup export and file selection for import were reported working; full restore should still be checked on-device.

## Approved digital Stempel time picker (2026-12-02)

- Replaced every Material clock picker with the approved compact Stempel frame and digital keypad. Shared time tiles/fields cover item editors, timetable/session editors, onboarding, Settings and briefing times; smart-input preview uses Start time / End time steps. Wishlist planning keeps its explicit No set time choice, contextual help and separate system-back cancellation.
- Hour entry advances to minutes after two digits. A partially typed minute stays visible as `3_`; the selected field tilts with a short transition. Reduced-motion preferences disable transitions. Partial/invalid values are blocked, overnight ranges retain the next-day offset, and the scrollable body keeps confirmation available on small screens.
- User reported manual tests 19, 20, 21, 22 and 24 passed. Test 25's Today contents were confirmed; test 23 and tests 26–43 remain to be reported. The newly applied time picker still needs user acceptance testing.
- Verification: both 33-case focused runs passed (picker/input/Wishlist and picker/onboarding/Settings/timetable). Full analysis and the final targeted analysis are clean; source search finds no remaining Material time-picker calls.

## Manual tests 19–25 and editor navigation (2026-12-02)

- Test 19: natural-language overnight event ranges retain the next-day end through preview, saving and title edits. Preview time uses a compact (+1) marker for a next-day end. Numeric end offsets survive ParseResult JSON without an invalid 26:00 clock string.
- Switching main tabs dismisses the outgoing branch's modal editors instead of retaining them offstage. Unsaved changes are discarded; saved data and Tasks filters are retained.
- User acceptance: test 20 keeps Place when explicitly supplied; tests 22 (long title) and 24 (date pickers) passed. Tests 21, 23 and 25 need user verification after clarification: ticket perforations/stamp layout; editing preview fields before Save; correct Today contents and no empty Unscheduled today heading.
- Automated verification: 249 parser/input/navigation tests passed, including overnight save/title edit and dismissal of all four generic item-editor types on a tab switch. Flutter analyze is clean.

## Recurring-event deletion scopes (2026-12-02)

- Reused the existing repeating-task delete dialog for recurring events, with an event-specific localized title and unchanged ticket layout.
- Editor and long-press deletion retain the selected occurrence date while loading the stored series. This occurrence splits around that date; This and following retains only earlier occurrences. Splits preserve repeat phase, end bounds and overnight duration without a database migration.
- All affected records use the existing compare-and-swap transaction and Undo; stale changes cannot overwrite later edits. Per-occurrence event editing remains a future enhancement.
- Verification passed the 27-case editor/deletion/Inbox run and the 56-case recurrence/SQLite/timeline/reminder/calendar run. Flutter analyze reported no issues.

## Manual-test corrections through test 18 (2026-12-02)

- Reproduced the reported `descember` end-date failure. Recurrence end dates now accept that December spelling variant, preserve trailing tags, and block an unrecognized end date from being reinterpreted as a time or an unbounded rule. Repeat summaries show Last date, and preview Repeat text wraps so the limit stays visible.
- Exposed the existing red Delete stamp for every saved item in the generic editor and in the Wishlist editor. Dedicated Notes retains its existing trash/confirmation flow. Added delete/Undo regressions for task, recurring event, generic note, and Wishlist, plus dedicated note deletion coverage.
- Changed only the suggestion-card header to dark blue with white lead text and navigation arrow. Other theme colours and layouts remain unchanged.
- Verification passed 64 related parser/editor/Notes/Wishlist/suggestion/accessibility/text-scale tests and the final 20-case input/editor run, including the two additional end-date UI cases. Static analysis is clean. Existing records that were saved without an end date require an explicit Last date correction; the original wording cannot safely be inferred from stored titles.

## Three-second feedback lifetime (2026-12-02)

- Audited all snackbar construction sites and routed them through `selaSnackBar`: duration is three seconds and persistence is disabled, including messages with Undo. This covers saved input, Done/next occurrence, deletion, purchases, Money, notes, suggestions, timetable imports, backup and error feedback. Contents, actions, and the existing theme are unchanged.
- Added clock-driven tests for Saved task, Deleted/Undo, Done/next/Undo, and using Undo before timeout. Updated the deletion regression to the shorter lifetime.
- All 87 related feedback and feature tests passed; Flutter analyze reported no issues. Hot restart clears any previously instantiated persistent snackbar from the running debug session.

## Approved smart-input ticket (2026-12-02)

- Applied the approved perforated preview: flat outline, compact title on the left, tilted red type stamp on the right, and notched perforations beneath the navy header and above Edit/Save. Field dividers are dashed. Existing controls, parsing, saving and the task Place condition are retained.
- Notches paint after their section backgrounds so the adjoining header/footer fills cannot cover them. Long titles wrap without ellipsis; type labels are width-bounded and can wrap. Added a 320px / text-scale 1.3 regression for full-title display and title editing.
- Verification passed the 32 input/accessibility/text-scale cases and the updated 14-case smart-input suite (including the additional long-title case). Static analysis of the changed widgets is clean. Existing APK artifacts predate this change.

## Smart-input recurrence (2026-12-02)

- Local capture recognizes complete tiap/setiap/every phrases, daily/weekday/weekly/monthly schedules, multiple weekdays, intervals 1–12, monthly dates, and until/sampai/hingga end dates. Recognized phrases leave the title; unsupported recurrence wording is blocked from silently saving as a one-off item.
- Repeat metadata survives parse results, JSON, preview corrections, Edit → Save, and local persistence. Existing preview fields and Repeat editor components are reused; the established design is retained. Parsed task deadline times survive direct save and Edit.
- Recurring events are materialized only for requested timeline/briefing/reminder windows, sharing the stored series id. Editing a displayed occurrence loads its stored series. Event edits/deletion apply to the series; per-occurrence event exceptions are not implemented. Task completion history and occurrence/series deletion retain their existing behaviour.
- Added parser, monthly rollover, unsupported-input, event timeline/reminder and preview-to-editor regressions.
- Verification: the full run passed 828 tests and exposed one task-to-event conversion regression. That regression was fixed by retaining the existing type-change reset behaviour. Subsequent focused runs passed all 21 input/Inbox tests and all 32 parser/reminder/draft tests, including the new cases. Analyzer is clean. Native notification delivery still uses the project's existing device-verification status.

## Due soon ticket redesign (2026-12-02)

- Follow-up: reduced the minimum ticket height from 112 to 80, date-stub width from 76 to 60, day digits from 40 to 28, title from 23 to 20, and inner spacing. Long titles and enlarged text can still grow the ticket naturally.

- Applied the approved ticket preview with the date on the left and title on the right, using Sela's bundled Barlow Condensed/Barlow fonts. Replaced horizontal deadline chips with full-width stacked tickets, solid outlines, dashed perforations, and semicircular cuts. Overdue status uses danger colours and a localized day count.
- Extended the shared ticket shape with opt-in side cuts and a solid border; existing ticket defaults are unchanged. Editor taps and long-press actions are retained.
- Added shape geometry and narrow-screen/large-text regressions with long titles in both themes. Natural-language recurrence parsing remains unimplemented; this change covers only the approved visual.
- All 56 ticket, Today, Calendar, text-scale, accessibility, and journey tests passed. Flutter analyze reported no issues. Existing APK artifacts predate this source change.

## Four tabs and red delete stamp (2026-12-01)

- Main tabs now follow Today → Tasks → Calendar → Money. Tasks contains the existing Inbox filters and actions. Notes and Wishlist moved to the Today mascot menu; the duplicate Inbox menu entry was removed. Secondary pages retain their legacy URLs and Back navigation, and old Inbox URLs redirect to Tasks with their filter.
- The task editor uses the approved red outline stamp beside Cancel/Save, with a perforated footer separator. Delete/Undo behaviour is retained; actions wrap on narrow screens.
- Updated navigation/accessibility coverage for the four tabs and menu pages, and added regressions for legacy links, retained task filters, and editor deletion with Undo at 320px / text scale 1.3.
- Final focused run passed all 55 shell, Inbox, input, Notes, Wishlist, accessibility, and Money tests. Flutter analyze reported no issues. The wider run also passed the unaffected Today/calendar/settings/schedule/briefing/journey/text-scale checks; its narrow-editor overflow was corrected and covered by the final run. Earlier APK artifacts predate this change.

## Shared Stempel date picker (2026-12-01)

- Applied the approved compact layout with the filled ticket-style date selection and year in the month-navigation row. All seven date-picker call sites use one shared dialog: item deadline, work date, end date, repeat end date, smart-input preview, wishlist planning, and shared date tiles for schedule/settings/onboarding/money flows.
- Preserved date bounds, selectable weekdays, cancellation, and localized manual-date validation. Added Today and direct month/year selection. The footer remains visible on short screens; the calendar area can scroll.
- Added regressions for restricted dates, month/year boundaries, manual input validation, confirmation/cancellation, and labelled touch targets on a 320px screen at text scale 1.3.
- Verification passed 105 picker and affected-flow tests plus 11 Money/text-scale tests. Flutter analyze reported no issues. Existing APK artifacts predate this source change.

## Approved compact quote and mascot menu (2026-12-01)

- Applied the approved compact-header preview: greeting beside toolbar controls, mascot as the menu trigger with no hamburger, and Search only in the toolbar. Menu rows have icons and chevrons for Inbox, Timetable, My Rules, and Settings.
- Quote padding is now 12px horizontally, 10px above and 1px below, with a 4px credit gap. The ZenQuotes link retains its accessible tap target.
- Updated the existing toolbar regression to reflect the shared mascot/menu target. All 44 Today, Inbox/search, shell, and accessibility tests passed; Flutter analyze reported no issues. Earlier APK artifacts predate this source change.

## Approved quote frame and aligned header (2026-12-01)

- User selected Bingkai stempel from the quote previews and requested alignment of menu, search, night action, and Sela. Added the ink-outline frame with its inset quote icon, italic reading text, and a wrapping credit row.
- Header actions and a stationary mascot share one centred toolbar. Greeting/date/week use the full width beneath the toolbar. The evening action retains its existing behaviour.
- Added regression assertions for toolbar centres/order and quote frame. All 43 Today, text-scale, accessibility, and shell tests passed. Flutter analyze reported no issues. Prior APK artifacts predate this UI change.

## Quote width and emulator ANR diagnosis (2026-12-01)

- Moved InspirationLine below the Today header row so quotes use the page width, independent of menu/search/evening controls. Added a 360px evening-layout regression for width and vertical position.
- Verified all 18 Today-header, text-scale, and accessibility tests. Flutter analyze reported no issues. This layout correction is in source; prior APK artifacts predate it.
- Emulator event log recorded System UI ANR at 20:40:58 in KeyguardService, along with several other Android-service ANRs. The Sela process started at 20:44:37. These recorded boot-time ANRs predate Sela startup. CPU/memory pressure and graphics costs were observed afterward; the underlying emulator fault remains unresolved. No emulator configuration or device data was changed in this diagnosis.

## Firebase removal and future sync (2026-12-01)

- User confirmed website APK distribution, local planning data, and optional AI with user-supplied keys. Removed Firebase initialization, its placeholder configuration, Firebase Gemini service, and Firebase dependencies. The provider now selects BYOK text AI or DisabledAiService.
- Removed the obsolete Firebase setup guide and updated README, architecture, generic AI comments, and test imports. Gemini remains available through its direct API and the user's key.
- Pub resolution removed all 11 Firebase-related direct/transitive packages. Cross-device synchronization is documented in IMPROVEMENTS as a future enhancement, with Firebase as a possible backend to evaluate when that feature is designed.
- Flutter analyze reported no issues, all 808 Flutter tests passed, and the Android release APK built successfully (70.7 MB) after removing the native Firebase plugins. The APK still requires owner release signing for distribution.

## Today empty-state correction (2026-12-01)

- User reported an empty Unscheduled today heading beneath the welcome state. The collection shortcut had rendered its heading unconditionally. It now renders that heading only for unfinished tasks due today without a work time. An empty collection hides its shortcuts; undated tasks retain their No date shortcut. Inbox is always reachable through the Today menu.
- Added regressions for empty Today, undated-only work, and hiding the heading after moving the final due-today task to tomorrow.
- Verified the Today, Inbox, and accessibility suites. Flutter analyze reported no issues. This correction is in source; the earlier APK artifacts predate it.

## Current delivery — Notes, purchases, task allocation, and verification (2026-12-01)

- Steps 7–9 are implemented. Notes is the fifth tab. A Today menu opens Inbox, Search, Timetable, My Rules, and Settings. The legacy `/more` root and note-editor URLs keep working, and notification taps still select Today.
- Bought removes the wish immediately and logs a shopping expense when priced. Purchase and Undo use the existing database transaction runner and conditional item changes. Stale wishes/edited expenses are protected, duplicate pending taps are ignored, and receipt timestamps match SQLite millisecond precision. Old bought flags remain available in backups.
- Task-estimate controls and preview fields are removed. Local/AI parsing and saving ignore task estimates. Task allocation is 30 minutes or a longer My Rules minimum. Explicit start/end times and wishlist activity durations remain supported. Legacy estimate columns/backup fields still round-trip.
- Automated verification passed all 806 Flutter tests and 3 offline backend tests. Flutter analyze reported no issues. Five accessibility tests cover labelled 44px targets on the main tabs at 360px / text scale 1.3, including Today preview. Existing populated text-scale and calendar-semantics tests also pass.
- Android release and x64 debug builds succeeded. Release output is `build/app/outputs/flutter-apk/app-release.apk` (75,166,442 bytes). Signing configuration is absent and apksigner reports the release APK as unsigned. The debug APK is signed for development and installed successfully as an update on the Pixel 7 / Android 13 emulator.
- The latest debug APK rendered Today with the new menu and Notes tab. Emulator System UI stalled during the first launch and again during further native navigation checks. The headless test emulator was closed after this limitation was recorded. These timings cannot establish N5. Physical-device cold start, full TalkBack review, native navigation recovery, real microphone/notification delivery, and live provider requests remain open.
- Build environment recovery uses a build-local truststore containing the JBR default certificates and already-trusted Windows roots. The installed JBR cannot load the Windows-ROOT keystore directly. The temporary helper and truststore live under ignored `build/`; process-specific Java options select the local store. Reference for Windows root keystores — [Oracle provider documentation](https://docs.oracle.com/en/java/javase/26/security/oracle-providers.html).
- Asking AI status remains a future enhancement. The Android release checklist is in SPEC.

## Current delivery — requirements and atomic import (2026-12-01)

- User requested steps 1 and 2 first. SPEC now documents 19 functional requirements, 7 nonfunctional requirements, acceptance criteria, known corrective work, approved feature changes, and future enhancements. README includes portfolio-ready project context, functional requirements, engineering work, stack, and an updated feature inventory.
- Confirmed XMUM imports activate the selected semester, read existing courses, delete affected sessions/exceptions, and write imported courses/sessions in one existing database transaction. Rollback restores all schedule tables after a write failure. Successful imports preserve other courses' sessions and sessions/changes in other semesters.
- Import storage failures show a localized retry message through the normal preview/confirmation flow.
- Added five SQLite regression cases for course-update/second-session failure, retry, repeated import, unrelated-data preservation, failed semester activation, and concurrent imports. Added a widget regression for an import failure followed by a successful retry.
- Verification — 28 targeted import/timetable/onboarding/parser tests passed. The subsequent steps 1–6 verification passed all 795 Flutter tests and flutter analyze reported no issues.
- Next approved feature work follows SPEC C1–C3. Device performance, native services, live provider requests, and the complete accessibility audit remain verification targets.
- Asking AI status is recorded in `docs/IMPROVEMENTS.md` as a future enhancement.

## Steps 3–6 — editor, Repeat, suggestions, and reminders (2026-12-01)

- User extended this delivery through step 6. Parsed course/location now travel through the manual editor. End times retain calendar-day offsets, with an End date field for editing cross-day activities.
- Enabling Repeat honours the date most recently selected in the editor while preserving the existing distinction between scheduled work date and repeat due date.
- Put it here uses conditional item changes and the existing database transaction runner to commit item scheduling and accepted feedback together. Stale suggestions and failed writes show a retry message.
- Reminder replans run through a recoverable queue and read the latest inputs when their turn starts. Platform scheduling failures propagate to the coordinator and release the queue for subsequent requests.
- Added editor/Repeat/widget regressions, SQLite suggestion rollback/stale-write tests, and a blocked/failing scheduler test for serialization and recovery.
- Verified — all 795 Flutter tests passed, including SQLite rollback and widget regressions. Flutter analyze reported no issues. Notes navigation, Bought replacement, and estimate removal remain the next approved feature changes. Android-device, native-service, and live-provider checks remain open.

## Latest — HTTPS-only release policy (2026-11-17)
- User approved HTTPS for the distributed APK, with local HTTP reserved for development. Release **and profile** reject all HTTP AI endpoints, including loopback/LAN and previously saved addresses. Debug retains the restricted local-development rules; keys over HTTP remain loopback-only.
- Shared pure-Dart validator uses the same compile-time build flags as Flutter kDebugMode. Settings, engine readiness and GET/POST/audio upload use the same rule. An optional restriction cannot enable HTTP in release/profile. Legacy verse-source configuration is also checked; quotes use their fixed HTTPS address.
- LocalAI HTTP presets appear only in debug. English/Indonesian errors and Terms updated; localizations regenerated. Tests added for policy, saved-engine readiness, presets, and rejection before any connection/data send.
- Checked: changed Dart formatting, gen-l10n and diff whitespace. Analyze, Flutter tests and APK/device checks remain unrun under manual-session rules. Details: `docs/build-log/https-release-2026-11-17.md`.
- Distribution clarification: Sela APK will be downloaded from GitHub. Vercel is for the user's separate portfolio; the old verse proxy is optional code, not a required Sela deployment. Its rate-limit work applies only if that endpoint is deployed later. Database encryption remains deferred by the user's decision.

## Current — implemented locally, awaiting user validation (2026-11-17)
- User explicitly resumed work after the five-hour-limit pause. Inbox / Repeat / Search are implemented using the approved Stempel design and current five tabs. No commit or deployment.
- Inbox filters/groups, local global search, recurrence editor/history/delete scopes and stale-safe atomic Undo are connected to the UI. Schema v4 and localizations are generated. The resumed pass preserves a scheduled work date distinct from the repeat deadline, including disabling repeat/changing type; undated tasks can start repeating today.
- Security source review and fixes are documented in `docs/SECURITY.md`, including backup rollback/validation/AI consent, key cleanup, redirect/body limits, Markdown privacy, voice cleanup, imported Wishlist links and signing/proxy configuration.
- Secret inventory: 577 nonignored file entries / 1,028 HEAD-reachable blobs visited; zero detected pattern candidates. OSV: 164 hosted Dart dependencies queried; zero known advisories returned. Both scans have explicit limits in the report.
- Checked: build_runner, gen-l10n, changed-Dart formatting, native XML syntax, diff whitespace; 3 offline Vercel tests passed. Added regression tests for features, HTTP, imports/rollback, keys, Markdown, recorder and unsafe links.
- **Flutter analyze/test, native builds, device UI/microphone and live provider/Vercel checks remain unrun.** The user runs analyze/test per manual-session rules. DB tests are not excluded by default. Do not treat this checkpoint as release-ready.
- Full current checklist and the earlier paused snapshot: `docs/build-log/inbox-repeat-search-security-2026-11-17.md`.

## Design proposal — Inbox, repeating tasks and search (2026-11-17)
- User authorized these additions and requested a design review first, preserving the existing Stempel reference.
- Proposal: `docs/design/inbox-repeat-search.md`; interactive preview in the chat. Uses the existing fonts, palette, task rows, tickets and five-tab navigation. No Flutter app changes in this design session.
- Checked at the design stage: fragment size/embedded fonts, static IDs and JavaScript syntax. Browser visual/interaction checks were unavailable. The user subsequently approved implementation; current status is above.

## Latest checkpoint — 2026-11-17
- Current branch: `design/d-21st`. Design D was committed as `fe88e09`; text BYOK and the AI & Voice settings were committed as `90825ba` on 2026-11-16. The older "nothing committed" statements below describe previous checkpoints.
- Voice stages 3–4 and stage 5 are written locally, not committed and not verified on a phone or with real provider keys.
- Stage 5: number words in English / Indonesian / Malay normalize only in time, duration and money contexts. Examples: `jam tujuh`, `setengah delapan pagi`, `jam tujuh tiga puluh`, `dua puluh lima ribu`, `eight point five ringgit`. Titles, note bodies and source spans retain the original words; links and tags are protected.
- Added Terms & privacy under Settings → About and AI & Voice, covering local storage, text context, phone speech, cloud recordings, draft-key tests and quota estimates.
- Voice engines now have Test: record at most 5 seconds using the draft or stored key, show the transcript/error, and save neither a key nor a planning item. Custom voice requires an address with a host and a model.
- Voice cancellation discards unsent clips when a recorder closes, Today becomes inactive, or the app is paused. Late transcripts are ignored. Temporary-file cleanup also runs after cancellation/read errors. Phone recognizer status callbacks remain valid after the first listening session.
- Added parser, cloud cancellation, settings Test and privacy-page tests, plus a regression for leaving Today while recording. They have NOT been run.
- Checked: `dart format`, `flutter gen-l10n`, `git diff --check`, and source review (including the installed speech plugin's one-time initialize callbacks). No `flutter analyze`, `flutter test`, build, device run or real API requests in this session, following the manual-session rules.
- Next: user runs `flutter analyze` and `flutter test`; then check mic permission, repeated phone recognition, cloud Test, quota fallback, and cancellation on a phone. The November 3 result (642 tests passing) predates these changes.
- Details: `docs/build-log/voice-stage5-2026-11-17.md`.

## Earlier checkpoints
- Design D (`design/d-21st`), 2026-11-06: the "Stempel" restyle covers the shell, Today, Day, Calendar
  (week and month), Money, Wishlist, More, Timetable, Notes, Rules, Settings sections, Onboarding tiles,
  Close the day and the input bar, in light and dark mode. Presentation only; no route or domain logic
  changed. New: `lib/core/widgets/stempel.dart`, `lib/features/today/day_changes.dart`, the
  `todayChanges` string, two test files.
  - Checked: read-through review of every changed file (imports, constructors, test keys and exact
    texts, dark-mode contrast). `flutter pub get` and `flutter gen-l10n` ran.
  - Not checked: `flutter analyze` and `flutter test` were not run (the user runs them). The new tests
    are unproven. 360 dp at text scale 1.3 was reasoned about, not run. Not tried on a phone.
  - Nothing committed.
- Confirmed by the user on 2026-11-03: analyze found no issues and all 642 tests pass. The app hasn't been checked on a phone. Nothing from this pass is committed.
- Details: `docs/build-log/coding-pass-2026-11-03.md`.

## Earlier next steps (2026-11-17)
0. Design D: run `flutter analyze` and `flutter test`, then look at Today, Calendar and Money on a
   phone in light and dark mode. Commit when they pass.
1. Try the app on a phone: keyboard, mascot moods, income, the daily line.
2. Commit a checkpoint before the redesign (the user's call).
3. Deploy `vercel/` and add `NLT_API_KEY` there.
4. After deploying:
   - Generate the bundled verses: `dart run tool/generate_nlt_verses.dart https://…/api/verse`, and read the printed text.
   - Check the cache: call one verse twice with `curl -I`, and look for `x-vercel-cache: HIT` on the second call.
   - Decide whether rate limiting is needed (`docs/SECURITY.md`).
5. Redesign the remaining pages in a Sonnet session: `/review-animations`, a new `DESIGN.md`, the launcher icon.

## Workflow files
- Rules: `CLAUDE.md`
- Decisions: `docs/DECISIONS.md`
- Repeated mistakes: `docs/COMMON-MISTAKES.md`
- Security: `docs/SECURITY.md`
- Later ideas: `docs/IMPROVEMENTS.md`

## Next (decided 2026-11-06, design/d-21st, not built yet)
- Nav: Notes tab at the far right instead of More; Today gets a three-line menu (Timetable, My Rules, Settings).
- Wishlist Bought: delete immediately + Undo, expense logged when there is a price; drop the confirm dialog and Bought section.
- Remove estimates (suggestion engine, `estimateMinutes` use, preview "Takes" field).
- Open questions: Unscheduled = undated to-dos?; delete-by-typing yes/no.
- Not now: Calendar Day mode, collapsed empty hours row. Do not merge 119eb54.

## BYOK (bring your own key) — 2026-11-16
- Stage 1 done (not verified on a phone): key store, provider choice in settings, AI & Voice screen with pickers and key/custom sheets.
- Stages 3–5 are now written; see the 2026-11-17 checkpoint above for verification status.
- Stage 2 done (not verified with real keys): text AI calls for Gemini, OpenAI, OpenRouter, Claude and custom; Test button; KEY INVALID / USED UP; requests-today count (in memory).
- Stage 3 done (not verified on a phone): mic button, phone speech, listening state, voice language setting.
- Stage 4 written, NOT verified: analyze and tests were not run after the last edits (user runs them). One test to watch: `test/features/input/cloud_voice_test.dart` "a used-up quota" failed before the retry message moved from a snackbar to the field hint.
- Stage 5 and the voice Test button were added on 2026-11-17; verification is still pending.
- To verify by hand: add a real key, tap Test, then type a line Sela does not understand.
