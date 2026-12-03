STATUS: PARTIAL

## What was built
- Reviewed the local stage 4 voice flow and added explicit cancellation to avoid uploading a clip just because its screen closed or Today became inactive. Cancellation also handles app pause and late transcription results.
- Number-word parsing for cued times, durations and money (English, Indonesian and Malay); half-hours, decimal amounts and large amounts. Original text is retained for titles and matched spans; note bodies, links and tags are protected.
- Voice-engine Test with a draft/saved key, a real short recording (5 s max), transcript/error display, no saved planning item, and required custom model validation.
- Terms & privacy page reachable from Settings → About and AI & Voice.
- Repeated phone-recognition sessions keep functioning: installed speech_to_text 7.5.0 only registers initialization status/error callbacks once, so callbacks must finish the current session rather than capture the first generation.

## Files/areas touched
`domain/parsing` (spoken numbers, source mapping and local parser), voice interfaces/services, smart input lifecycle, settings key/engine sheets, voice test widget, privacy page, EN/ID ARBs and generated localizations, progress/decisions/security/planning notes.

## Tests added
- `test/domain/parsing/spoken_numbers_test.dart`: times, half-hours, money, decimals, wishlist price/intent, duration, source spans, prose/count/note/link/tag guards.
- `test/data/services/cloud_voice_input_test.dart`: unsent cancellation, cancellation during a read or in-flight upload, empty recording.
- `test/features/settings/voice_engine_test.dart`: draft key, transcript without saving, discard on close, required custom model, exhausted quota.
- `test/features/settings/terms_screen_test.dart`: About navigation and localized storage/text/voice/quota sections.
- `test/features/input/cloud_voice_test.dart`: leave Today while recording and ensure no upload after the recording limit.

## Checks performed
- `dart format` passed for touched Dart files.
- `flutter gen-l10n` passed.
- `git diff --check` passed (Git reports existing LF/CRLF conversion notices).
- Source review of the installed speech plugin and Flutter navigation APIs.

## Known gaps / TODO
- NOT run: `flutter analyze`, `flutter test`, build, phone session, or live-key/provider requests. Manual-session rules leave analyze/test to the user. New tests are unproven until those checks pass.
- Check a 360 dp phone at text scale 1.3, both themes, microphone permission, second/third phone listening sessions, voice Test for a real key, quota fallback, and background/tab/sheet cancellation.
- The historical cloud quota test failed before the previous retry-hint change; its current result is still unknown.
- Parser number words are heuristic and cue-based, not a full speech grammar. Review the preview, particularly ambiguous hours and unrecognized speech.
- No commit made.
