# Increment 03 — XMUM import, onboarding, timetable management

## Do
1. `lib/domain/importers/xmum_timetable_parser.dart`: `XmumParseResult parse(String html)` →
   list of parsed sessions + warnings. Grid-occupancy algorithm for rowspans (see SPEC F5).
   Time labels like `8.00am-9.00am`, `12.00pm-1.00pm`. Code ends with `*` → elective.
   `Venue TBC` → null. `(Week a-b)` → weekStart/weekEnd; missing → 1..semester length (warn).
   Map to Courses (group by code; assign palette colors in order of first appearance) + ClassSessions.
2. Onboarding flow (SPEC F1) under `features/onboarding/`: multi-step pages with progress dots, mascot,
   all values saved to settings/schedule repos; `onboardingDone` gates the router (redirect).
   Timetable step: pick file via `file_picker` (add dependency; `FileType.custom`, html/htm), show
   preview list, confirm → save. After import, auto-enable study days that contain classes and show a
   snackbar "Saturday classes found — added Saturday to your study days".
   Also "Use sample timetable" is NOT shown (no demo data in production).
3. Timetable screen (More → Timetable): semester card (edit), courses list with color dot, tap course →
   sessions (add/edit/delete, weekday/time/venue/week range pickers), "Add replacement class" button.
4. Class occurrence action sheet (reusable widget, used later by Today/Calendar): Cancel this week /
   Move this week / Change room this week / Undo change. Writes ClassException.
5. Settings screen skeleton (More → Settings): name, study days, active hours, semester link, currency,
   theme mode, language. (Briefing/AI settings come later.)

## Tests
- Parser vs fixture: parse `test/fixtures/xmum_timetable_202609.html` and compare to
  `test/fixtures/xmum_timetable_202609.expected.json` field by field (sessions sorted by weekday, start);
  5 distinct courses; enabled weekdays Mon–Sat.
- Parser robustness: synthetic HTML with `12.00pm`, missing week line, extra whitespace, unknown extra
  line, a class with rowspan at Sunday column — no exceptions, warnings returned.
- Widget tests: onboarding happy path with fake repos (skip file picker by injecting a fake picker
  service returning the fixture string); timetable screen lists courses; exception sheet writes the right kind.

## Out of scope
Today screen content (next increment).
