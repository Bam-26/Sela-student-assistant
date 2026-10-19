# Increment 04 — Today screen, items, Someday, Notes

## Do
1. Today screen (SPEC F2, DESIGN "Today"): header with big date, academic week ("Week 6 · Mon" /
   "Minggu 6 · Sen"), greeting by mood, mascot. Timeline widget fed by `TimelineBuilder` via a provider
   that recomputes when repos change or the minute ticks. Blocks styled per DESIGN (course tint, left
   bar, badges for cancelled/moved/replacement/room-changed; struck-through for cancelled/movedAway).
   Free slots as dashed blocks. Now-line. "Due soon" horizontal chips; "Unscheduled today" list.
2. Reusable `DayTimeline` widget (Calendar will reuse it for any date).
3. Interactions: tap class → occurrence sheet (from inc 03); tap task/event → edit sheet; swipe task →
   done (with small dot-burst animation); long-press → "Move to tomorrow" / "Move to Someday" / "Delete".
4. Manual add sheet ("+"): type segmented control (Task / Event / Note / Someday), title, optional
   date, time range, estimate, tags. This is the fallback; smart input comes in inc 06. Leave a
   placeholder input bar UI at the bottom of Today that opens this sheet for now.
5. Someday tab (SPEC F12): list, add, promote to task (date picker), delete. Empty state.
6. Notes (More → Notes, SPEC F13): list with search, editor with markdown preview toggle
   (add markdown package), tags.
7. Empty states everywhere with mascot + localized one-liner + action.

## Tests
- Widget: Today with fake repos & FakeClock shows classes in order, a cancelled class struck through
  with badge, a free slot label "Free 10:00–12:00", now-line present.
- Widget: swipe to done updates repo; "Move to tomorrow" changes date.
- Widget: Someday add + promote; Notes create + search.
- Golden tests are NOT required.

## Out of scope
Calendar views, parser, suggestions, notifications.
