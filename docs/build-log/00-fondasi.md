STATUS: DONE

## What was built
- `pubspec.yaml`: name/description, packages for this and the next increments (flutter_riverpod 3,
  go_router, intl, flutter_localizations, uuid, drift + drift_flutter + path_provider, html;
  dev: build_runner, drift_dev), `generate: true`, Plus Jakarta Sans font.
- Clock abstraction (`Clock`, `SystemClock`) + `clockProvider`; `FakeClock` test helper.
- Theme: DESIGN.md tokens (light/dark), radii/spacing, course palette with tint + on-color and
  WCAG contrast helpers, full `ThemeData` (text scale, cards r20, pill inputs/buttons/chips,
  NavigationBar with brandSoft pill indicator, bottom sheets).
- Localization (EN + ID) via gen-l10n: tab names, greetings by time of day (plain and with name),
  empty-state lines, More entries, mascot label. `greetingFor()` + `DayPeriod`.
- `SelaMascot` CustomPainter (morning/day/focus/night faces & colors, 28/44/96 sizes, 2 s / 2 px
  idle bob disabled under `MediaQuery.disableAnimations`), `SelaMood.forTime`.
- Shared `EmptyState` and `PlaceholderScreen` widgets.
- App shell: `SelaApp` (MaterialApp.router, light/dark, l10n), go_router with
  `StatefulShellRoute.indexedStack` and 5 tabs (Today, Calendar, Someday, Money, More).
  Today shows greeting + big date + mascot + empty state; other tabs show placeholders;
  More lists Notes, My Rules, Timetable, Settings (placeholder pages).
- `main.dart` with ProviderScope; analysis_options with stricter lints; dart_test.yaml (`db` tag);
  README placeholder. `.gitignore` already ignored `.autobuild/` and build outputs.

## Files/areas touched
pubspec.yaml, l10n.yaml, analysis_options.yaml, dart_test.yaml, README.md, assets/fonts/,
lib/main.dart, lib/app.dart, lib/core/{clock,providers,greeting,router}.dart,
lib/core/theme/*, lib/core/l10n/*, lib/core/widgets/*, lib/features/*/screens/*,
test/helpers/*, test/core/*, test/features/app_shell_test.dart, docs/DECISIONS.md.
Removed the default counter test (test/widget_test.dart).

## Tests added
- `SelaMood.forTime` boundaries (04:59, 05:00, 10:59, 11:00, 16:59, 17:00, 00:00) and `DayPeriod`.
- Course palette: cycling, WCAG reference values, on-color contrast ≥ 4.5 on every tint (light and dark surfaces).
- Mascot renders in every mood × size; no animation with disableAnimations; semantic label.
- App boots with 5 tabs; each tab shows its placeholder; More entries open their pages; ID locale + night mood.

## Decisions made
See docs/DECISIONS.md entries tagged [00-fondasi] (shell route type, font, l10n output, versions,
providers, greeting periods, dark brandSoft, tint formula, features/more).

## Known gaps / TODO for later increments
- No database yet (increment 01): `main.dart` does not open Drift; build_runner currently generates nothing in lib/.
- Greeting is not personalised yet (name comes from settings in 01/onboarding).
- Locale/theme mode follow the device; settings-driven override comes later.
- Placeholder screens to be replaced by real features.
