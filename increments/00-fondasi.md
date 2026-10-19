# Increment 00 — Foundation

The Flutter project was just created by the runner (`flutter create`), with `android/` and `ios/`.
Turn it into Sela's skeleton.

## Do
1. `pubspec.yaml`: name `sela`, description, add the packages from ARCHITECTURE.md that this and
   the next increments need (riverpod, go_router, intl, flutter_localizations, uuid, drift +
   drift_flutter/sqlite3_flutter_libs + path_provider, build_runner + drift_dev (dev), html).
   Leave AI/notifications/file_picker for their increments.
2. Folder structure exactly as ARCHITECTURE.md (create the folders you use now).
3. `core/clock.dart` (Clock interface, SystemClock) and `test/helpers/fake_clock.dart`.
4. Theme: `core/theme/tokens.dart` (all DESIGN.md tokens, light + dark), `course_palette.dart`
   (8 colors + helpers: tint, on-color text), `app_theme.dart` (ThemeData for light/dark using tokens,
   rounded shapes, input decoration, chips, bottom nav style).
5. Font: download Plus Jakarta Sans TTF(s) into `assets/fonts/` (see DESIGN.md source; try e.g.
   `curl -L -o assets/fonts/PlusJakartaSans.ttf https://github.com/google/fonts/raw/main/ofl/plusjakartasans/PlusJakartaSans%5Bwght%5D.ttf`
   and include OFL.txt). Register in pubspec. If download fails → default font + DECISIONS entry.
6. Localization: gen-l10n with `l10n.yaml`, `lib/core/l10n/app_en.arb` + `app_id.arb`; add the strings
   needed for the shell (tab names, greetings by time of day in both languages).
7. `core/widgets/sela_mascot.dart`: CustomPainter mascot with moods (morning/day/focus/night),
   sizes, idle bob animation (disabled when `MediaQuery.disableAnimations`). Plus `SelaMood.forTime(DateTime)`.
8. App shell: `app.dart` + `core/router.dart` with go_router, bottom navigation (Today, Calendar,
   Someday, Money, More) using a ShellRoute; each tab a placeholder screen with an empty state
   (mascot + localized line). "More" lists: Notes, My Rules, Timetable, Settings (placeholders).
9. `main.dart`: ProviderScope, runs app. Keep bootstrap small; DB comes next increment.
10. `analysis_options.yaml`: flutter_lints + a few stricter rules (prefer_const, always_declare_return_types…),
    exclude generated files (`**/*.g.dart`).
11. `dart_test.yaml` with tag `db` declared.
12. `.gitignore`: make sure `.autobuild/` and build outputs are ignored (append, keep Flutter defaults).
13. README.md: replace the default with a short placeholder (title, one-paragraph pitch, "built incrementally").

## Tests
- `SelaMood.forTime` boundaries (04:59 night, 05:00 morning, 11:00 day, 17:00 night).
- Course palette: on-color text has contrast ≥ 4.5 against tint (compute luminance).
- Widget test: app boots, bottom nav shows 5 tabs, tapping each shows its placeholder.
- Widget test: mascot renders in all moods without exceptions.
- Delete the default counter test.

## Out of scope
Database, real screens, parser, notifications, AI.
