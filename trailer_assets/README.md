# trailer_assets — SELA launch trailer (Jitter, 1920×1080)

Everything here is either an **unchanged copy** of a file in this repo or something generated
from the app's own code by `tool/trailer_export_test.dart`. No design was changed or invented.
Colours, type, radii, tickets, stamps: see [BRAND_GUIDE.md](BRAND_GUIDE.md).

No emulator is needed for any of this.

## What was found (copied as is)

| Folder | Files | Copied from |
|---|---|---|
| `fonts/` | Barlow 400/500/600, Barlow Condensed 500/600/700, DM Mono 400/500 (`.ttf`) + `OFL-Barlow.txt`, `OFL-DMMono.txt` | `assets/fonts/` |
| `app-icon/android/` | `ic_launcher-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}.png` (48–192 px, RGBA, the mascot icon) | `android/app/src/main/res/mipmap-*/ic_launcher.png` |
| `app-icon/android/vector/` | `ic_launcher_foreground.xml` (mascot, Android vector), `ic_launcher_monochrome.xml`, `ic_notification.xml` (white mascot silhouette), `ic_launcher_adaptive.xml`, `colors.xml` | `android/app/src/main/res/drawable/`, `mipmap-anydpi-v26/ic_launcher.xml`, `values/colors.xml` |

Fonts are under the SIL Open Font License 1.1, which allows redistribution and use in
videos; keep the OFL files with the fonts. Install the `.ttf` files on your computer or upload
them to Jitter as custom fonts. If you prefer the official source: Barlow and Barlow Condensed
at <https://fonts.google.com/specimen/Barlow> and
<https://fonts.google.com/specimen/Barlow+Condensed>, DM Mono at
<https://fonts.google.com/specimen/DM+Mono>.

The Android vector XMLs are not SVG. The mascot vector (`ic_launcher_foreground.xml`) uses
plain path data, so it can be turned into SVG by hand or with a converter (for example Android
Studio → Vector Asset). Easier: use the PNG mascot exports below.

## What is missing (not in the repo as files)

- **SELA logo / wordmark**: none. The app icon is the mascot; no text logo exists.
- **Mascot as SVG/PNG**: none. It is drawn in code (`SelaMascotPainter`). Export below.
- **Ticket, stamp, perforation images**: none. All drawn in code. Export below.
- **Other brand icons / decorations**: none. The app uses Material icons.
- **iOS icon**: `ios/Runner/Assets.xcassets/AppIcon.appiconset/` still holds Flutter's default
  icon, not SELA, so it was not copied. The iOS launch images are 1×1 placeholders.
- Large mascot icon: the biggest Android PNG is 192 px. For the trailer, use the 1024 px mascot
  export instead.

## Exporting the code-drawn parts

`tool/trailer_export_test.dart` is a throwaway render script. It does not change app code and
is not part of the normal `flutter test` (that only runs `test/`). It uses no network: fonts
load from `assets/fonts/`. From the repo root:

```powershell
flutter test tool/trailer_export_test.dart
```

It writes transparent PNGs to `trailer_assets/exports/`:

| Output | Size | Drawn by |
|---|---|---|
| `mascot/sela_<mood>.png` (11 moods) | 1024×1024 | `SelaMascotPainter` (`lib/core/widgets/sela_mascot.dart`) |
| `stamps/stamp_<kind>_<en\|id>.png` (cancelled, moved, room_changed, replacement) | ×8 scale | `StampLabel` (`lib/core/widgets/stempel.dart`), labels from the l10n files |
| `tickets/ticket_surface_<light\|dark>.png`, `ticket_free_slot_<light\|dark>.png`, `ticket_course_<colour>.png` (8) | 1440×320 | `Ticket` / `TicketBorder` (`stempel.dart`), empty stub and body: shape only |
| `perforation/dashed_line_<light\|dark>.png`, `tear_line_<light\|dark>.png` | ×4 scale | `DashedLine`, `TearLine` (`lib/core/widgets/tear_line.dart`) |

Notes:
- Stamps are exported at rest (after the thump). Animate the thump in Jitter: scale 145 % →
  100 %, 170 ms, ease-out cubic (BRAND_GUIDE §6).
- The mascot is exported without its bob. Animate it in Jitter: up 2 px (at 44 px size)
  and back, 2 s loop (BRAND_GUIDE §7).
- `TearLine` notches are circles in the page colour, not real holes (in the app the card clips
  them). On a transparent export they show as page-coloured dots; place the line on a card
  over the same page colour (`#DFE5EA` light, `#0E1730` dark).
- To change export sizes, edit the `size`/`pixelRatio` values in the script only.

### Full screens

For whole app screens, the repo already has render scripts that draw real screens with fake
data and the bundled fonts, writing to `build/review/`:
`tool/notes_visual_review_test.dart`, `tool/timetable_visual_review_test.dart`,
`tool/wishlist_visual_review_test.dart`, `tool/suggestion_visual_review_test.dart`,
`tool/work_session_visual_review_test.dart`. Run one with `flutter test tool/<file>`. They
render at 390×844, pixel ratio 1; for sharper trailer frames, raise `pixelRatio` in
`toImage(...)` in a copy of the script. Screens not covered there can be recorded from the
emulator or a phone.

## Not run yet

`tool/trailer_export_test.dart` has not been run, and `flutter analyze` / `flutter test` were
not run. `exports/` stays empty until you run the command above.
