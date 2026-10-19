# Increment 06 — Smart input: local parser + AI service + expense quick-log

## Do
1. `lib/domain/parsing/`: `ParseResult` (type: task|event|note|someday|expense|classExtra|classCancel,
   title, date, start, end, dueAt, estimateMinutes, venue, courseId, amountMinor, currency, category,
   tags, confidence, matchedSpans for highlighting). `LocalParser(clock, courses, settings)` split into
   small helpers (relative dates, weekday names EN/ID/MS, explicit dates, times & ranges, venue,
   money, durations, type cues, course matching). Implement everything in SPEC F6.
2. `AiService` interface (domain/services): `Future<ParseResult?> parse(String text, ParseContext ctx)`
   and `Future<List<String>> interpretRules(String markdown)` (used later). Implementations:
   - `DisabledAiService` (returns null),
   - `GeminiAiService` using `firebase_ai` (`FirebaseAI.googleAI().generativeModel(...)`, JSON response
     with schema; model id from `core/ai_config.dart`; timeout 8 s; any error → null).
   - Add `firebase_core` + `firebase_ai`. Create placeholder `lib/firebase_options.dart` whose
     `currentPlatform` throws `UnsupportedError('Run flutterfire configure')`. `main.dart` tries
     `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` in try/catch → picks the
     AI service. Provide `aiStatusProvider` (notConfigured | ready | disabledByUser).
   - Android: whatever minimal config firebase needs to compile WITHOUT google-services.json
     (do NOT add the google-services Gradle plugin yet — note in DECISIONS that the user adds it with
     `flutterfire configure`).
3. Input bar on Today becomes real: text field → parse on submit (debounced live preview while typing
   is a plus) → **preview card** with chips (type, date, time, venue, course, amount) each tappable to
   edit → Save writes to the right repository (expense → ExpenseRepository, classExtra/classCancel →
   ClassException, others → items). Enter saves directly if confidence ≥ 0.8.
   Matched spans highlighted in the preview.
4. "Sela didn't get it" path: if confidence < 0.6 and AI unavailable, preview defaults to Task and says so.
5. Settings: AI toggle + status text ("AI not configured yet — see README").

## Tests (≥ 60 parser cases, table-driven, FakeClock fixed at Mon 2026-10-19 10:00)
Must include (expected values in the test):
- "besok jam 2 kelas pengganti Software Testing di A3-204" → classExtra or event (if no matching course),
  date 2026-10-20, 14:00, venue A3-204.
- "kumpul laporan FYP jumat" → task due 2026-10-23.
- "ide: fitur filter wifi buat CafeGo" → note, title "fitur filter wifi buat CafeGo".
- "makan 15rb" (currency IDR) → expense 15000 food; "grab 8.5" (MYR) → 850 minor, transport;
  "RM12 lunch" → 1200 food; "kopi 4,50" → 450 food.
- "mau coba cafe Y nanti" → someday.
- "Data Mining batal rabu" (with Data Mining course) → classCancel for Wednesday occurrence.
- "meeting 10-12 sabtu @library" → event Sat 2026-10-24 10:00–12:00, venue library.
- "tomorrow 9am gym" → event 09:00; "esok pukul 8 malam" → 20:00; "jam 14.30" → 14:30; "2pm-4pm".
- "submit report next friday 2 jam" → task due 2026-10-30, estimate 120.
- "25/10 presentation" → date 2026-10-25; "Oct 31 deadline essay" → task due 2026-10-31.
- Gibberish → task, confidence < 0.6.
- AI fallback: with FakeAiService returning a result, low-confidence input uses AI result; with AI
  throwing → local result kept.
- Widget: typing in input bar shows preview card; Save creates item; expense goes to money repo.

## Out of scope
Suggestions, notifications, money screen.
