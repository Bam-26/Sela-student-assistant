STATUS: DONE

Theme: **parser coverage** (polish theme 3). Polish pass 1 timed out and was reverted without a log, so this pass
was kept small on purpose.

## What was built
- 22 more realistic EN/ID/MS sentences in the `local_parser_test` table. They cover quizzes, deadlines with times
  ("due wed 11:59pm"), "no class … tomorrow", "dibatalkan", Malay "pukul 3 petang" and "malam ni", IDR slang
  ("12rb", "50rb"), RM amounts, notes and someday items, durations in hours, and venues.
- 21 of them already passed. The one that failed was "presentasi FYP kamis jam 10.30": FYP was not linked to the
  course FYP401 / Final Year Project.
- **Fix:** `matchCourse` now has a short-name tier. A course also matches by its title initials (`fyp`) or by the
  letters of its code (`FYP401` → `fyp`). The short name must be 3+ letters, and it must belong to only one course.

## Files/areas touched
- lib/domain/parsing/course_matcher.dart
- test/domain/parsing/local_parser_test.dart
- docs/DECISIONS.md

## Tests added
- 22 table cases plus 1 test for short names: a unique short name matches, a prefix shared by two courses (`swe`)
  does not, and initials under 3 letters (`st`) are ignored.
- The full suite has 527 tests and all pass. `flutter analyze` reports no issues.

## Decisions made
- The short-name tier for course matching (see DECISIONS, [polish-2]).

## Known gaps / TODO for later increments
- Two-letter nicknames ("DM", "ST") are still not matched on purpose, because they are too easy to confuse with
  ordinary words.
- Task titles still keep cue words ("kumpul laporan"), as noted in 10-stabilize.
