# Sela — Requirements and feature specification

Updated 2026-12-01.

## Product overview

Sela is a personal planning assistant for university students. It combines tasks, notes,
class schedules, calendar views, and light money tracking in one Flutter application.
Students capture plans through a single input field and review their day through Today.

The primary actor is the student using the app on their own device. The primary platform
is Android. Core planning data is stored locally in SQLite. Text AI and cloud voice are
optional services configured by the student.

The interface currently uses English. Text input recognizes English, Indonesian, and Malay.
The visual reference is the Stempel design in [DESIGN.md](DESIGN.md).
Product decisions are recorded in [DECISIONS.md](DECISIONS.md).

## Core data concepts

| Concept | Meaning |
|---|---|
| Task | Work to complete, with optional deadline, independent work sessions, tags, and repeat rule |
| Event | An activity with a scheduled start and optional end, location, and course |
| Note | A title, Markdown body, and tags |
| Wishlist item | A thing or activity to consider later, with optional price, link, and favourite flag |
| Money entry | An expense or income amount in integer minor units, currency, date, and optional note |
| Semester | Week-one Monday, teaching-week count, break weeks, and active status |
| Course and session | Course details and a recurring weekly class within a semester |
| Class exception | A cancellation, reschedule, room change, or additional class occurrence |
| Free slot | Available time inside the student's active hours after busy blocks are merged |
| Suggestion feedback | Acceptance, Later, or Dismiss for a proposed activity and free slot |

## Functional requirements

The acceptance criteria below define the required behaviour. Follow-up references identify
known work recorded in the delivery plan.

| ID | Requirement and current feature | Acceptance criteria | Verification / follow-up |
|---|---|---|---|
| F1 | Onboarding and preferences | The student can enter their name, select Mon–Sun study days, active hours, semester, briefing times, and currency. Completing onboarding opens Today. Preferences can be edited later. | Onboarding and settings widget tests |
| F2 | Today dashboard | Show the current date, academic week, classes, events, scheduled tasks, free slots, separate Overdue and Due soon sections (hidden when empty), and tasks due today without a work time. Tasks already past their deadline appear in Overdue, including earlier times today. Completed tasks can be checked, and unfinished tasks can move to tomorrow. The current-time marker remains above an ongoing timeline row until its end time, then moves below it. | Today and timeline tests |
| F3 | Calendar | Provide custom Week and Month views, week/month navigation, active-day filtering, deadline markers, and day details. In Week view, overlapping entries stack vertically within their day column using a shared expanded time axis. Keep the Week/Month and All days controls centred and Today at the upper right; the day-detail layout is retained. | Calendar, month-grid, and overlap-layout tests |
| F4 | Semester and class schedule | Calculate teaching weeks while skipping breaks. Apply cancellation, move, room change, and replacement to the relevant occurrence. Show the original moved class and the destination occurrence consistently. | Recurrence and occurrence-action tests |
| F5 | XMUM timetable import | Preview parsed classes before confirmation. Interpret rowspans, weekdays, times, venues, electives, and teaching-week ranges. Reuse courses by code and replace their sessions only in the selected semester. Commit semester activation, course updates, session replacement, and associated exception deletion atomically. A failed import restores all schedule tables, reports an error, and supports retry. Repeated/concurrent imports produce one complete set of sessions. | Parser fixture, SQLite rollback/concurrency tests, and timetable UI tests |
| F6 | Smart text capture | Parse tasks, events, notes, wishlist items, money entries, class cancellations, and replacement classes. Recognize dates, times, locations, course names/codes, tags, and spoken-number phrases. Show an editable preview while typing. Support deadline/due/tenggat instructions with or without a comma; a comma before recognized instructions separates the literal title. Explicit task times are deadline times and must appear in preview without creating a scheduled work session. Explicit submit may save a high-confidence result directly; uncertain results remain available for review. Local cancel/batal commands resolve an existing task/event by title and date, always require confirmation, and support Undo. Missing, ambiguous or stale matches never create a new task. Cancelling a dated repeating event removes only that occurrence; cancelling a repeating task advances only its pending occurrence. Save the confirmed result into the appropriate repository. | Parser and input tests. R1 implements metadata preservation through Edit |
| F7 | Free-time suggestions | Find usable gaps of at least 15 minutes. Rank unfinished tasks using available time, deadlines, and My Rules. Wishlist activities are never suggested automatically; users plan them explicitly. Put it here schedules the selected activity. Got it on a meal/rest suggestion creates a timed event and acceptance feedback atomically, without duplicating the same meal/date even if the free slot changes or acceptance is concurrent. A scheduled Got it Lunch suppresses further Lunch suggestions on that date; Dinner is independent. Settings provides a persistent Got it suggestions toggle (on by default) to hide meal/rest suggestions while retaining task suggestions and already scheduled events; Later skips its slot; Dismiss hides it for the day. Tasks use a 30-minute allocation or a longer My Rules minimum. Wishlist durations remain available for explicit planning. | Suggestion tests. R3 implements atomic acceptance. C3 removes task estimates while retaining legacy backup fields |
| F8 | My Rules | Save Markdown preferences and recognize minimum work blocks, meal thresholds, and quiet hours. Display understood and unrecognized lines. Apply extracted rules to suggestions and include unrecognized lines in optional AI context. | Rule-extractor and rules-screen tests |
| F9 | Briefings and reminders | Compose morning and tomorrow summaries. Plan seven days of local briefings and class/task/event reminders. Provide a persistent notification master switch. Ask for native permission during setup and when enabling without permission; denied permission leaves the switch off. Turning off clears scheduled reminders; turning on replans them. Honour class exceptions, replan after changes and app resume, and route notification taps to Today or Close the day. | Planner/provider tests. R4 implements serialized replanning. Device delivery remains a verification item |
| F10 | Close the day | Show today's checklist, complete tasks, move unfinished tasks to tomorrow, add spending, and review tomorrow's schedule. | Close-day engine and sheet tests |
| F11 | Money tracking | Add, edit, and delete expenses and income. Group entries by date, show spending totals for today/week/month and monthly income, and summarize spending by category in the selected main currency. Currency selection offers MYR, IDR, SGD, USD and CNY without custom Other entry; legacy stored currencies remain readable. | Money-summary and Money-screen tests |
| F12 | Wishlist | Store things and activities, prices, links, and favourites. Bought removes a thing immediately and creates a shopping expense when priced. Undo restores the wish and removes its expense in one transaction, with stale-data protection. Promote activities into dated tasks/events. | Wishlist and promotion tests. C2 implements atomic purchase and Undo |
| F13 | Notes | Create, edit, delete, and preview Markdown notes. Derive a title from the body when needed, manage tags, and search locally. Saving errors keep the editor available for retry. | Notes and Markdown tests. C1 provides Tasks as the second tab and Notes through the Today mascot menu |
| F14 | Settings and data recovery | Edit preferences and theme, configure AI/voice, display Terms and licences, export/import JSON, and reset data. Validate a backup before writes. Restore/reset database tables transactionally and preserve device AI destination consent during restore. Store AI keys through secure storage. | Repository, backup, key-reset, and settings tests |
| F15 | Tasks tab / Inbox | Provide Open, No date, Upcoming, Overdue, and Done filters. Group tasks without duplicate rows. Support edit, completion, reopening, deletion, and Undo. | Inbox query and widget tests |
| F16 | Repeating tasks | Support Daily, Weekdays, Weekly, and Monthly rules, intervals, and optional end date. Completion records history and advances one occurrence. Monthly rules retain their original day across shorter months. Offer occurrence/series deletion and atomic Undo. | Repeat engine and Inbox tests. R2 implements edited first-date handling |
| F17 | Global search | Search local titles, bodies, tags, locations, and course names/codes using literal terms. Filter tasks/events/notes and retain the query/filter when returning from an editor. | Search engine and widget tests |
| F18 | Optional AI and voice | Configure supported text/voice providers, custom endpoints, keys, models, and recognition language. Test a chosen engine. Use local parsing after text-AI failure. Provide phone speech and cloud transcription with permission, cancellation, timeout, quota/error status, and phone fallback. Review captured words before saving. | Mocked transport, recorder, voice, and settings tests. Real provider/device validation remains open |
| F19 | Daily inspiration | Offer quote, Bible verse, mixed, and off modes. Prefer NLT when available and use a credited public-domain WEB verse as the offline Bible fallback. Keep a selected line for its date/mode, cache future content, and use available local content offline. | Inspiration-engine tests and optional proxy tests |

## Task deadlines and work sessions

- Task date/time are an optional deadline; an unspecified deadline time means 23:59. The task editor does not reuse event Start/End fields.
- Each task can have multiple work sessions with independent date, start, duration and completion. Editing a deadline preserves sessions; scheduling or editing a session preserves the deadline.
- Schedule work opens the approved perforated Work Session sheet. Work Date uses `EEE, d MMM`, the shared Stempel bersih date picker, and the existing digital Start time picker. Duration offers 1/2/3 hours and custom hours/minutes, within 1 minute–24 hours.
- Today, Calendar, free slots and task-start reminders use work sessions. Overdue/Due soon remain based on deadline. A session can be edited, removed, completed or reopened without completing/deleting its task; completing a session from Today supports Undo.
- Editing a task and its sessions saves atomically with a stale snapshot check. New/changed sessions check the current timetable and warn about overlaps or ending after deadline, requiring explicit confirmation before overriding. Task completion/Undo retains history; the next recurring occurrence starts without the previous occurrence's sessions.
- Local input supports `kerjakan tugas big data hari ini jam 14:00 selama 2 jam` and `hari ini mau kerjain tugas big data selama 2 jam`. The latter proposes an available gap. Require a unique existing unfinished task and confirmation; missing/ambiguous/stale targets never create another task. Use Edit to review a conflicting/late proposal.
- Explicit deadline postponement supports `dimundurin`, `di mundurin`, `dimundurkan`, `di mundurkan` and `diundur`. A task with a work session needs an explicit `deadline`/`due`/`tenggat` when the intended time change is unclear.
- Schema v5 stores task sessions separately from event start/end. Legacy task intervals remain readable as linked sessions and convert on editing; old backups remain readable. New backups include sessions and reject invalid intervals/duplicate session ids before replacing data.
- Stempel bersih is shared by date-picker callers, with month/year dropdowns, Monday-first days, selected tilted square, Today and a horizontal `Use date ✓` action. Caller bounds and weekday predicates remain enforced; manual typing/pencil mode is removed.

## Natural-language recurrence

- Smart input supports task and event recurrence via `tiap`, `setiap`, and `every`: days, weekdays, named weekdays, multiple weekdays, weeks/months, intervals 1–12, and monthly day numbers. `tiap Minggu` denotes Sunday; `tiap 1 minggu` denotes a weekly interval.
- Optional `until`, `sampai`, or `hingga` followed by a recognized date bounds the rule. Invalid or unrecognized recurrence does not silently become a one-off task/event. Users can correct recognized rules through the existing Repeat control.
- Task completion advances its pending occurrence with history and Undo. Event occurrences are derived for calendar/briefing/reminder windows; editing an event acts on its stored series. Deleting a repeating event offers This occurrence or This and following, anchored to the selected occurrence. Earlier occurrences remain, single deletion preserves later occurrences, and Undo restores all affected records atomically. Individual event editing remains a future enhancement.

## Import contract and boundaries

- HTML is parsed as data. The parser tracks occupied cells so a multi-hour rowspan preserves
  subsequent classes' weekdays. Malformed rows produce warnings where supported.
- Matching uses course codes without case sensitivity and preserves existing course ids/colours.
- Confirmed import replaces sessions belonging to imported courses within the chosen semester.
  Successful replacement removes one-off changes attached to those replaced sessions.
- Sessions and changes belonging to other courses or semesters survive the replacement.
- Reading existing courses, activating the semester, deleting old sessions/exceptions, and
  inserting the new data use one transaction. Observers receive the committed schedule.
- A storage error rolls back semester, course, session, and exception changes together.
  Retrying uses fresh repository data. Study-day settings are updated by the caller after
  a successful schedule import.

## Nonfunctional requirements

| ID | Requirement | Acceptance criteria | Evidence / remaining verification |
|---|---|---|---|
| N1 | Offline operation | Core capture, edit, schedule, search, and money features operate from local data. Text-AI failure returns the local parse result. | Offline unit/widget tests. Phone speech availability depends on the device's recognition service |
| N2 | Data integrity | Multi-record user operations commit atomically. Repeated actions and stale writes preserve valid state. Invalid backups fail before writes. | Import and backup rollback tests, repository contracts, item-change tests. Suggestion rollback and serialized reminder recovery have regression tests |
| N3 | Privacy and transport | Keep planning data in the app's local database and AI keys in secure storage. Use HTTPS for external AI traffic in release/profile builds. Send the text/context or audio required by the selected feature with explicit user actions. Markdown rendering uses local content. | HTTP, Markdown, backup-consent, and key tests. Provider handling and device storage need release review |
| N4 | Accessibility | Interactive targets reach at least 44 logical pixels, controls have usable labels, and layouts support text scale 1.3. Reduced-motion settings apply to animations. | Text-scale/widget checks and labelled 44px target guidelines cover the main tabs, including Today preview. Full screen-reader/device review remains open |
| N5 | Startup performance | A release build renders a usable Today screen within 2 seconds of a cold launch on a documented mid-range Android device. Record device, OS, build, and measured launch results. | Target pending device measurement |
| N6 | Maintainability | Keep domain logic pure Dart, repositories behind interfaces, and platform/network services injectable. Analyzer and relevant regression tests pass after changes. | Static analysis, repository contracts, unit/widget tests |
| N7 | Platform reliability | Verify microphone permission/denial, repeated recording and cancellation, background/resume behaviour, notifications, file picking, backup sharing, and live provider requests on Android. Record the device and results. | Automated fakes cover application behaviour. Native and live-service checks remain open |

The current database and exported JSON use plaintext storage under the project's existing
security decision. See [SECURITY.md](SECURITY.md) for storage, transport, and release-check details.

## Delivery status

### Implemented in steps 1–6

- Rewrite requirements and the portfolio-ready feature summary with acceptance criteria.
- Implement F5 transaction safety, rollback, retry, and concurrent-import regression coverage.
- Preserve parsed metadata and cross-day end times through the editor, use the edited Repeat date, accept suggestions transactionally, and serialize reminder replanning.

### Implemented corrective work

| Ref | Required outcome |
|---|---|
| R1 | Carry parsed location/course through Edit and preserve end dates/times for events spanning days |
| R2 | Use the latest date selected in the editor when enabling/changing Repeat |
| R3 | Commit suggestion acceptance and task scheduling together, with stale-item protection |
| R4 | Serialize notification replanning so the final installed plan reflects the latest data |

### Implemented feature changes

| Ref | Required outcome |
|---|---|
| C1 | Main tabs are Today, Tasks, Calendar, and Money. The Today mascot menu opens Notes, Wishlist, Timetable, My Rules, and Settings. Search remains in the toolbar. Legacy internal links still resolve |
| C2 | Bought immediately removes a wish with Undo. A priced wish records its expense. Undo restores the wish and reverses that operation's expense atomically |
| C3 | Task-estimate controls and task-estimate behaviour have been removed. Tasks use 30 minutes or a longer My Rules minimum. Wishlist activity durations remain available. Legacy database/backup estimate values still round-trip and are ignored for tasks |

### Future enhancements

- Asking AI status on the Sela card and parse preview.
- Full Indonesian interface and language selection.
- Optional cross-device synchronization of planning data, with the detailed idea recorded in IMPROVEMENTS.
- External calendar integration, collaboration, and home-screen widgets.

## Verification references

- Import safety regression suite — `test/data/timetable_import_transaction_test.dart`.
- Timetable and onboarding flows — `test/features/schedule/`, `test/features/onboarding/`.
- HTML parsing and mapping — `test/domain/importers/xmum_timetable_parser_test.dart`.
- Domain, repository, and UI coverage — `test/domain/`, `test/data/`, `test/features/`.
- Current results and remaining release checks — [PROGRESS.md](PROGRESS.md).

## Android release verification

Record the Android model, OS, app build, and results for each native check.

- Cold start target N5 requires a mid-range physical Android device. Use five cold launches
  of the release APK after force-stopping the process. Record time to the first usable Today
  content for each launch and report the results against the 2-second target.
- Verify first microphone permission, denial/retry, repeated phone recognition, stopping and
  cancelling cloud recordings, app backgrounding, and returning to Today after tab changes.
- Verify morning/evening notification delivery, changed/cancelled class reminders, tapping
  a notification with the app closed, and permission changes through system settings.
- Export a backup through the Android share sheet, restore a valid backup, reject malformed
  input, and inspect reset/key cleanup with a recovery backup available.
- Test text and voice using the owner's configured provider credentials. Check unavailable
  network, invalid key, quota exhaustion, and local/phone fallback.
- Run TalkBack and large-text checks on populated pages and editors in both themes.

The workstation provides a Pixel 7 / Android 13 emulator as well as Windows and browsers.
The debug APK installs and renders Today on the emulator, with repeated System UI stalls
limiting further smoke checks. Physical Android cold-start, native microphone/notification,
TalkBack, and live-provider results require device access. The release APK builds successfully
and currently requires owner signing before distribution.
