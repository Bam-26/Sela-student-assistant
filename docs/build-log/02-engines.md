STATUS: DONE

## What was built
Pure-Dart core engines in `lib/domain/engines/` (no Flutter imports; only `equatable`):
- `academic_week.dart`: `academicWeek(date, semester)` (break weeks / before / after → null, numbering continues after a
  break), `dateOf(week, weekday, semester)` (inverse, skips breaks, `RangeError` when out of range),
  `calendarWeekIndex`, `semesterLastDay`.
- `class_occurrence.dart`: `ClassOccurrence` (course, session?, date, start/end minutes + DateTime getters, venue,
  `OccurrenceStatus` normal|cancelled|movedAway|movedHere|venueChanged|extra, original date/start/end/venue, the
  `exception` + `exceptionId`, `isBusy`).
- `recurrence_engine.dart`: `RecurrenceEngine` + top-level `occurrencesOn` / `occurrencesBetween`. Handles cancel,
  venue change, reschedule to another day/time (movedAway on the original, movedHere on the new date — also into break
  weeks), extra classes with or without a session, multiple sessions per course per day, exception priority.
- `free_slot_finder.dart`: `MinuteRange`, `mergeRanges`, `findFreeSlots` (window ∩ after `now`, minus merged busy,
  slots ≥ 15 min).
- `timeline_builder.dart`: `TimelineEntry` (classOccurrence|event|task|freeSlot), `buildTimeline`, `scheduledEntries`,
  `busyRanges`, `itemRangeOn`, `dueSoon` (≤ today+3, overdue included), `isOverdue`, `unscheduledToday`.
  Cancelled / moved-away classes are listed but not busy.
- `busyness.dart`: `busyScore` and `dayBusyness` (busy minutes / active minutes) for the month heat tint.

## Files/areas touched
lib/domain/engines/*, test/domain/engines/* (incl. `fixture_schedule.dart`: the real XMUM schedule built by hand
from the expected JSON), docs/DECISIONS.md.

## Tests added
76 engine test cases (full suite: 169 passing; analyze: no issues):
- Academic week (18): week 1 Monday/Sunday, week 2, week 14, after end, before start, break week, before/after a
  break (continuing numbering), break extends the end, two breaks, custom week count, dateOf incl. round-trip over
  every teaching day, range errors, semesterLastDay.
- Recurrence (29): fixture Monday SWE403 08–10 A4#111; Saturday SWE407 09–15 null venue; Sunday empty; week 15 empty;
  Thursday/Friday multi-class ordering; full week = 8; break week; week ranges; other-semester sessions; null
  semester; two sessions same course same day; cancel; venue change; reschedule Thu→Fri on both days and in a range;
  reschedule with only new start; extra on Sunday without session; extra without times; extras in a break week and
  after the semester; reschedule into a break week; exception dated in a break week; two exceptions same day; cancel
  beats reschedule; unknown course.
- Free slots (13): empty → whole window; split; overlap merge; touching blocks; outside window ignored; clipping;
  `now` trims (incl. inside a busy block, earlier/later dates, after window); 14 min dropped / 15 kept; fully booked;
  mergeRanges.
- Timeline/dueSoon/busy-ness (16): ordering with all kinds, cancelled class frees time, moved-away not busy, tie-break
  and done task not busy, `now` trimming, default durations, multi-day clipping, unscheduled/notes not placed, dueSoon
  overdue/today/+3-day boundary/exclusions, isOverdue, unscheduledToday, busyScore, dayBusyness on fixture days.

## Decisions made
See docs/DECISIONS.md entries tagged [02-engines]: API shape, exception priority and fallbacks, dateOf range errors,
default durations for events/tasks, done tasks not busy, tie-break order, dueSoon boundary, busy-ness formula.

## Known gaps / TODO for later increments
- No providers/UI yet — increment 03+ should wire `occurrencesOn` + `buildTimeline` behind Riverpod providers using
  the active semester, settings' active window and `clockProvider`.
- Suggestion engine, rule extractor and briefing composer are later increments.
- Rescheduled exceptions are not validated against the original occurrence's week range (trusted as created from a
  real occurrence by the UI).
