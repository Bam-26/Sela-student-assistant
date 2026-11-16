# Progress

Last updated: 2026-11-06. Project overview: `docs/SELA-RANGKUMAN.md` and `docs/SPEC.md`.

## Current state
- Design D (`design/d-21st`), 2026-11-06: the "Stempel" restyle covers the shell, Today, Day, Calendar
  (week and month), Money, Wishlist, More, Timetable, Notes, Rules, Settings sections, Onboarding tiles,
  Close the day and the input bar, in light and dark mode. Presentation only; no route or domain logic
  changed. New: `lib/core/widgets/stempel.dart`, `lib/features/today/day_changes.dart`, the
  `todayChanges` string, two test files.
  - Checked: read-through review of every changed file (imports, constructors, test keys and exact
    texts, dark-mode contrast). `flutter pub get` and `flutter gen-l10n` ran.
  - Not checked: `flutter analyze` and `flutter test` were not run (the user runs them). The new tests
    are unproven. 360 dp at text scale 1.3 was reasoned about, not run. Not tried on a phone.
  - Nothing committed.
- Confirmed by the user on 2026-11-03: analyze found no issues and all 642 tests pass. The app hasn't been checked on a phone. Nothing from this pass is committed.
- Details: `docs/build-log/coding-pass-2026-11-03.md`.

## Next steps
0. Design D: run `flutter analyze` and `flutter test`, then look at Today, Calendar and Money on a
   phone in light and dark mode. Commit when they pass.
1. Try the app on a phone: keyboard, mascot moods, income, the daily line.
2. Commit a checkpoint before the redesign (the user's call).
3. Deploy `vercel/` and add `NLT_API_KEY` there.
4. After deploying:
   - Generate the bundled verses: `dart run tool/generate_nlt_verses.dart https://…/api/verse`, and read the printed text.
   - Check the cache: call one verse twice with `curl -I`, and look for `x-vercel-cache: HIT` on the second call.
   - Decide whether rate limiting is needed (`docs/SECURITY.md`).
5. Redesign the remaining pages in a Sonnet session: `/review-animations`, a new `DESIGN.md`, the launcher icon.

## Workflow files
- Rules: `CLAUDE.md`
- Decisions: `docs/DECISIONS.md`
- Repeated mistakes: `docs/COMMON-MISTAKES.md`
- Security: `docs/SECURITY.md`
- Later ideas: `docs/IMPROVEMENTS.md`

## Next (decided 2026-11-06, design/d-21st, not built yet)
- Nav: Notes tab at the far right instead of More; Today gets a three-line menu (Timetable, My Rules, Settings).
- Wishlist Bought: delete immediately + Undo, expense logged when there is a price; drop the confirm dialog and Bought section.
- Remove estimates (suggestion engine, `estimateMinutes` use, preview "Takes" field).
- "Asking AI" state on the Sela card and the parse preview.
- Open questions: Unscheduled = undated to-dos?; delete-by-typing yes/no.
- Not now: Calendar Day mode, collapsed empty hours row. Do not merge 119eb54.

## BYOK (bring your own key) — 2026-11-16
- Stage 1 done (not verified on a phone): key store, provider choice in settings, AI & Voice screen with pickers and key/custom sheets.
- Next: stage 3 phone voice (mic button, permission, listening state), stage 4 voice AI (ElevenLabs + meter, OpenAI/Groq/custom, fallback), stage 5 number words + privacy text in Terms.
- Stage 2 done (not verified with real keys): text AI calls for Gemini, OpenAI, OpenRouter, Claude and custom; Test button; KEY INVALID / USED UP; requests-today count (in memory).
- Voice AI choice still changes Settings only (stages 3-4).
- To verify by hand: add a real key, tap Test, then type a line Sela does not understand.
