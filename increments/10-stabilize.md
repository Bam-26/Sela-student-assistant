# Increment 10 — Stabilize & review

Act as a strict senior reviewer of this whole codebase, then fix what you find.

## Do
1. Read `docs/build-log/*.md` and `.autobuild/BLOCKED.md` (if present). Finish anything marked PARTIAL or
   listed as a gap that belongs to SPEC v1. Priority: things that block the core loop
   (onboarding → import → Today → input → suggestion → reminders).
2. Walk the main flows in widget tests end-to-end (one "journey" test): fresh install → onboarding
   with fixture timetable → Today on a Saturday shows SWE407 → type "besok jam 2 rapat di A3-204"
   → saved → appears on tomorrow's Day page → suggestion "Put it here" works.
3. Fix all analyzer warnings (not only errors). Remove dead code and TODOs that are done.
4. Check `flutter test --coverage` if lcov is available; add tests where domain coverage < 80%.
5. Android sanity: `android/app/build.gradle(.kts)` minSdk ≥ 23 (or what plugins require), app label
   "Sela", application id `com.gartt.sela`, notification icon, adaptive launcher icon drawn simply
   (vector drawable of the mascot shape in brand color) — no external generator needed.
6. Update README "Known limitations" honestly.

## Done when
Analyze has zero errors AND zero warnings, all tests green, journey test passes.
