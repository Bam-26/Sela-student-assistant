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
- **Today**: greeting, big date, "Week 6 · Mon" in condensed caps, the changes line, then the
  ticket stack with a red dashed now-line. Free gaps are dashed, unprinted tickets. The Sela card
  has its stub on top: mascot, "How about working on" and a reason stamp, a
  tear line across, then the task title big at full width and the free slot (no "needs 30m"). The parse preview ("What I understood")
  is a boarding pass: navy header, a straight type stamp over the big title, fields in rows of three
  (label + value, "+ Add" when empty, each opens its picker), "!" warning lines, a notched tear line,
  then a grey stub with Edit | Save at equal width. The typed text is not repeated (it is in the input). The input bar sits on a navy strip flush with the nav.
- **Week view**: condensed weekday names, today's date in a solid navy (dark: yellow) box, a
  DM Mono hour gutter, solid course blocks; changed classes get a red edge.
- **Month view**: square-ish cells with a heat tint (surface → brandSoft), today printed solid,
  a deadline corner mark, square item marks, week numbers in DM Mono.
- **Money**: a till receipt with a torn edge: today's total big in DM Mono, week and month as
  receipt lines, income, then spending by category with flat bars. Day lists below.
- **More / Timetable**: entries and courses as tickets with a colored stub.
- **Bottom nav**: navy bar, 5 tabs (Today, Calendar, Wishlist, Money, More). The active tab is
  cut out of the bar in the page's own color and slides between tabs.
