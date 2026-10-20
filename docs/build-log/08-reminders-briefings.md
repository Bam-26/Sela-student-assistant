STATUS: DONE

## What was built
- **Briefing composer** (pure Dart, EN + ID templates in Sela's voice):
  - `briefing_facts.dart`: `collectDayFacts` and `classChanges`. A day's facts are its class count, class changes (cancelled, moved to day/time/room, moved here, room change, replacement), events, deadlines from that day to 2 days after, and spending in the main currency.
  - `briefing_texts.dart`: `EnBriefingTexts` and `IdBriefingTexts`.
  - `briefing_composer.dart`: `morning(date)`, `tomorrowSummary(today)`, `closeDay(date)`, `classReminder(occ, n)` and `itemReminder(item)`. Examples: "Morning, Gartt!" / "2 classes today — SWE401 cancelled, SWE405 moved to B2-101, replacement SWE402 at 13:00 · A3#602. Lab sheet due today, FYP report due tomorrow." An empty day gets "Free day — no classes, no deadlines. Enjoy it!"
- **Reminder planner** (`reminder_planner.dart`): `planNotifications(now, settings, composer)` returns sorted `PlannedNotification`s (stable id, time, channel, title, body, payload) for 7 days. It covers:
  - the morning briefing
  - the tomorrow summary (payload `closeDay`)
  - class reminders N min before each class (cancelled classes skipped, moved classes at their new time and room, 0 = off)
  - reminders for scheduled tasks and events
- **Notifications**:
  - The `NotificationScheduler` interface (domain/services) and `LocalNotificationScheduler`, built on flutter_local_notifications 22, timezone and flutter_timezone. It has 3 Android channels, uses inexact scheduling, and applies a plan as cancel all, then schedule all. It also handles the permission request and status, taps, and the launch payload.
  - Android setup: manifest permissions and receivers, plus core library desugaring.
- **Sync** (`features/briefing/providers.dart`):
  - `ReminderSync` plans on app start, re-plans 2 s (debounced) after any repository or settings change, and re-plans on resume.
  - `notificationTapsProvider` routes taps: the evening summary opens Today and the Close-the-day sheet, everything else opens Today.
  - Also new: `expensesProvider`, `briefingComposerProvider(lang)`, `notificationPermissionProvider` and `closeDayRequestProvider`.
- **Close the day sheet** (SPEC F10):
  - Sela's line (tasks done and spending).
  - A checklist of today's tasks (tick done, or move one to tomorrow) and a "Move unfinished to tomorrow" button.
  - A one-line "Any other spending today?" expense field (`parseQuickExpense`).
  - Tomorrow's summary in a card, and a "Good night" button.
  - Opened from the moon button in Today's header (from 18:00) or from the evening notification.
- **Settings → Notifications**:
  - Permission status with an "Allow" button.
  - Morning briefing and tomorrow summary times.
  - Class reminder chips: Off, 5, 10, 15, 30 or 60 min.
- Onboarding asks for the notification permission on "Let's go!".
- 18 new EN and ID strings.

## Files/areas touched
- Domain:
  - lib/domain/entities/planned_notification.dart
  - lib/domain/engines/{briefing_facts,briefing_texts,briefing_composer,reminder_planner,close_day}.dart
  - lib/domain/parsing/quick_expense.dart
  - lib/domain/services/notification_scheduler.dart
  - `formatMoney` moved into lib/domain/parsing/money_parser.dart (from features/input/widgets/chip_editors.dart; parse_preview_card imports it).
- Data: lib/data/services/local_notification_scheduler.dart.
- Features:
  - lib/features/briefing/{providers.dart, widgets/close_day_sheet.dart}
  - lib/features/settings/{screens/settings_screen.dart, widgets/notification_settings.dart}
  - lib/features/today/screens/today_screen.dart
  - lib/features/onboarding/screens/onboarding_screen.dart
- App: lib/app.dart (now stateful, with a lifecycle listener and watching the sync/taps providers) and lib/core/providers.dart (`notificationSchedulerProvider`).
- Android: android/app/build.gradle.kts and android/app/src/main/AndroidManifest.xml.
- pubspec: flutter_local_notifications ^22.3.2, timezone ^0.11.2 and flutter_timezone ^5.1.1.
- l10n: the ARB files and regenerated code.
- Docs: docs/DECISIONS.md.
- Test helpers:
  - `FakeNotificationScheduler` in test/helpers/fake_services.dart.
  - `pumpSelaApp` now always overrides the scheduler with the fake, and takes a `notifications:` parameter.

## Tests added
32 new tests. The full suite has 464 tests and all pass; analyze reports no issues.
- `briefing_composer_test` (10):
  - A day with a cancellation, a room change, a replacement and deadlines: the morning text mentions each one, and done or far-off tasks are left out.
  - A moved class reads "moved to Fri 14:00" on the original day and "moved to 14:00" on the new day.
  - An empty day gets the free-day text. The ID variant (including the free day) and the greeting with no name are covered.
  - Tomorrow summary: deadlines are counted from today, and the spending total covers the main currency only. Also a free tomorrow with nothing spent.
  - The close-day line and the class reminder text.
- `reminder_planner_test` (10):
  - A class reminder 15 min before; a custom lead time; 0 = off.
  - A cancelled class gets no reminder. A rescheduled class is reminded at its new time and room.
  - With Saturday as a study day, the Saturday class is included.
  - Briefings come at the configured times for 7 days, with the right payloads.
  - Past times today are skipped.
  - Task and event reminders.
  - IDs are stable across runs, unique and positive. The plan is sorted.
- `close_day_test` (4): which tasks are in the checklist and their order, plus `parseQuickExpense` (plain number, explicit currency or multiplier, no amount).
- Widget tests in `close_day_sheet_test` (7):
  - Close-the-day moves unfinished tasks to tomorrow (repo checked, done task untouched, tomorrow preview updated).
  - The quick expense errors with no amount and saves "kopi 8.5", and ticking a task works.
  - There is no button before 18:00.
  - A notification tap opens Today or the sheet, and a launch payload opens the sheet.
  - Planning happens on start, and re-planning only after the 2 s debounce.
  - An empty plan is applied before onboarding.
- `settings_screen_test` (+1): permission Allow → on, briefing times shown, class reminder chips save.
- `onboarding_test` (updated): asserts that the permission is requested on finish and that a plan follows.

## Decisions made
See the docs/DECISIONS.md entries tagged [08-reminders-briefings]:
- texts are pure-Dart templates
- the composer's facts
- tomorrow summary semantics and payloads
- the planner's rules and ids
- the sync triggers
- the scheduler's behaviour and Android setup
- the Close-the-day entry points and checklist
- the quick expense format

## Known gaps / TODO for later increments
- **The Android build was not run here**: this machine has no Android SDK, so `flutter build apk` could not run. The Gradle desugaring setup, manifest receivers and permissions follow the plugin README for v22, but they are unverified on a device. compileSdk comes from Flutter (`flutter.compileSdkVersion`); the plugin needs 35 or higher.
- Notification text is fixed when it is scheduled. For example, the tomorrow summary shows the spending logged by the last re-plan. Re-planning happens on every change and on resume, so it is usually current.
- There are no per-type on/off switches beyond class reminders = Off. Briefings are always scheduled once onboarding is done; the user can turn the "Briefings" channel off in Android settings.
- The plugin itself is not covered by tests (no plugin calls in tests). `LocalNotificationScheduler` is exercised only through the interface fake.
- The Close-the-day button is visible 18:00–23:59 only. After midnight the sheet is still reachable from the evening notification.
- iOS: permission and initialization code is present, but untested.
