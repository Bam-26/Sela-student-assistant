# Experiment rules: design/d-21st

## Identity
- Branch: `design/d-21st`
- Worktree: `C:\dev\sela-d-21st`
- Starts from: `design/baseline` (commit 183b6d4). Do not rebase or merge onto anything else.

## Objective
Explore one complete visual redesign of Sela, guided by 21st.dev components and patterns chosen by the user.

## Allowed reference materials
- This worktree only: the code, `docs/SPEC.md`, `docs/ARCHITECTURE.md`, `docs/DESIGN.md`, `docs/DECISIONS.md`, `CLAUDE.md`, and `.claude/skills/` as they are in the baseline.
- 21st.dev components and patterns the user places in this worktree (e.g. `design-references/`).
- Design assets or specs created inside this worktree.

## Forbidden
- Reading, diffing, importing, copying or cherry-picking from any other `design/*` branch, `redesign-sonnet`, `master`, or any other worktree directory (`C:\dev\sela`, `C:\dev\sela-*`).
- Running `git log`, `git diff`, `git show`, `git checkout` or `git merge` against those branches.
- Shared or generated design specs that other experiments also read or write.
- `git push`, `git reset`, git config changes, and editing `scripts/`, `increments/`, `test/fixtures/`.

## Functional constraints
- Keep every planner feature, data model, route and piece of business logic from the baseline working.
- Change presentation only: theme, layout, widgets, motion, copy tone. Domain code stays as it is unless a UI change strictly needs a small adapter.
- UI strings stay in localization (English and Bahasa Indonesia). Android stays the primary target.

## Validation
- `flutter pub get`, then `flutter analyze --no-fatal-infos --no-fatal-warnings` with zero errors.
- `flutter test` all passing, with no tests deleted or skipped to make them pass.
- Text scale 1.3 and a 360 dp wide screen show no overflow on Today, Calendar and Money.
- Record what was checked, and what was not, in `docs/PROGRESS.md`.
