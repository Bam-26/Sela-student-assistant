# Sela — Product specification

## 1. Vision

Most planner apps fail students because adding anything requires a form (title, start, end,
repeat, reminder, priority quadrant, sub-tasks…) and key features sit behind paywalls.
Sela flips this: **one input box, one "Today" timeline**. You type like you'd text a friend,
Sela files it in the right place, and the Today screen shows what matters now — classes
(with today's room changes), free gaps, deadlines, and gentle suggestions.

Target users: university students (first user: a Software Engineering student at
Xiamen University Malaysia). Works for any campus; XMUM timetable import is a bonus.

Everything is free and local-first: data lives on the device, no account needed.

UI language is English for now, with no language setting (see DECISIONS). Input understands English and Indonesian.

## 2. Core concepts (glossary)

| Term | Meaning |
|---|---|
| Item | Anything the user captures: task, event, note, someday idea, expense |
| Task | Something to do; may have a due date, an estimated duration, tags, done flag |
| Event | Something at a fixed time (start/end), optional location |
| Note | Free markdown text, optionally tagged |
| Someday ("Nanti") | A plan with no date yet ("try café Y", "learn Docker") |
| Expense | Amount + category + date (+ optional note) |
| Semester | Name, Monday of academic week 1, number of weeks, optional break weeks |
| Course | Code, title, lecturer, color |
| Class session | Recurring weekly slot of a course: weekday, start, end, venue, week range |
| Class exception | A change to ONE occurrence: cancelled, rescheduled, venue changed, or an extra (replacement) class |
| Free slot | A gap in the day's timeline between busy blocks, within the user's active hours |
| Suggestion | Sela's proposal to use a free slot (do task X / move task X here) |
| My Rules ("Aturan Saya") | A markdown note of personal habits Sela must respect |
| Briefing | Morning summary of today; evening summary of tomorrow |

## 3. Features

### F1. Onboarding (first launch)
1. Welcome by Sela (mascot + one friendly line).
2. Name (what Sela calls you).
3. **Study days**: checkboxes Mon–Sun (default Mon–Fri; Saturday must be selectable).
4. Active hours (default 07:00–23:00) — used for free-slot calculation.
5. Semester: name, date of **Monday of week 1**, number of weeks (default 14), optional break weeks.
6. Timetable: "Import XMUM timetable (.html)" via file picker, "Add classes manually", or "Skip".
   - Import shows a preview list (course, day, time, venue, weeks) before saving.
   - Importer auto-enables study days that have classes (e.g. Saturday) and tells the user.
7. Briefing times: morning (default 07:00) and "tomorrow summary" (default 22:00).
8. Currency (default MYR; options MYR, IDR, SGD, USD, CNY; free text allowed).
All onboarding values editable later in Settings.

### F2. Today ("Hari Ini") — home screen
- Header: greeting from Sela by time of day, date, **academic week number** ("Week 6"),
  mascot in a mood matching time of day.
- Vertical timeline for today, ordered by time:
  - class occurrences (course color, code, title, venue, time); cancelled ones shown struck-through
    with label; rescheduled/venue-changed ones show "moved" badge with the new value; extra
    (replacement) classes have a "replacement" badge;
  - events;
  - tasks scheduled at a time;
  - **free slots** as dashed blocks: "Free 13:00–15:00 · 2h";
  - "now" indicator line.
- Section "Due soon": tasks due today/tomorrow/within 3 days, overdue in red-ish tone.
- Section "Unscheduled today": tasks with due date today but no time.
- **Floating Sela card** (bottom, above input bar) with the top suggestion (see F7).
- **Input bar** pinned at bottom: "Tell Sela anything…" (see F6). A "+" button opens a
  minimal manual sheet as fallback (type picker + title + optional date/time).
- Tap any item → detail/edit sheet. Swipe task → done. Long-press → move to tomorrow / to Someday.
- Pull to refresh recomputes timeline.

### F3. Calendar (custom — NOT Google Calendar, no third-party calendar package)
- **Week view**: 7 columns (only active days by default, toggle to show all), time grid
  using active hours, blocks colored by course/type, today column highlighted, now-line.
- **Month view**: custom grid; each day cell shows up to 3 colored dots + a "+n" overflow,
  deadline marker, and a subtle heat tint by busy-ness. Week numbers in the left gutter.
- Tap a day → that day's timeline (same widget as Today, read-only header changes).
- Swipe horizontally to change week/month; "Today" chip to jump back.
- Must look distinctly designed (see DESIGN.md), not like a stock calendar.

### F4. Timetable & replacement-aware schedule
- Courses list with color picker; each course has sessions.
- Recurrence: session repeats weekly on its weekday from `weekStart` to `weekEnd` (academic
  weeks), skipping semester break weeks.
- From any class occurrence (Today/Calendar), actions:
  - "Cancel this week" → exception `cancelled`
  - "Move this week…" → exception `rescheduled` (new date/time/venue)
  - "Change room this week…" → exception `venueChanged`
- "Add replacement class" (from course screen or via input) → exception `extra`
  (date, start, end, venue, optional note).
- Exceptions affect only that occurrence. Timeline shows the original struck-through plus
  the new one (for rescheduled), so the change is obvious.

### F5. XMUM timetable import
Input: the HTML file XMUM's portal exports (sample in `test/fixtures/`).
Structure: one `<table>`; header row = Time + Monday..Sunday; each body row is a 1-hour slot
labelled like `8.00am-9.00am`; class cells have `rowspan` = number of hours and contain
lines separated by `<br />`: `CODE[*]`, title, lecturer, venue (`A4#111` or `Venue TBC`),
`(Week a-b)`. Empty cells contain `&nbsp;`.
**Rowspans shift later cells to the right** — the parser must track occupied grid cells,
otherwise classes land on the wrong day (the sample's SWE407 is on **Saturday**, not Thursday).
Output per class: weekday, start, end (end of last spanned slot), code (without `*`),
isElective (`*` present), title, lecturer, venue (null if "Venue TBC"), weekStart, weekEnd.
Same course code with multiple slots → one Course with several sessions.
Expected result for the fixture: `test/fixtures/xmum_timetable_202609.expected.json`.
Robustness: tolerate extra whitespace, `12.00pm`, missing week line (default whole semester),
unknown lines (ignore). Return parse warnings instead of throwing.

### F6. Smart input (one box for everything)
User types free text in Indonesian, English or Malay. Pipeline:
1. **Local parser** (pure Dart, offline) produces a `ParseResult` {type, title, date/time
   fields, venue, amount, category, course link, confidence 0..1}.
2. If confidence < 0.6 **and** AI is enabled and available → ask Gemini (via Firebase AI Logic)
   for structured JSON with the same schema. Any AI failure → silently keep local result.
3. Always show a **preview card** ("Sela understood: Event · tomorrow 14:00 · A3-204") with
   editable chips and [Save] / [Edit]. Nothing is saved without the user tapping Save
   (Enter = Save when confidence ≥ 0.8).
Local parser must handle at least:
- Relative days: today/hari ini/hari ni, tomorrow/besok/esok, lusa/day after tomorrow,
  weekday names in EN/ID/MS (monday/senin/isnin … sunday/minggu/ahad), "next week"/"minggu depan",
  explicit dates `25/10`, `25 Okt`, `Oct 25`.
- Times: `jam 2`, `jam 14.30`, `pukul 9`, `2pm`, `14:00`, `10-12`, `jam 2-4`.
  Bare hour 1–7 without am/pm → afternoon (13–19). Ranges set start+end.
- Type cues: kelas/class/kuliah (+ pengganti/replacement/ganti → extra class;
  batal/cancel/libur → cancellation of the matching class); kumpul/submit/deadline/due/tenggat
  → task with due date; ide:/idea:/note:/catat → note; nanti/someday/kapan-kapan/suatu saat → someday;
  money amounts → expense.
- Venue: `di X`, `at X`, `@X`, room-like tokens (`A3-204`, `A1#102`).
- Course matching: course code or a distinctive word of the title ("Data Mining") links to a course.
- Money: `15rb`, `15 ribu`, `15k`, `RM15`, `Rp15.000`, `8.5`, `8,50` combined with spend cues
  (makan, kopi, grab, beli, bayar, lunch, coffee, …) or a leading amount. Category inferred from
  keywords (food, transport, shopping, bills, other).
- Durations: `2 jam`, `90 menit`, `1.5h` → task estimate.
Everything else → task with title = text (confidence low).

### F7. Sela suggests (context-aware gaps)
- Free-slot finder over today's active hours given all busy blocks.
- Suggestion engine pairs slots with candidate tasks (not done, has estimate or default 30 min,
  due soonest first, fits the slot, respects My Rules), and with Someday items when nothing is due.
- Card shows: "Free 13:00–15:00 · Work on FYP report? (needs 2h ✓)" with actions
  **[Put it here]** (sets the task's scheduled time = slot start, i.e. MOVE, not copy),
  **[Later]** (snooze this suggestion today), **[Dismiss]**.
- At most one card at a time; tap "›" to cycle to the next suggestion.
- Never suggests into slots < 15 min.

### F8. My Rules ("Aturan Saya")
A markdown note editable by the user, prefilled with examples:
```
- Paper/report writing needs at least 2 hours, otherwise focus breaks.
- If a gap is only 1 hour, don't suggest eating.
- No study suggestions after 22:00.
```
- A rule extractor turns recognizable lines into structured rules:
  `minBlock(tag|keyword, minutes)`, `noMealSuggestionUnder(minutes)`, `quietAfter(time)`,
  `quietBefore(time)`. Recognize EN and ID phrasings with numbers (jam/hour/menit/minute).
- Unrecognized lines are kept as free text and sent to the AI as context when AI is used.
- Rules UI shows which lines were understood (✓ chip) and which weren't (plain).

### F9. Notifications & briefings
- Morning briefing at the user's time: "3 classes today, SWE403 moved to B2, FYP report due in 2 days."
- **Tomorrow summary** at the user's time (default 22:00): tomorrow's classes incl. replacements
  and cancellations, events, deadlines, plus today's spending total.
- Class reminder N minutes before each class occurrence (default 15, setting; respects exceptions).
- Task reminder at scheduled time (if scheduled).
- Use local notifications only (no server). Use inexact scheduling (no exact-alarm permission).
- Reschedule all notifications for the next 7 days whenever data changes and on app start.
- Tapping a briefing opens Today (or the "Close the day" sheet for the evening one).

### F10. Close the day
Evening sheet (from notification or Today menu after 18:00):
- Checklist of today's tasks → tick done.
- Unfinished → one tap "Move all to tomorrow" or per-item.
- "Any other spending today?" quick expense entry.
- Shows tomorrow summary at the bottom.

### F11. Money (light)
- Expense list grouped by day; today / this week / this month totals; by-category bar.
- Quick add from input bar is the main path. Edit/delete from list.
- Keep it simple — no budgets, no accounts.

### F12. Someday ("Nanti")
- List of undated ideas; can be promoted to a task (pick date) or offered by Sela in free slots.

### F13. Notes
- Markdown notes list + editor with preview; search by text and tag.

### F14. Settings
Name, study days, active hours, semester, courses (link), briefing
times, class reminder minutes, currency, AI on/off (+ status: "not configured" until Firebase
is set up), theme (system/light/dark), export/import JSON backup, reset data.

## 4. Non-functional
- Offline-first; AI optional. App must be fully usable with AI unavailable.
- Cold start < 2 s on a mid-range Android phone; Today renders from local DB.
- Accessibility: tap targets ≥ 44 px, semantic labels, text scale up to 1.3 without overflow.
- Privacy: no analytics; data never leaves the device except AI parse requests when enabled
  (only the typed sentence + minimal context, never the whole database).
- Code quality: domain logic pure Dart, unit-tested; repositories behind interfaces.

## 5. Out of scope (later versions)
Login/sync (Supabase), Google Calendar sync, Telegram/WhatsApp assistant (Hermes-style),
widgets, collaboration, iOS-specific polish.
