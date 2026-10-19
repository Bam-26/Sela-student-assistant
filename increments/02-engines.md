# Increment 02 — Core engines (pure Dart, heavily tested)

These are the heart of the portfolio story. Write them carefully, test them thoroughly.

## Do (all in `lib/domain/engines/`, no Flutter imports)
1. `academic_week.dart`: `int? academicWeek(LocalDate date, Semester s)` per ARCHITECTURE.md
   (break weeks, before/after semester → null). Plus `LocalDate dateOf(int week, int weekday, Semester s)`.
2. `recurrence_engine.dart`:
   `List<ClassOccurrence> occurrencesOn(LocalDate date, {semester, courses, sessions, exceptions})`
   and `occurrencesBetween(from, to)`. `ClassOccurrence` has course, session?, date, start, end, venue,
   status (normal|cancelled|movedAway|movedHere|venueChanged|extra), originalStart/venue for display,
   exceptionId?. Must handle: rescheduled to another day (appears on new day as movedHere, on original as
   movedAway), venue change, cancel, extra classes without session, multiple sessions per course per day.
3. `free_slot_finder.dart`: given day window, optional `now`, busy intervals → merged free slots ≥ 15 min.
4. `timeline_builder.dart`: builds `List<TimelineEntry>` for a date from occurrences, events, scheduled
   tasks, free slots; plus `dueSoon` (tasks due within 3 days incl. overdue) and `unscheduledToday`.
   Entry kinds: classOccurrence, event, task, freeSlot. Sorted by start; cancelled/movedAway classes
   are included (for display) but are NOT busy.
5. Busy-ness score per day (minutes busy / active minutes) for month heat tint.

## Tests (aim ≥ 40 test cases across these)
- Academic week: week 1 Monday, Sunday of week 1, week 14, after end, before start, break week skipping
  (week after a break is numbered continuing).
- Recurrence with the real fixture schedule (build sessions by hand in the test from the expected JSON):
  Monday shows SWE403 08–10 A4#111; **Saturday shows SWE407 09–15 with null venue**; Sunday empty;
  week 15 empty.
- Exceptions: cancel; venue change; reschedule Thu→Fri appears on both days with correct statuses;
  extra class on Sunday; exception on a date in a break week; two exceptions same day.
- Free slots: no busy → whole window; overlapping busy merge; busy outside window ignored; `now` in the
  middle trims the past; slots of 14 min dropped; cancelled class frees time.
- Timeline ordering & dueSoon (overdue, today, +3 days boundary).

## Out of scope
UI. (Next increment uses these.)
