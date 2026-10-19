# Increment 05 — Custom calendar (week + month), no Google Calendar

The user explicitly dislikes Google Calendar's look. Build our own, following DESIGN.md.
No third-party calendar packages.

## Do
1. Calendar tab with a segmented toggle Week | Month and a "Today" chip; header shows month/year and
   academic week.
2. **Week view**: horizontal PageView of weeks. Sticky header with day names + circular date badges
   (today filled with brand). Time gutter (active hours, hour labels). Columns = study days by default;
   toggle "All days". Blocks positioned by time with course tint/left bar, overlapping blocks laid out
   side-by-side (column packing algorithm in a pure-Dart helper with tests). Now-line on today.
   Tap block → same sheets as Today. Tap empty area → manual add sheet prefilled with that time.
3. **Month view**: PageView of months. Custom grid (Mon-first), week-number gutter (academic week if
   in semester, else blank), day cells with up to 3 dots (course colors / task color) + "+n", deadline
   marker, heat tint from busy-ness score, today ring, out-of-month days muted. Tap day → Day page.
4. **Day page**: route `/day/:yyyy-mm-dd` showing `DayTimeline` for that date with the same header style.
5. Smooth transitions (respect reduced motion).

## Tests
- Pure Dart: overlap column packing (no overlap → 1 column; 3 overlapping → 3; chain A-B, B-C → 2).
- Pure Dart: month grid generation (Oct 2026 starts Thursday → leading days; 6-row months).
- Widget: week view shows Saturday column when Saturday is a study day; block for SWE407 on Saturday.
- Widget: month view tapping a day navigates to Day page with that date.

## Out of scope
Drag-to-reschedule (nice-to-have; only if everything else is done and green).
