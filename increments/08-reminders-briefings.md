# Increment 08 — Notifications, briefings, close the day

## Do
1. `briefing_composer.dart` (pure Dart, localized via message keys + args or simple per-locale
   templates): `morning(date)`, `tomorrowSummary(date)`, `closeDay(date)` — counts classes, lists changes
   (cancelled, moved, room change, replacement), deadlines within 2 days, today's spending total.
   Short Sela-voice texts (DESIGN Voice), EN + ID.
2. `NotificationScheduler` interface + `LocalNotificationScheduler` (flutter_local_notifications +
   timezone + flutter_timezone). Android: channel(s) "Briefings", "Classes", "Tasks"; request
   POST_NOTIFICATIONS on Android 13+ (ask at end of onboarding and from Settings); inexact scheduling.
   Configure Android Gradle (core library desugaring if the plugin requires it).
3. `ReminderPlanner` (pure Dart): given settings + data for the next 7 days → list of
   `PlannedNotification` (id stable hash, time, channel, title, body, payload). Covers morning briefing,
   tomorrow summary, class reminders (N min before, skip cancelled, use moved times/venues), scheduled
   task reminders. Scheduler applies the plan (cancel all, schedule all). Re-plan on app start, on
   resume, and after any repo change (debounced 2 s).
4. Notification taps: payload routes to Today or opens the Close-the-day sheet.
5. Close the day sheet (SPEC F10): today's tasks checklist, "Move unfinished to tomorrow", quick expense
   field, tomorrow summary preview. Accessible from Today menu after 18:00 too.
6. Settings: morning time, tomorrow-summary time, class reminder minutes, notification permission
   status + button.

## Tests
- Composer: day with cancel + room change + replacement + deadline → morning text mentions each;
  empty day → friendly "free day" text; ID locale variant.
- ReminderPlanner: class reminder 15 min before; cancelled class → none; rescheduled → at new time;
  Saturday class included when Saturday is a study day; briefings at configured times; past times today skipped;
  IDs stable across runs.
- Widget: Close-the-day moves unfinished tasks to tomorrow.
- Use a FakeNotificationScheduler in tests (no plugin calls).

## Out of scope
Push/server notifications.
