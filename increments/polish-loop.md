# Polish pass (repeated until morning)

All planned increments are finished. This is an extra improvement pass. The runner repeats it until
the time the user set; each pass is committed only if analyze + tests stay green, otherwise it is
reverted automatically — so keep each pass small and safe.

## Do (pick ONE theme per pass, the most valuable one not done yet — check `docs/build-log/polish-*.md`)
Candidate themes, roughly in priority order:
1. Any item still PARTIAL/BLOCKED in `docs/build-log/` or `.autobuild/BLOCKED.md`.
2. Bugs you can find by reading the code of the core loop (onboarding → Today → input → suggestions → reminders).
3. Parser coverage: add 20 more realistic EN/ID/MS sentences students type; fix failures.
4. Visual delight per DESIGN.md: transitions, empty states, mascot expressions, micro-interactions.
5. Accessibility: semantics labels, contrast, focus order, text scale.
6. Calendar: drag a task block to another time in week view (moves it).
7. Performance: avoid rebuilding the whole timeline every minute; memoize engines.
8. Documentation: README sections, code comments for engines, docs/ARCHITECTURE accuracy.

## Rules
- Keep the change focused (one theme). Add/adjust tests for it.
- Before finishing: analyze has zero errors, all tests pass.
- Write `docs/build-log/polish-<N>.md` (N is given in the prompt) with `STATUS: DONE`, theme, changes.
