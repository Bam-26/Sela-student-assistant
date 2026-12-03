# Sela — Design direction: Stempel

Chosen by the user on 2026-11-06 (Design D, branch `design/d-21st`). Sela looks like
**transit paperwork**: tear-off tickets for each class, rubber stamps for changes, a navy bar at
the bottom, and a till receipt for money. Bold and specific, never a stock Material demo.

## Principles
1. **One ticket per thing.** A class, task, event or free gap is a ticket: a stub (start time),
   a dashed tear line with punched notches, then the body. Classes are printed solid in their
   course color, the code big and the title small, "to 13:00" under the start time. Tickets
   stack in time order; the next class is printed bigger.
2. **Changes are stamped.** Cancelled, moved, room changed and replacement get a rubber stamp:
   the word in a thick box on a white patch, slightly askew, thumped on in 170 ms. The stamp is
   straight at large text and has no thump with reduced motion. A class that no longer happens
   turns grey and is struck through. A room change shows the old room struck before the new one. Today says "N changes today" in stamp red under the date.
3. **Capitals come from the font.** Headings, times, stamps and labels use small caps from the
   font (`SelaType.caps`, OpenType `smcp` + `c2sc`). Strings are never uppercased in code, so
   text, tests and screen readers keep the words as written. Sela's own sentences (the
   suggestion headline) stay in normal case.
4. **Square-ish, flat.** Radius 10 for tickets and cards, 8 for buttons and fields, 4 for stamps
   and chips. No shadows; dashed lines and solid fills carry the structure.
5. **Motion with purpose.** Stamp thump, done-check burst (≤ 400 ms), sliding nav cut-out
   (180 ms), suggestion card spring. All respect reduced motion.
6. **Sela stays as she is.** The mascot's approved shape and faces do not change with the theme.

## Tokens
Light: background `#DFE5EA` (cool grey-blue paper), surface `#FFFFFF`, surfaceAlt `#EEF1F3`,
ink / brand / chrome `#14213D` (navy), inkMuted `#4A566E`, line `#B7C1CD`, brandSoft `#BCCADB`,
sunny `#F7C548`, success `#0E7C58`, danger `#C4122F`, warning `#A84E00`.
Dark: background `#0E1730`, surface `#1A2646`, surfaceAlt `#243256`, ink `#F1F4F9`,
inkMuted `#AAB6CC`, line `#384872`, brand `#F7C548` with onBrand `#14213D`, brandSoft `#34466F`,
chrome `#07102A`, success `#45D6A2`, danger `#FF7D88`, warning `#F5A524`.
Stamps (`SelaStamp`) do not change with brightness: red `#C4122F`, ink `#14213D` on a white patch.

## Course palette (8, cycle)
coral `#FF6B5B`, tangerine `#FF9F1C`, sunflower `#F7C548`, mint `#2EC4B6`,
sky `#3A86FF`, grape `#8338EC`, bubblegum `#FF5DA2`, lime `#8AC926`.
Tickets and week blocks use the full color as fill, with text from `CoursePalette.onColor`.

## Typography
Bundled, OFL (`assets/fonts/`, licenses registered in `main.dart`):
- **Barlow Condensed** 500/600/700 — dates, headings, times, course codes, stamps, buttons, nav.
- **Barlow** 400/500/600 — reading text.
- **DM Mono** 400/500 — week numbers, the hour gutter, money.
Scale: displaySmall 46 (date), headlineMedium 40, headlineSmall 34, titleLarge 29,
titleMedium 22 (all condensed caps), titleSmall 15/600, body 15–16, label 12–14.

## Shared pieces (`lib/core/widgets/stempel.dart`)
All date fields use `showSelaDatePicker` (`lib/core/widgets/sela_date_picker.dart`), the approved compact Stempel dialog: small-radius ink border, condensed selected-date header, year in the month-navigation row, filled slightly tilted selection, Monday-first calendar, and perforated separators. Month and year are chosen from dropdowns; manual typing (the pencil input mode) is removed. Each caller retains its date bounds and weekday restrictions. Confirmation stays visible on short screens, and calendar rows scroll when needed. Colours follow the active theme.

All time fields use `showSelaTimePicker` (`lib/core/widgets/sela_time_picker.dart`): compact Stempel frame, 24-hour stamp, tilted active hour/minute box, numeric keypad and perforated footer. Two-digit hour entry advances to minutes; partial input shows an underscore (`3_`). Range entry labels Start time and End time, retains overnight offsets, and permits no end time. Single fields use their functional label (including briefing times). Short transitions follow reduced-motion preferences; the body scrolls on small screens while actions remain visible.

`Ticket`, `TicketBorder`, `TicketTime`, `StampLabel`, `PerforationPainter`, `DashedLine`,
`ReceiptPaper`. The stub width grows with the text scale. Do not put a `LayoutBuilder` inside a
`Ticket` (it measures its height with `IntrinsicHeight`).

## Sela the mascot
Unchanged and drawn in code: a soft squircle with a highlight, two eyes and a mouth, an idle bob.
Moods: morning, day, focus, night, cheerful, surprised, thinking, wink, shy, sad, sleepy.
Sizes: 28 (inline), 44 (card), 96 (onboarding).

## Voice (Sela speaks)
Short, warm, slightly playful, never guilt-tripping. Uses the user's name sometimes. The app's
copy is English (see DECISIONS 2026-11-03).
Examples: "Morning, Gartt! 3 classes today — one moved to B2." / "You've got 2 free hours. FYP report?"
Empty states have a mascot + one line + one action.

## Key screens
- **Smart-input ticket** (2026-12-02): the approved flat boarding pass has a small-radius outline, navy header, perforated boundaries with outlined semicircular side cuts beneath the header and above the action stub, and dashed field separators. The wrapping title sits left of the slightly tilted red type stamp; both remain editable. Long titles are displayed in full. Edit/Save retain the existing behaviour and theme tokens.
- **Due soon tickets** (2026-12-02): full-width stacked tickets with a dark date stub on the left (weekday, day, month), a dashed tear line, semicircular cuts at both ends of the seam and at the outer sides, and a thin ink outline. Barlow Condensed is used for the date, type, and title; Barlow for the deadline status. Overdue tickets use the danger colour on the stub, outline, and status. Long titles wrap and the ticket grows with text scale. Tap edits; long press retains item actions.
- **Today class ticket, course picker, class sheet** (2026-12-03): every class ticket has the same 68px stub and 22pt time, so tear lines line up; the course name is the title and the code sits after the venue ("A1#105 · SWE405"). The next class is only a little taller, with no NEXT label. Pick course is a navy-header card with one row per course (code on a stub in the course colour, a PICKED stamp on the current one) and "No course" as a dashed ticket. The class sheet opens with the same class ticket, a "<date> · This week only" caption, then one small ticket per action: navy icon stub, action name, one-line hint; Cancel is in the danger colour.
- **Today header and inspiration** (2026-12-01): Search, evening Close the day, and the mascot share a vertically centred toolbar; the greeting sits lower, close to the date. The stationary mascot opens the menu directly, without a hamburger icon. The right-aligned menu has icon columns and chevrons for Notes, Wishlist, Timetable, My Rules, and Settings (Inbox lives in the Tasks tab); Search appears only in the toolbar. Date/week use the full width below it. The approved Bingkai stempel quote has a flat ink outline with radius 4, an inset quote mark breaking the top border, italic Barlow reading text, and wrapping source/ZenQuotes credit. Inner padding is 12px horizontally, 10px above and below, with a 6px credit gap and aligned author/ZenQuotes text. For ZenQuotes items, the whole frame is the accessible link target. The frame follows light/dark tokens.
- **Today**: greeting, big date, "Week 6 · Mon" in condensed caps, the changes line, then the
  ticket stack with a red dashed now-line. Free gaps are dashed, unprinted tickets. The Sela card
  has its stub on top: mascot, "How about working on" and a reason stamp, a
  tear line across, then the task title big at full width and the free slot (no "needs 30m"). The parse preview ("What I understood")
  is a boarding pass: navy header, a straight type stamp over the big title, fields in rows of three
  (label + value, "+ Add" when empty, each opens its picker), "!" warning lines, a notched tear line,
  then a grey stub with Edit | Save at equal width. The typed text is not repeated (it is in the input). The input bar sits on a navy strip flush with the nav.
- **Settings tickets implemented (2026-12-02):** use Karcis pengaturan from `C:/Users/Beatrice Aurelia/.codex/visualizations/2026/11/20/01a1f83c-9e0b-7001-94b7-201619621759/sela-settings-stempel.html`. Settings uses navy section headers and perforated white groups for Your space, Your day, Reminders and Tools & data. AI & Voice uses compact Auto/Indonesian/English controls, language hints, vertically centred row icons and an outlined Terms & Privacy entry.
- **Notes tickets implemented (2026-12-02):** use Karcis catatan for each note's editor, and Daftar Notes for the notes overview. Keep an editable title with optional tags beneath it, a navy ticket header, perforations/notches and the Save action. In the overview, REMOVE the boxed NOTE stamp from every note card; retain titles, snippets, tags, date metadata and the remaining card styling. Reference: `C:/Users/Beatrice Aurelia/.codex/visualizations/2026/11/20/01a1f83c-9e0b-7001-94b7-201619621759/sela-notes-stempel.html`. The removal of the boxed NOTE label is an approved correction to that visual. Applied to the app, including saving valid note edits before Home navigation.
- **Notes list, Kepala berlubang B-A (2026-12-03, supersedes the overview part above):** each note card has a navy header with its tags (or, with no tags, a small tilted outline NOTE stamp in chrome-muted; this reverses the earlier "remove the NOTE stamp" correction for untagged notes only), and the last-changed date on the right (plus the time when changed today). A dashed perforation with side notches sits under the header. The body shows the title and the note's first lines as typed, at most 3 (long lines ellipsize), then "+N more". No left stub or arrow. Code: `lib/features/notes/widgets/note_card.dart`, `lib/domain/engines/note_snippet.dart`.
- **Calendar revision implemented (2026-12-02):** retain the weekly calendar grid with day columns and an hour axis. Stack overlapping entries vertically inside the same day column; do not replace this page with an agenda list. Keep Week/Month and All days grouped together in the centre, as in the existing header. Keep the calendar icon + Today button at the upper right. The per-day page stays unchanged. Visual reference: `C:/Users/Beatrice Aurelia/.codex/visualizations/2026/11/20/01a1f83c-9e0b-7001-94b7-201619621759/sela-week-grid-stacked.html`; the centred toolbar is an approved correction to this reference and has not yet been applied to the visual. Applied to the app using a shared expanded time axis for stacked conflicts, hour labels, grid, now-line and slot selection.
- **Wishlist tickets implemented (2026-12-02):** use the final Karcis ringkas design, with a compact left type/icon stub, title and metadata in the body, and an outlined Plan it button matching Bought. Keep Bought text and its check icon aligned horizontally on one line; keep both actions compact and slightly tilted. Retain SELA colours, fonts, filters, favourites and existing behaviour. Final reference: `C:/Users/Beatrice Aurelia/.codex/visualizations/2026/11/20/01a1f83c-9e0b-7001-94b7-201619621759/sela-wishlist-compact-actions.html`. Earlier alternatives are superseded. Applied to the app; existing Wishlist actions remain available.
- **Week view**: condensed weekday names, today's date in a solid navy (dark: yellow) box, a
  compact condensed hour gutter, full-width vertically stacked conflict blocks; changed classes get a red edge.
- **Month view**: square-ish cells with a heat tint (surface → brandSoft), today printed solid,
  a deadline corner mark, square item marks, week numbers in DM Mono.
- **Money**: "Today's damage" is a till receipt with a torn edge: today's total on one line in
  DM Mono, then today's expenses. "This month" is a bordered card: "Remaining this month" with
  a bar that shrinks to the left (ink, then warning, then danger), then spending by category
  with coloured flat bars and each share in percent. An "All transactions" row opens the
  Transactions page (Week | Month, period card, day lists).
- **More / Timetable**: entries and courses as tickets with a colored stub.
- **Editor delete**: the task editor places a small red outline stamp with a trash icon in its footer, left of Cancel/Save, separated from fields by a perforation. The stamp is slightly tilted, uses the theme danger colour and a 44px minimum target, and retains deletion/Undo behaviour. Footer actions wrap on narrow screens.
- **Bottom nav**: navy bar, 4 tabs (Today, Tasks, Calendar, Money). Notes and Wishlist are reached from the Today mascot menu, alongside Timetable, My Rules, and Settings. Tasks replaces the menu Inbox entry; legacy Inbox links still resolve. The active tab is
  cut out of the bar in the page's own color and slides between tabs.
