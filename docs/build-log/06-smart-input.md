STATUS: DONE

## What was built
- **Local parser** (`lib/domain/parsing/`, pure Dart): `ParseResult` (type task/event/note/someday/
  expense/classExtra/classCancel, title, date, start/end, dueAt, estimate, venue, courseId,
  amountMinor, currency, category, tags, confidence, matchedSpans, origin) and
  `LocalParser(clock, courses, settings)` split into helpers: `date_parser` (today/besok/esok/lusa,
  "in 3 days"/"2 hari lagi", EN/ID/MS weekdays, next week/minggu depan, `25/10`, `25 Okt`,
  `Oct 31`, `tanggal 28`), `time_parser` (`jam 2`, `jam 14.30`, `pukul 9`, `2pm`, `14:00`, ranges,
  pagi/siang/sore/malam, bare 1–7 → afternoon), `venue_parser` (`di`/`at`/`@`, room tokens),
  `money_parser` (rb/ribu/k/RM/Rp/decimals, spend cues, categories), durations, type cues,
  `course_matcher` (code or distinctive title words), `text_scan` (span claiming), `vocab`.
- **AI**: `AiService` interface (`parse`, `interpretRules`), `DisabledAiService`,
  `GeminiAiService` (firebase_ai, JSON schema output, `AiConfig` model id, 8 s timeout, any error →
  null). `smartParse` pipeline: AI only when confidence < 0.6 and AI enabled + available.
  Placeholder `firebase_options.dart`; `main.dart` tries `Firebase.initializeApp` and overrides
  `firebaseReadyProvider`; `aiStatusProvider` (notConfigured | ready | disabledByUser).
- **Today input bar** (`lib/features/input/`): debounced live preview (300 ms) → preview card with
  highlighted matched spans and tappable chips (type, date, time, venue, course, amount) with editors;
  Save writes to items / ExpenseRepository / ClassException (extra or cancelled occurrence);
  Enter saves directly when confidence ≥ 0.8; "Sela didn't get it" note when it falls back to Task.
- **Settings**: AI toggle + status text ("AI not configured yet — see README").
- README: "AI (optional)" setup section.

## Files/areas touched
lib/domain/parsing/*, lib/domain/services/ai_service.dart, lib/data/services/{disabled,gemini}_ai_service.dart,
lib/core/{ai_config,providers}.dart, lib/firebase_options.dart, lib/main.dart, lib/features/input/*,
lib/features/today/{screens/today_screen,widgets/today_sections}.dart, lib/features/items/widgets/item_editor_sheet.dart,
lib/features/settings/screens/settings_screen.dart, l10n ARB (en/id) + generated, pubspec, README, DECISIONS.

## Tests added
- `test/domain/parsing/local_parser_test.dart`: ~85 table-driven cases (FakeClock Mon 2026-10-19 10:00),
  including every example required by the increment.
- `test/domain/parsing/parse_outcome_test.dart`: result → item/expense/class exception mapping.
- `test/domain/parsing/smart_parse_test.dart`: AI fallback (AI used for low confidence, AI throwing /
  null / timing out → local kept, confident input never calls AI, disabled AI, unknown course ids, JSON schema, aiStatusOf).
- `test/features/input/smart_input_test.dart`: preview on typing + Save creates item, expense → money repo,
  Enter auto-save, "didn't get it", AI answer used, chip editing, class cancel, missing-time problem.
- `test/features/settings/settings_screen_test.dart`: AI status/toggle.

## Decisions made
See DECISIONS.md entries tagged [06-smart-input] (Firebase placeholder/no gms plugin, pipeline rules,
parser date/time/money rules, save routing).

## Known gaps / TODO for later increments
- Firebase is not configured: the user runs `flutterfire configure` and adds the google-services plugin (README).
- `interpretRules` is implemented but unused until My Rules (F8).
- The Gemini service itself is not unit-tested against the real SDK (no network in tests); the pipeline is tested with a fake.
