# Sela — Design direction

Vibe the user asked for: **minimal, playful, colorful**. Calm layout, joyful accents.
Not a stock Material demo, not Google Calendar. It should feel like a friendly paper planner
that came alive.

## Principles
1. **Quiet canvas, loud accents.** Warm off-white background, generous whitespace, one strong
   color per thing (each course has its own color). Color carries meaning, never decoration only.
2. **Rounded and soft.** Cards radius 20, chips fully rounded, timeline blocks radius 14.
   Soft 1px borders instead of heavy shadows (one subtle shadow level allowed for floating card/input).
3. **Type does the hierarchy.** Big friendly date header, small muted metadata.
4. **Motion with purpose.** Items slide into the timeline when saved; suggestion card springs up;
   checkbox done → quick confetti-ish dots burst (subtle, ≤ 400 ms). Respect reduced-motion.
5. **Sela is present but small.** Mascot in header and on the suggestion card; never blocks content.

## Tokens (light)
- background `#FBF8F3` (warm paper), surface `#FFFFFF`, surfaceAlt `#F3EEE6`
- ink `#1F1D2B`, inkMuted `#6B6878`, line `#E7E1D8`
- brand (Sela) `#5B5BD6` (indigo-violet), brandSoft `#E9E8FB`
- accent sunny `#FFB020`, success `#2BB673`, danger `#CD2B31`, warning `#F5A524`
Dark: background `#16151D`, surface `#201F29`, surfaceAlt `#2A2934`, ink `#F2F0F7`,
inkMuted `#A09DB0`, line `#34323F`, brand `#8B8BF0`, danger `#E5484D`.

## Course palette (8, cycle; pick text color for contrast)
coral `#FF6B5B`, tangerine `#FF9F1C`, sunflower `#F7C548`, mint `#2EC4B6`,
sky `#3A86FF`, grape `#8338EC`, bubblegum `#FF5DA2`, lime `#8AC926`.
Blocks use a 14% tint of the color as fill + a 4px left bar in the full color + dark-ink text.

## Typography
Bundle **Plus Jakarta Sans** (OFL, by an Indonesian type foundry — a nice story for the portfolio)
in `assets/fonts/` (Regular 400, Medium 500, SemiBold 600, Bold 700). Source:
`https://github.com/google/fonts/tree/main/ofl/plusjakartasans` (variable TTF is fine).
If the download fails, use the platform default font and log it in DECISIONS.
Scale: display 32/700 (date header), title 20/600, body 15/400, label 13/500, caption 12/400.

## Sela the mascot
Drawn in code (`CustomPainter`), no image assets: a soft rounded "blob" (squircle) with two oval
eyes and a small smile, slight idle bob animation (2 s loop, 2 px). Moods by time:
- morning (05–11): sunny `#FFB020`, eyes open wide
- day (11–17): brand indigo, normal
- focus (when a suggestion is shown): mint `#2EC4B6`, determined eyebrows
- night (17–05): grape `#8338EC`, sleepy half-closed eyes
Sizes: 28 (inline), 44 (card), 96 (onboarding).

## Voice (Sela speaks)
Short, warm, slightly playful, never cringe, never guilt-tripping. Uses the user's name sometimes.
EN examples: "Morning, Gartt! 3 classes today — one moved to B2." / "You've got 2 free hours. FYP report?"
ID examples: "Pagi, Gartt! Hari ini 3 kelas — satu pindah ke B2." / "Ada 2 jam kosong nih. Cicil laporan FYP?"
Empty states have a mascot + one line + one action.

## Key screens (layout notes)
- **Today**: header (date big, "Week 6 · Mon", mascot right) → timeline (left: times in a narrow
  column; right: blocks) → "Due soon" chips row → floating Sela card → input bar (pill, 56 px,
  mascot icon on left, send arrow on right).
- **Week view**: sticky day header row with circular date badges (today filled brand), time
  gutter 44 px, 15-min snapping grid lines very faint, blocks with course tint.
- **Month view**: rounded day cells, dots for items, heat tint = surfaceAlt→brandSoft by busy hours,
  today ring, week numbers in a muted left column.
- **Bottom nav**: 5 tabs (Today, Calendar, Wishlist, Money, More) with outline icons, active tab gets
  a brandSoft pill behind the icon.
