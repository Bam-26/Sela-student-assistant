# Increment 09 — Money screen, settings complete, portfolio README

## Do
1. Money tab (SPEC F11): totals row (today / week / month) as playful stat cards, by-category horizontal
   bars (custom painted, category colors), list grouped by day with swipe-to-delete and tap-to-edit,
   "+" quick add. Currency formatting via intl with the settings currency.
2. Settings complete (SPEC F14): everything listed, incl. export backup (share_plus JSON file),
   import backup (file_picker), reset data (double confirm), AI section, about (version, licenses).
3. Polish pass across screens: consistent paddings (8-pt grid), empty states, loading/error states for
   async providers, haptics on key actions, reduced-motion respected, text scale 1.3 no overflow on Today,
   Calendar, Money (fix overflows found by widget tests with `tester.binding.platformDispatcher.textScaleFactorTestValue`).
4. README.md for the portfolio (English): pitch, feature list, screenshots placeholders
   (`docs/screenshots/README.md` explaining how to capture), architecture diagram (mermaid), the
   incremental process (table of increments with one line each), key engineering decisions (local-first,
   hybrid parser + Gemini fallback, replacement-aware recurrence, rowspan-aware importer, custom calendar),
   how to run, how to configure Firebase AI Logic (steps: create Firebase project on Spark plan, enable
   AI Logic with Gemini Developer API, `dart pub global activate flutterfire_cli`, `flutterfire configure`,
   add google-services plugin if needed, update model id in `core/ai_config.dart`), testing instructions.
5. `docs/FIREBASE_SETUP.md` with the same Firebase steps in more detail (Indonesian is fine for this file).

## Tests
- Money aggregation (pure Dart): totals across day/week/month boundaries, categories.
- Widget: money screen shows totals from fake repo; delete updates totals.
- Widget: text scale 1.3 on Today/Calendar/Money — no overflow exceptions.
- Backup export/import via settings (with fake file services).
