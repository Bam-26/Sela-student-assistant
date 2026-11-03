STATUS: DONE

The user ran `flutter analyze` and `flutter test` on the first wishlist commit: 551 tests passed. The follow-up fix commit (links, back in the plan picker, import order) came after that run and has not been analyzed or tested yet.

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
- The follow-up commit adds two tests to `wishlist_screen_test.dart` (back in the plan picker, link failure snackbar); these have not been run yet.

## Decisions made
See the `[12-wishlist]` lines in `docs/DECISIONS.md`.

## Known gaps / TODO for later increments
- Run `flutter analyze` and `flutter test` on the follow-up commit.
- Check the v1 to v2 migration on a device with an existing install.
- No widget tests yet for the Bought flow, the wish preview chips, or the `wishlistView` engine.
