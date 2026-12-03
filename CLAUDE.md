# Sela — project rules for Claude Code

You are building **Sela**, a Flutter app: a personal assistant for university students that
combines notes, tasks, a class timetable that understands replacement/cancelled classes,
a custom calendar, light expense logging, and an assistant character called **Sela**.

This repository is built **unattended, overnight**, one increment at a time, by a script
(`scripts/run-overnight.ps1`). Nobody is watching. There is no human to answer questions.

## How you work in this repo

1. Read these before writing code (every run):
   - `docs/SPEC.md` — what the product does (source of truth for behaviour)
   - `docs/ARCHITECTURE.md` — layers, folders, packages, patterns
   - `docs/DESIGN.md` — visual identity and Sela's voice
   - `docs/DECISIONS.md` — decisions already made; follow them
   - `docs/build-log/*.md` — summaries of increments already finished
2. The script gives you ONE increment (`.autobuild/current-prompt.md`). Do that increment
   completely. Do not start the next increment's scope, except tiny groundwork it obviously needs.
3. **Never ask questions.** When something is ambiguous, pick the most reasonable option,
   implement it, and append the decision to `docs/DECISIONS.md` (one line: date, increment,
   decision, reason). Future runs must follow it.
4. Verify your own work before finishing — these commands must pass:
   - `flutter pub get`
   - `dart run build_runner build --delete-conflicting-outputs` (once build_runner is a dependency)
   - `flutter analyze --no-fatal-infos --no-fatal-warnings` → zero **errors**
   - `flutter test` → all tests pass
   If something fails, fix it. Do not delete or skip tests to make them pass, unless the
   test is genuinely wrong (then say so in the summary).
5. When the increment is complete, write `docs/build-log/<ID>.md` (ID is given in the prompt):
   ```
   STATUS: DONE
   ## What was built
   ## Files/areas touched
   ## Tests added
   ## Decisions made
   ## Known gaps / TODO for later increments
   ```
   Only write `STATUS: DONE` when analyze + test really pass. If you cannot finish, write
   `STATUS: PARTIAL` and explain exactly what is missing and why.

## Hard rules

- Do **not** edit: `scripts/`, `increments/`, `test/fixtures/`, `MULAI-DI-SINI.md`, this file's
  "Hard rules" section. You may append to `docs/DECISIONS.md` and improve other docs.
- Do **not** run `git push`, `git reset`, or change git config. Script otomatis tidak boleh commit; run manual boleh commit sekali di akhir.
- Stay inside this project folder. Never touch files elsewhere on the machine.
- Never delete the user's data or folders outside the repo. No global installs except
  `dart pub global activate` for dev tools if truly needed.
- Tests must not use the network. Mock/fake anything that would (AI, notifications, fonts).
- No real secrets in the repo. There is no Firebase: AI uses the user's own key, stored on the device (see DECISIONS 2026-12-01 firebase-removal).
- Keep Android as the primary target. Do not add platform folders other than android/ios.
- Prefer small, readable files (< ~300 lines). Domain logic in pure Dart with unit tests.
- UI strings go through localization (English + Bahasa Indonesia). No hard-coded UI text.
- If a package version conflict blocks you, choose compatible versions and note it in DECISIONS.

## Definition of done (every increment)

- Feature works end-to-end in the app (not just in domain code), unless the increment says otherwise.
- Analyze has zero errors; all tests pass.
- New domain logic has unit tests; new screens have at least one widget test.
- Summary file written.

## Manual sessions

These apply when the user is working with you directly, not during overnight runs.

- **Scope:** change only what was asked. If another file needs changing, say why. Ask before anything beyond the request.
- **Read-only:** when asked a question or for analysis, answer without editing or running fixes.
- **Plan first:** for big or risky work, state the plan and the files before writing code. Split large features into small steps.
- **Root cause:** find the cause before changing code, using real errors, logs and data. If a fix fails twice, stop and re-evaluate.
- **Checkpoints:** suggest a commit before big changes. Commit only when the user says so.
- **Verification:** the user runs `flutter analyze` and `flutter test`. Say plainly what has not been run, and never write `STATUS: DONE` before they confirm it passed.
- **Reuse:** use existing components, tokens and patterns before adding new ones. Keep responsibilities in separate small files.
- **Library docs:** check the official docs for the installed version when an API may have changed, not only memory.
- **Review findings:** give the file and line, the evidence, the risk, and how to verify the fix.
- **Security:** follow `docs/SECURITY.md`. Secrets stay out of the app, the repo and chat.
- **Keep the notes current:** `docs/PROGRESS.md` (state and next steps), `docs/COMMON-MISTAKES.md` (add repeated mistakes), `docs/DECISIONS.md`, `docs/IMPROVEMENTS.md` (later ideas). Read them at the start of a session.
