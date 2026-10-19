STATUS: DONE

## What was built
- **XMUM parser** (`lib/domain/importers/xmum_timetable_parser.dart`, written in the previous attempt and now tested):
  - Tracks grid occupancy so rowspans don't shift classes onto the wrong day.
  - Reads time labels like `8.00am-9.00am` and `12.00pm`.
  - A trailing `*` marks an elective; `Venue TBC` becomes null.
  - `(Week a-b)` sets the week range; if it is missing, the range is 1..semester length and a warning is added.
  - Unknown lines, bad labels, cells outside the grid and rowspans past the last row all produce warnings. The parser never throws.
  - `timetable_import.dart`: `planTimetableImport` groups sessions by code, assigns palette colors in order of first appearance and reuses existing courses by code. `studyDaysAfterImport` adds any class days missing from the study days.
- **Onboarding** (`features/onboarding/`): 8 steps (welcome, name, study days, active hours, semester, timetable,
  briefing times, currency) with progress dots, the mascot and Back/Next.
  - The timetable step imports XMUM through the file-picker service, then shows a preview dialog (course, day, time, venue, weeks, warning count) before saving.
  - Saturday (or any other class day) is added to study days automatically, with the snackbar "Saturday classes found — added Saturday to your study days".
  - The step also offers "Add classes manually" and Skip. There is no sample-timetable option.
  - Values are saved to the settings and schedule repos. `onboardingDone` gates the router (`/splash` goes to `/onboarding` or `/today`).
- **Timetable** (More → Timetable):
  - Semester card with an edit sheet (name, Monday of week 1, weeks, break weeks).
  - Course list with color dots and classes per week.
  - Add course (code, title, lecturer, 8-color picker, elective).
  - XMUM import from the app bar, which also updates study days.
- **Course screen** (`/more/timetable/course/:id`):
  - Edit or delete the course.
  - Add, edit and delete weekly classes (weekday, start/end time, venue, week range).
  - "Add replacement class" (date, time, venue, note) saves an `extra` exception.
  - A list of one-off changes, each with undo.
- **Class occurrence action sheet** (`features/schedule/widgets/class_occurrence_sheet.dart`,
  `showClassOccurrenceSheet(context, occurrence)`), ready for Today/Calendar. It offers Cancel this week, Move this week…,
  Change room this week… and Undo change. Each action writes or deletes a `ClassException`, built by the pure functions in
  `domain/engines/occurrence_changes.dart`.
- **Settings skeleton** (More → Settings): name, study days, active hours, a semester & courses link, currency, theme
  mode and language. Changes save immediately.
- **Shared pieces:**
  - `core/format.dart`: weekday, date and time-range display.
  - `core/widgets/pickers.dart`: StudyDaysPicker, TimeOfDayTile, DateTile, CurrencyPicker.
  - `core/widgets/editor_sheet.dart` and a splash screen.
  - `idGeneratorProvider` and `timetableFilePickerProvider`.
  - Schedule stream providers and `TimetableActions`.
  - `domain/engines/week_list.dart`.
  - About 100 new strings in EN and ID.

## Files/areas touched
pubspec.yaml/lock (file_picker ^13.1.0), lib/core/{providers,router,format}.dart,
lib/core/widgets/{pickers,editor_sheet,splash_screen}.dart, lib/core/l10n/* (ARB + regenerated), lib/domain/importers/*,
lib/domain/engines/{occurrence_changes,week_list}.dart, lib/domain/services/timetable_file_picker.dart,
lib/data/services/platform_timetable_file_picker.dart, lib/features/onboarding/**, lib/features/schedule/**,
lib/features/settings/screens/settings_screen.dart, test/helpers/{pump_app,fake_services}.dart,
test/core/settings_provider_test.dart, test/features/app_shell_test.dart (Settings is no longer a placeholder),
the new tests listed below, docs/DECISIONS.md.

## Tests added
33 new tests. The full suite has 202 tests and all pass; analyze reports no issues.
- **Parser vs fixture:**
  - Compared field by field with the expected JSON (sessions sorted by weekday, start).
  - SWE407 is on Saturday 09:00–15:00 with a null venue.
  - 5 courses, weekdays Mon–Sat, no warnings.
  - Import plan grouping, colors and course reuse; `studyDaysAfterImport`.
- **Parser robustness:** `12.00pm`, a missing week line (default and custom semester length), extra whitespace, an
  unknown extra line, a rowspan in the Sunday column, a rowspan past the last row and garbage input. None throw; warnings are returned.
- **Domain helpers:** `occurrence_changes` (actions per status; cancel, move, room and replacement builders) and `parseWeekList`.
- **Widget tests:**
  - Onboarding gate decisions, and a finished onboarding boots straight to Today.
  - Onboarding happy path with a fake picker that returns the fixture. It checks the preview, the Saturday snackbar, the saved settings, semester, 5 courses and 8 sessions, and the greeting with the user's name.
  - Onboarding skip path with a file that has no classes.
  - The Timetable screen lists the semester, courses and class counts.
  - Import from the Timetable screen.
  - Course screen: a replacement class saves an `extra` exception, a session can be deleted, and a weekly class can be added.
  - The occurrence sheet writes cancelled, venueChanged and rescheduled exceptions, and undo deletes one.
  - Settings edits name, study days, currency, theme and language.

## Decisions made
See the docs/DECISIONS.md entries tagged [03-timetable]: the router gate, how onboarding saves, import replace behaviour,
the file-picker service and id generator, which actions each occurrence offers, break-week input, and how Settings saves.

## Known gaps / TODO for later increments
- Nothing opens the occurrence sheet yet. Today and Calendar (next increments) should call
  `showClassOccurrenceSheet` from class blocks.
- Briefing times can only be edited during onboarding. Settings for briefing, reminders, AI, backup and reset come later (F14).
- The UI manages only one (active) semester; there is no switching or deleting semesters.
- The session editor does not warn about overlapping classes. A re-import deletes the exceptions of the sessions it replaces.
- Tests never exercise the real platform file picker, only the fake service.
