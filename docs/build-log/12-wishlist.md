STATUS: PARTIAL

`flutter analyze` and `flutter test` were not run, as this run's rules forbid them, so neither is verified. The code is complete; only verification is missing. `flutter gen-l10n` and `build_runner` did run successfully.

## What was built
- Someday tab replaced by Wishlist: All / Things / Activities filter, starred-first sorting, total of unbought things, collapsed "Bought" section (30 days).
- Thing and Activity kinds on `ItemType.someday`, with price, link, star and bought date. Drift schema v2 with migration.
- Bought flow (optional prefilled expense), Plan it flow (event or task), swipe-to-delete with Undo, wish editor.
- Local parser cues for things and activities, including links and places. Gemini prompt and schema return `wishKind`, price, `link`, `place`.
- Preview card shows kind, price and link chips.

## Files/areas touched
- Domain: `entities/item.dart`, `engines/wishlist.dart`, `engines/item_actions.dart`, `engines/item_draft.dart`, `engines/suggestion_engine.dart`, `parsing/*`.
- Data: `db/tables.dart`, `db/database.dart`, `db/mappers.dart`, `services/gemini_ai_service.dart`.
- UI: `features/wishlist/` (new), `features/someday/` (removed), `features/input/`, `features/items/providers.dart`, `features/money/widgets/expense_editor_sheet.dart`, `features/suggestions/providers.dart`, `core/router.dart`, `core/widgets/pickers.dart`, l10n.

## Tests added
- Parser cue tests (`local_parser_test.dart`), AI wish fields (`smart_parse_test.dart`), v1 to v2 migration and backup (`drift_repositories_test.dart`).
- `test/features/someday/someday_screen_test.dart` moved and rewritten as `test/features/wishlist/wishlist_screen_test.dart`; `app_shell_test.dart` adjusted.
- None of these have been run.

## Decisions made
See the `[12-wishlist]` lines in `docs/DECISIONS.md`.

## Known gaps / TODO for later increments
- Run `flutter analyze` and `flutter test`, then change this file to `STATUS: DONE` if both pass.
- Check the v1 to v2 migration on a device with an existing install.
- Links are not openable (no `url_launcher`).
- No widget tests yet for the Bought flow, the wish preview chips, or the `wishlistView` engine.
