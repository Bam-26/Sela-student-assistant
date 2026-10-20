STATUS: DONE

## What was built
Review pass over the whole codebase. Before and after: `flutter analyze` (infos and warnings included) reports
no issues. The full suite has 504 tests and all pass.

- **Journey test** (`test/features/journey_test.dart`), one widget test that walks the core loop end to end on
  fakes. The clock is Saturday 24 Oct 2026, 07:30.
  1. A fresh install (empty `FakeData`) runs onboarding with the XMUM fixture through the fake picker. The
     snackbar says Saturday was added to the study days.
  2. Today greets "Morning, Gartt!", shows "Week 1 · Sat" and SWE407.
  3. Typing "besok jam 2 rapat di A3-204" and tapping Save stores an event: Sun 25 Oct 14:00, location A3-204.
  4. Calendar → Month → 25 Oct opens the Day page, which shows "rapat · A3-204". Back returns to Today.
  5. "kumpul laporan besok 1 jam" saves a task (due tomorrow, 60 min). The Sela card offers it in the
     "Free 07:30–09:00 · 1h 30m" slot. **Put it here** moves the task to 07:30–08:30.
- **SPEC F8 gap closed:** My Rules lines that Sela did not understand now reach the AI as context.
  - `ParseContext.userRules` / `withUserRules` hold the lines.
  - `smartParse(userRules:)` passes them on.
  - `SmartInput.parse` loads them from `RulesRepository`.
  - `parsePrompt` lists them as "the student's own habits".
  - The unused `AiService.interpretRules` was removed from the interface, the Disabled/Gemini services and the fake.
- **Suggestion feedback housekeeping:** on start, `SelaApp` deletes feedback rows dated before today
  (`deleteBefore`, which nothing called before).
- **"Try again" on every load-error state** (the 09 gap).
  - Today, the Day page and the week/month views use `retryScheduleSource(ref)`, which invalidates every stream behind
    `scheduleSourceProvider`.
  - Someday and Notes re-subscribe to their own item stream.
- **Dead code removed:** `PlaceholderScreen` and 8 unused ARB keys. A script check found 5 more than the build logs listed:
  `comingSoon`, `labelPickDate`, `msgDone`, `chipDue`, `moneySaved`. Localizations were regenerated. The done
  applicationId TODO was removed from Gradle; the remaining release-signing note is still accurate.
- **`week_page.dart` split** (it was 322 lines): `WeekHeaderRow` and `WeekHourGutter` moved to `week_grid_parts.dart`.
- **Android sanity:**
  - The label is "Sela". `applicationId` and namespace are `com.gartt.sela`. `minSdk = maxOf(23, flutter.minSdkVersion)`.
  - The adaptive launcher icon is a vector mascot in brand indigo on warm paper, plus a monochrome layer for
    themed icons.
  - The legacy PNG icons were regenerated from the same shape, replacing the Flutter logo.
  - `ic_notification` is a white vector silhouette, used by `LocalNotificationScheduler` with the brand accent color.
    `res/raw/keep.xml` keeps it from being stripped by resource shrinking.
- **README:** a new "Known limitations" section, a journey/coverage note under Tests, increment 10's row, and the AI
  privacy note now mentions the rule lines (also updated in `docs/FIREBASE_SETUP.md`).

## Files/areas touched
- **Domain:** lib/domain/parsing/{parse_context,smart_parse}.dart, lib/domain/services/ai_service.dart.
- **Data:** lib/data/services/{disabled_ai_service,gemini_ai_service,local_notification_scheduler}.dart.
- **App:** lib/app.dart.
- **Features:**
  - lib/features/input/providers.dart and lib/features/today/{providers.dart, screens/today_screen.dart}
  - Calendar: lib/features/calendar/{screens/day_screen.dart, widgets/month_view.dart, widgets/week_page.dart,
    widgets/week_grid_parts.dart (new)}
  - lib/features/someday/screens/someday_screen.dart and lib/features/notes/screens/notes_screen.dart
- **l10n:** the ARB files and regenerated code. lib/core/widgets/placeholder_screen.dart was deleted.
- **Android:**
  - android/app/build.gradle.kts and AndroidManifest.xml
  - res/values/colors.xml, res/drawable/{ic_launcher_foreground,ic_launcher_monochrome,ic_notification}.xml,
    res/mipmap-anydpi-v26/ic_launcher.xml, res/raw/keep.xml
  - the mipmap-*/ic_launcher.png files
- **Tests:** test/helpers/fake_services.dart (FakeAiService records contexts) and the tests listed below.
  `dart format` reflowed test/features/money/money_screen_test.dart (formatting only).
- **Docs:** README.md, docs/FIREBASE_SETUP.md, docs/DECISIONS.md.

## Tests added
15 new tests, 504 in total. Domain line coverage went from 94.5% to 96.9% (`flutter test --coverage`, read from
lcov.info with a script because lcov/genhtml are not installed). No domain file is under 80% now. Before,
`class_occurrence` was at 26%, `planned_notification` at 60% and `briefing_texts` at 69%.
- `journey_test` (1): the end-to-end flow above.
- `class_occurrence_test` (4):
  - times, duration and exception id
  - `isBusy` for every status
  - equality and toString
  - PlannedNotification equality and stable ids
- `briefing_texts_test` (7): every EN and ID template branch.
- `smart_parse_test` (+1): unrecognized rules reach the AI context and the prompt, and are absent from the prompt when empty.
- `smart_input_test` (updated): the AI receives only the not-understood My Rules line.
- `app_shell_test` (+1): app start drops yesterday's suggestion feedback and keeps today's.
- `today_screen_test` (+1): a failing items stream shows the error, and "Try again" recovers.

## Decisions made
See the docs/DECISIONS.md entries tagged [10-stabilize]:
- how rule lines become AI context, and why `interpretRules` was removed
- feedback housekeeping
- retry on every error state
- Android identity and icons
- what dead code was removed, and the week_page split
- why the journey test cycles the card

## Known gaps / TODO for later increments
- **Android build not run.** This machine has no Android SDK or Java, so `flutter build apk` could not run. The
  icons, Gradle and manifest changes were written by hand following the platform docs, and are unverified on a device.
- **Card ordering.** When a new, more urgent task is added while the Sela card already shows a suggestion, the card
  keeps the old one; the user taps › to see the new one. This is by design (07), but it could later jump to the top
  suggestion when a new item is saved.
- **Task titles keep the cue word.** The parser keeps cue words like "kumpul" in task titles ("kumpul laporan").
  It is harmless, but could be stripped later.
- **Larger files.** `parse_preview_card.dart` (~370 lines), `xmum_timetable_parser.dart` (~355) and `vocab.dart`
  (~330) are still above the ~300-line guideline. They are cohesive and were left as they are.
- The other limitations are listed in README → "Known limitations".
