# Sela — Design System (MASTER)

Generated with the **ui-ux-pro-max** skill on 2026-11-03 and reconciled with `docs/DESIGN.md`.
Page-specific overrides go in `design-system/sela/pages/<page>.md`.

## 1. Direction
- Product: student planner / personal assistant, mobile (Flutter, Android first).
- Style: Flat Design (skill match) — 2D, bold color as meaning, soft 1px borders, one subtle
  shadow level only for floating card/input. Matches DESIGN.md "quiet canvas, loud accents".
- Typography: **Plus Jakarta Sans** — the skill's own pick for friendly productivity apps, already
  bundled. Scale stays as in DESIGN.md (display 32/700 … caption 12/400).

## 2. Color decision
The skill's generic palette for this query was teal `#0D9488` + orange. **Not adopted**: Sela
already has an established brand (indigo `#5B5BD6`, mascot, launcher icon). Tokens stay as in
DESIGN.md. Contrast checked (WCAG):

| Pair | Ratio | Result |
|---|---|---|
| white on brand `#5B5BD6` (light) | 5.37 | pass |
| brand on background `#FBF8F3` | 5.07 | pass |
| inkMuted `#6B6878` on background | 5.11 | pass |
| white on dark brand `#8B8BF0` | 2.98 | **fail** → use `#16151D` (6.08) |
| dark inkMuted `#A09DB0` on dark bg | 6.85 | pass |

## 3. Rules applied (from the skill's priority list)
1. Accessibility: text contrast ≥ 4.5:1; Semantics labels on icon-only buttons and compact cells;
   status never conveyed by color/strike-through alone.
2. Touch: targets ≥ 48 dp (Android), ≥ 8 dp spacing; loading/busy feedback on save.
3. Style: Material outline icons, never emoji as icons; one style everywhere.
4. Layout: works at 360 dp and text scale 1.3; content scrolls, actions pinned bottom.
5. Forms: visible labels (no placeholder-only), helper text near the field, sensible defaults,
   group 2–3 related questions per screen, progress shown as "Step n of N".
6. Onboarding: Skip and Back always available; explain value before asking for data;
   avoid complex onboarding (skill anti-pattern).
7. Motion: 150–300 ms, meaningful, respects `MediaQuery.disableAnimations`.

## 4. Pre-delivery checklist
- [ ] No emoji icons
- [ ] Contrast pairs above pass in light and dark
- [ ] Touch targets ≥ 48 dp
- [ ] Reduced motion respected
- [ ] 360 dp + text scale 1.3 without overflow (EN + ID)
- [ ] Every interactive element has a semantic label
