# SELA — Brand guide for the trailer (from the code)

Every value below is copied from the repository as of branch `design/d-21st`, with the source
file and line. Nothing was redesigned or estimated. Where the code has no value, it says
**not defined in the code**.

Units: Flutter logical pixels (dp). For a 1920×1080 trailer, scale every size by the
same factor you use for the whole UI (the app's review renders use a 390×844 phone; see
README).

Style name: **Stempel**, "transit paperwork": tear-off tickets, rubber stamps, a navy bar, a
till receipt (`docs/DESIGN.md:1-5`).

---

## 1. Colours

### 1.1 Theme tokens — `lib/core/theme/tokens.dart`

| Token | Light | Line | Dark | Line | Use (from code comments / DESIGN.md) |
|---|---|---|---|---|---|
| background | `#DFE5EA` | 47 | `#0E1730` | 66 | Page ("cool grey-blue paper") |
| surface | `#FFFFFF` | 48 | `#1A2646` | 67 | Cards, tickets |
| surfaceAlt | `#EEF1F3` | 49 | `#243256` | 68 | |
| ink | `#14213D` | 50 | `#F1F4F9` | 69 | Text |
| inkMuted | `#4A566E` | 51 | `#AAB6CC` | 70 | Secondary text |
| line | `#B7C1CD` | 52 | `#384872` | 71 | Perforations, outlines |
| brand | `#14213D` | 53 | `#F7C548` | 72 | Primary |
| onBrand | `#FFFFFF` | 54 | `#14213D` | 73 | Text on brand |
| brandSoft | `#BCCADB` | 55 | `#34466F` | 74 | |
| chrome | `#14213D` | 56 | `#07102A` | 75 | Navy bar, ticket headers |
| onChrome | `#FFFFFF` | 57 | `#FFFFFF` | 76 | |
| chromeMuted | `#B4BED1` | 58 | `#A3AFC6` | 77 | Inactive nav |
| sunny | `#F7C548` | 59 | `#F7C548` | 78 | Accent, snackbar action |
| success | `#0E7C58` | 60 | `#45D6A2` | 79 | |
| danger | `#C4122F` | 61 | `#FF7D88` | 80 | |
| warning | `#A84E00` | 62 | `#F5A524` | 81 | |

Same values are listed in `docs/DESIGN.md:27-32`.

### 1.2 Stamp ink — `lib/core/theme/tokens.dart:90-94` (same in light and dark)

| Name | Hex | Line |
|---|---|---|
| SelaStamp.red | `#C4122F` | 91 |
| SelaStamp.ink | `#14213D` | 92 |
| SelaStamp.patch | `#F2FFFFFF` (white, alpha 0xF2 ≈ 95 %) | 93 |

### 1.3 Course palette — `lib/core/theme/course_palette.dart:8-17`

coral `#FF6B5B` (9), tangerine `#FF9F1C` (10), sunflower `#F7C548` (11), mint `#2EC4B6` (12),
sky `#3A86FF` (13), grape `#8338EC` (14), bubblegum `#FF5DA2` (15), lime `#8AC926` (16).
Text on a course colour is dark ink `#1F1D2B` or white `#FFFFFF`, whichever contrasts more
(`course_palette.dart:33-34, 44-48`). Week-block tint: 14 % of the colour over white
(`course_palette.dart:31, 40-41`).

### 1.4 Mascot colours — `lib/core/theme/tokens.dart:114-126`

morning `#FFB020` (115), day `#5B5BD6` (116), focus `#2EC4B6` (117), night `#8338EC` (118),
cheerful `#FF6B5B` (119), surprised `#FF9F1C` (120), thinking `#3A86FF` (121),
wink `#FF5DA2` (122), shy `#F7C548` (123), sad `#7C8BA1` (124), sleepy `#6F6BD8` (125).
Face ink `#1F1D2B` (`lib/core/widgets/sela_mascot.dart:100`). Shy blush `#99FF6B5B`
(`sela_mascot.dart:123`).

### 1.5 Android launcher icon — `android/app/src/main/res/values/colors.xml`

`ic_launcher_background` `#FBF8F3` (line 4), `sela_brand` `#5B5BD6` (line 5). Note: the
icon background `#FBF8F3` is **not** one of the current Stempel tokens; it is kept as the code
has it.

---

## 2. Typography

### 2.1 Families — `pubspec.yaml` `flutter: fonts:` and `lib/core/theme/tokens.dart:129-135`

| Role | Family (Flutter name) | Weights bundled | Source |
|---|---|---|---|
| Reading text | Barlow (`Barlow`) | 400, 500, 600 | tokens.dart:129; pubspec.yaml:58-65 |
| Times, codes, headings, stamps, buttons, nav | Barlow Condensed (`BarlowCondensed`) | 500, 600, 700 | tokens.dart:132; pubspec.yaml:66-73 |
| Weeks and money | DM Mono (`DMMono`) | 400, 500 | tokens.dart:135; pubspec.yaml:74-79 |

Capitals come from the font: OpenType `smcp` + `c2sc` (`tokens.dart:141`). Strings are never
uppercased in code (`docs/DESIGN.md:16-19`). In Jitter/your editor, enable small caps, or type
the words in capitals if small caps are not available.

### 2.2 Text theme — `lib/core/theme/app_theme.dart:26-45`

Display styles use `SelaType.display` (`tokens.dart:144-158`): Barlow Condensed, weight 700,
letter spacing 0.4, small caps (unless stated).

| Slot | Family | Size | Weight | Line height | Line |
|---|---|---|---|---|---|
| displaySmall (date) | Barlow Condensed, caps | 46 | 700 | 1.0 | 27 |
| headlineMedium | Barlow Condensed, caps | 40 | 700 | 1.05 | 28 |
| headlineSmall | Barlow Condensed, caps | 34 | 700 | 1.05 | 29 |
| titleLarge | Barlow Condensed, caps | 29 | 700 | 1.1 | 30 |
| titleMedium | Barlow Condensed, caps | 22 | 700 | 1.15 | 31 |
| titleSmall | Barlow | 15 | 600 | not defined in the code | 32 |
| bodyLarge | Barlow | 16 | 400 | 1.4 | 33 |
| bodyMedium | Barlow | 15 | 400 | 1.4 | 34 |
| bodySmall | Barlow (inkMuted) | 13 | 400 | not defined in the code | 35 |
| labelLarge | Barlow | 14 | 600 | not defined in the code | 36 |
| labelMedium | Barlow, tabular figures | 13 | 500 | not defined in the code | 38-43 |
| labelSmall | Barlow (inkMuted) | 12 | 500 | not defined in the code | 44 |

Other named styles:
- Buttons: Barlow Condensed caps 17, w700, letter spacing 0.6 (`app_theme.dart:75`).
- Nav labels: Barlow Condensed 14, w600, letter spacing 0.3, caps (`app_theme.dart:234-239`).
- Ticket time: Barlow Condensed w700, line height 1.05, tabular figures (`tokens.dart:161-168`).
- Mono: DM Mono, default w400 (`tokens.dart:171-180`).

---

## 3. Shape: radii and spacing — `lib/core/theme/tokens.dart:97-111`

| Name | Value | Line | Used for (DESIGN.md:20-21) |
|---|---|---|---|
| SelaRadii.card | 10 | 98 | Tickets, cards, dialogs |
| SelaRadii.block | 8 | 99 | Buttons |
| SelaRadii.input | 8 | 100 | Fields |
| SelaRadii.pill | 4 | 101 | Stamps, chips |
| Chip shape | pill + 2 = 6 | app_theme.dart:135 | |
| Bottom sheet top corners | card + 4 = 14 | app_theme.dart:197 | |

Spacing: xs 4, sm 8, md 12, lg 16, xl 24, xxl 32 (`tokens.dart:105-110`).

Elevation: 0 everywhere, no shadows (`app_theme.dart:98-99, 105`; `docs/DESIGN.md:20-21`).
Borders: field 1.2 (focused 2) (`app_theme.dart:78, 127`); outlined button 1.5 ink
(`app_theme.dart:155`). Nav bar height 62, icons 21 (`app_theme.dart:221, 227`).

---

## 4. Tickets — `lib/core/widgets/stempel.dart`

Shape `TicketBorder` (lines 28-131):
- Rounded rectangle, corner radius default `SelaRadii.card` = 10 (line 31).
- One semicircular notch cut into the **top and bottom edge** at the tear line, notch radius 6
  (line 32), `stubWidth` from the left (lines 58-73).
- Optional `edgeNotches`: a circle of the same radius cut from the middle of the left and right
  edges (lines 74-81).
- Optional dashed outline, stroke 1.4 (lines 86-95); optional solid side (lines 96-104).

Widget `Ticket` (lines 133-230):
- Stub width default 68, grows with text scale (lines 141, 182).
- Min height 64 (line 144).
- Body padding left 12, top 8, right 8, bottom 8 (lines 145-150).
- Vertical perforation between stub and body: 2 wide, colour `tearColor` → `outline` →
  `line` (lines 211-218).
- Free/unprinted slot: dashed outline in a colour, transparent fill (line 169 comment, and
  DESIGN.md:72-73).

Stub time `TicketTime` (lines 233-276): start time size 22 (line 239), second line 0.66 × size
in w600 (lines 268-271).

Class tickets are printed solid in the course colour, code big, title small, "to 13:00" under
the start time (`docs/DESIGN.md:8-11`).

### 4.1 Boarding-pass ticket (smart input preview) — `lib/features/input/widgets/parse_preview_card.dart`
- Navy header: `t.chrome` (line 184), header text Barlow Condensed 17 on `onChrome` (line 199).
- Header type stamp: outline `t.sunny` 1.5, radius 4, text Barlow Condensed 12 in sunny,
  tracking 1 (lines 205-212).
- Body type stamp: outline `t.danger` 1.5, radius 2, tilt −0.035 rad, text 14, tracking 0.6
  (lines 301-318).
- Section sides: ink 1.25 (line 346); perforation 1.5 high in `t.line` (lines 363-369).
- Side cuts: 16×16 circles in the page colour with an ink 1.25 outline, offset −8 (lines
  372-383).

### 4.2 Note card header perforation — `lib/features/notes/widgets/note_card.dart`
- Side notches 14×14, page colour, ink outline, offset −7 / −6.5 (lines 191-205).
- Untagged NOTE stamp: outline chromeMuted, radius 2, tilt −0.035, Barlow Condensed 12 w600
  (lines 155-171).

---

## 5. Perforations and notches

Dash pattern (shared): dash 4, gap 3.5 (`stempel.dart:11-12`).

`PerforationPainter` (`stempel.dart:279-306`): one straight dashed line through the middle,
stroke 1.4, colour given (usually `t.line`).

`DashedLine` (`stempel.dart:309-320`): horizontal perforation, 2 high, colour `t.line`.

`TearLine` (`lib/core/widgets/tear_line.dart`): 2 high (line 21), dashed line in `t.line`
(line 26), a 12×12 circle at each end (lines 15-19) in the **page background colour**,
positioned left/right −6, top −5 (lines 28-29) so the card edge cuts it into a half circle.

Notch sizes used in the app: radius 6 (TicketBorder), 12 dp circle (TearLine), 14 dp (note
card), 16 dp (boarding pass). Each is from its own file above.

Receipt edge `ReceiptPaper` (`stempel.dart:380-427`): zigzag bottom, tooth 12, depth 7
(lines 407-408), padding 16 / 16 / 16 / 24 (lines 392-397), surface colour.

---

## 6. Stamps — `StampLabel`, `lib/core/widgets/stempel.dart:322-378`

- Ink: `SelaStamp.red` by default (line 329); replacement uses `SelaStamp.ink` at +0.05 rad
  (`lib/features/today/widgets/class_block.dart:161-165`).
- Tilt: −0.08 rad (≈ −4.6°) default (line 330); straight at large text (line 342-344).
- Patch: `SelaStamp.patch` white 95 % (line 347).
- Outline: 2 wide in the stamp colour (line 348), radius `SelaRadii.pill` = 4 (line 349).
- Padding: left 6, top 1, right 6, bottom 3 (line 352).
- Text: Barlow Condensed 16, w700, letter spacing 0.7, caps (line 356).
- Thump: scale 1.45 → 1.0, 170 ms, `Curves.easeOutCubic` (cubic-bezier(0.215, 0.61, 0.355,
  1) in CSS terms), opacity rises over the first part (lines 366-372). No thump with reduced
  motion (lines 341, 364).
- Labels in the app: EN Cancelled / Moved / Room changed / Replacement
  (`lib/core/l10n/app_en.arb:530-533`); ID Batal / Pindah / Ganti ruang / Pengganti
  (`lib/core/l10n/app_id.arb:267-270`).

Other tilts in the code: editor delete stamp −0.035 (`lib/core/widgets/editor_sheet.dart:116`),
date-picker selection −0.07 (`lib/core/widgets/sela_date_picker.dart:436`), time picker −0.06
(`lib/core/widgets/sela_time_picker.dart:186`), wishlist actions −0.035
(`lib/features/wishlist/widgets/wish_row.dart:149`).

---

## 7. Sela the mascot — `lib/core/widgets/sela_mascot.dart`

Drawn in code (`SelaMascotPainter`, lines 95-252), no image file.
- Body: rounded rect at x 6 %, y 10 %, 88 % × 84 % of the box, corner radius 36 % of width
  (lines 107-108).
- Shadow: same shape, moved down 3 % of height, mood colour at 25 % alpha (lines 110-113).
- Highlight: white 28 % oval top-left (lines 116-119).
- Eyes, brows and mouth vary by mood (lines 136-248).
- Idle bob: 2 s loop (line 32), amplitude 2 px at card size, clamped 1-4 (lines 66-69),
  cosine ease (line 80).
- Sizes: inline 28, card 44, onboarding 96 (`lib/core/widgets/sela_mood.dart:49-53`).
- Mood by time: sleepy 00-05, morning 05-11, day 11-17, night 17-24 (`sela_mood.dart:37-45`).
- The mascot does not change with the theme (`docs/DESIGN.md:24`).

---

## 8. Motion (for animating in Jitter)

- Stamp thump 170 ms easeOutCubic (section 6).
- Done-check burst ≤ 400 ms; nav cut-out slide 180 ms; suggestion card spring
  (`docs/DESIGN.md:22-23`). Exact curves for these: not looked up here; see the widgets.
- Mascot bob 2 s (section 7).

---

## 9. Not defined in the code

- A SELA **wordmark or logo** (text logo): not defined in the code. The app icon is the mascot.
- Letter spacing for Barlow body styles: not defined in the code (Flutter default).
- Line heights marked "not defined in the code" in section 2.2.
- Brand gradients: not defined in the code (the style is flat).
