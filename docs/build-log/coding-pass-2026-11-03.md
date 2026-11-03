STATUS: DONE

Confirmed by the user on 2026-11-03: analyze found no issues and all 642 tests pass. Not checked yet: the app on a phone, the live APIs, and the bundled NLT text, which stays empty until the function is deployed.

## What was built
- All agreed copy. The app is English only, with no language setting.
- Onboarding: privacy row, outlined "More", briefing explanations, daily inspiration choice (also in Settings).
- Daily quote or verse on Today, locked per local day, with NLT through a Vercel function and verses kept on the device.
- Income in the parser, preview, Money, Gemini prompt and backups.
- Everyday Indonesian and English words in the parser, including `1000rm`.
- Seven new mascot moods, wired to Today, input, Close the day, empty and error states.
- Keyboard closes on outside tap; Today no longer overflows with the keyboard open.

## Files/areas touched
`lib/core` (l10n, theme, mascot, config), `lib/domain` (parsing, entities, engines, services), `lib/data` (db schema v3, inspiration source and store), `lib/features` (input, money, onboarding, settings, today, briefing, inspiration, notes, timetable, wishlist), `android/app/src/main/AndroidManifest.xml` (INTERNET), `vercel/`, `docs/`.

## Tests added
`daily_inspiration_engine_test`, `everyday_words_test`, `money_income_test`, `hide_with_keyboard_test`, `today_coding_pass_test`, `inspiration_picker_test`. Existing tests updated for new strings, schema version and moods.

## Decisions made
See the `[coding-pass]` lines in `docs/DECISIONS.md`.

## Known gaps / TODO for later increments
- Not verified: analyze, tests, the running app, and the real NLT and ZenQuotes responses. The NLT HTML clean-up in `vercel/api/verse.js` is written from the API's documented shape, not checked against a live answer.
- The user read the ZenQuotes and NLT terms and judged them fine; not checked by Claude.
- Redesign of the remaining pages (next design session). Future ideas: `docs/IMPROVEMENTS.md`.
