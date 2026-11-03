# Progress

Last updated: 2026-11-03. Project overview: `docs/SELA-RANGKUMAN.md` and `docs/SPEC.md`.

## Current state
- Confirmed by the user on 2026-11-03: analyze found no issues and all 642 tests pass. The app hasn't been checked on a phone. Nothing from this pass is committed.
- Details: `docs/build-log/coding-pass-2026-11-03.md`.

## Next steps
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
