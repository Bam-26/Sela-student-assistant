# Increment 11 — Onboarding redesign + UI/UX fixes

Read first: `CLAUDE.md`, `docs/SPEC.md` (F1), `docs/DESIGN.md`, `docs/DECISIONS.md`,
`design-system/sela/MASTER.md`. Follow every existing decision unless this file overrides it.
Design rules for this increment come from the **ui-ux-pro-max** skill (see MASTER.md §3).

## Why

The user ran the app for the first time. Feedback:
1. Onboarding has 8 screens with one question each — it feels long ("Next, one question, Next…").
2. The first screen does not tell what Sela can actually do.
3. A few rough edges on Today (see part B).

## Part A — Onboarding: 8 screens → 4

Keep the existing draft model, `onboardingDone` save on finish, XMUM import flow
(`pickAndImportXmum` → preview → `TimetableActions.importXmum`), study-day auto-enable,
notification permission request on finish, and the router gate. Only the screen structure changes.

### Screen 1 — "Hi, I'm Sela!" (what Sela does)
- Mascot 96 (idle bob), headline, one subline.
- A list of **4 feature rows**, each = 40 px tinted icon circle (course palette colors, outline
  Material icon, NOT emoji) + bold title + one muted line:
  1. **Today at a glance** — classes with rooms, free gaps and deadlines on one timeline.
  2. **Knows class changes** — cancelled, moved, new room or replacement class, just for that week.
  3. **Just type it** — "submit FYP report Friday", "grab 8.5": Sela files it as a task, event, note or expense.
  4. **Uses your free time** — suggests what fits a gap, sends a morning briefing and tomorrow's summary.
- Small reassurance line: "Free, works offline, your data stays on this phone."
- Primary button "Let's set up (1 min)". Text button "Restore from backup" (reuses the
  existing backup import; on success go straight to Today).
- Indonesian copy:
  - Hari ini sekilas — kelas lengkap dengan ruangan, waktu kosong, dan deadline dalam satu timeline.
  - Paham perubahan kelas — batal, pindah, ganti ruang, atau kelas pengganti, cukup untuk minggu itu.
  - Ketik aja — "kumpul laporan FYP jumat", "grab 8.5": Sela yang memilah jadi tugas, acara, catatan, atau pengeluaran.
  - Pakai waktu kosongmu — Sela menyarankan apa yang muat di celah waktu, kirim briefing pagi dan ringkasan besok.
  - Gratis, bisa offline, datamu tetap di HP ini.

### Screen 2 — "About you" (3 questions)
- Name (TextField with a visible label, not placeholder-only; optional).
- Study days: 7 FilterChips Mon–Sun in a Wrap (default Mon–Fri). Helper text:
  "Importing a timetable adds missing days automatically."
- Active hours: two time fields side by side "From 07:00" / "To 23:00" (24 h picker, as now).

### Screen 3 — "Your semester" (2–3 questions)
- Monday of week 1 (date field, Mondays only) + number of weeks (stepper − 14 +), on one row if
  it fits at 360 dp, else stacked.
- Collapsed "More" (ExpansionTile): semester name, break weeks (free text as now).
- Timetable: three option cards — "Import XMUM timetable (.html)", "Add classes later",
  "Skip for now". After a successful import the card shows "✓ 6 courses, 9 classes" with a
  "Change" button. ("Add classes later" keeps today's behaviour: opens Timetable after finish.)

### Screen 4 — "Last touches" (3 questions)
- Morning briefing time + Tomorrow summary time (two time fields on one row).
- Currency picker (existing `CurrencyPicker`).
- Notifications: a short line explaining why + the finish button "Let's go!" requests the
  permission (existing behaviour). Do not block finishing if it is denied.

### Shared behaviour
- Progress: replace the 8 dots with a labelled indicator "Step 2 of 4" + 4 segment bar
  (Semantics label says the same).
- Top-left Back (hidden on screen 1). Screens 2–4: top-right "Skip" = keep defaults for this
  screen and continue (ui-ux-pro-max Onboarding/User Freedom: never force a linear flow).
- Every field already has a default, so Next is never disabled.
- Content scrolls (SingleChildScrollView) with nav buttons pinned in
  `Scaffold.bottomNavigationBar` (keep the snackbar decision). No empty half-screen like the old
  welcome page: content is top-aligned with comfortable spacing.
- Page transition: horizontal slide 250 ms easeOutCubic; instant when
  `MediaQuery.disableAnimations`.
- Touch targets ≥ 48 dp, chips included. All strings in ARB (EN + ID).

## Part B — UI/UX fixes found during the first run

1. **Dark-mode button contrast.** White on dark brand `#8B8BF0` = 2.98:1 (fails 4.5:1).
   In dark mode use `onPrimary` = `#16151D` (6.08:1) for FilledButton, FAB, filled chips and
   anything that sits on `brand`. Light mode stays white (5.37:1).
2. **Greeting at 15:38 says "Good evening".** Change `DayPeriod`: afternoon 11–17,
   evening 17–21, night 21–05 (morning unchanged). Update tests.
3. **Meal suggestion shows the whole gap.** The card said "Free 15:38–23:00 · Time to grab a bite?"
   at 15:38. For meal suggestions show the meal window inside the gap
   (e.g. "18:00–19:00 · Dinner time?", "12:00–13:00 · Lunch time?") and do not offer a meal more
   than 90 minutes before that window starts (show the next task/someday/none instead).
4. **Three "add" entry points on an empty Today** (empty-state button, input bar, "+" FAB).
   Keep the input bar + "+" . In the empty state replace "Add something" with 2–3 tappable
   example chips ("Kumpul laporan jumat", "Makan 15rb", "Kelas besok jam 2 di A3-204")
   that prefill the input bar — this also teaches the "just type it" idea.

## Tests
- Update onboarding widget tests to the 4-screen flow (incl. Skip keeps defaults, Back keeps
  values, import still auto-enables Saturday, restore-from-backup path).
- Text-scale test: add onboarding screens 1–4 at 360×740 dp, scale 1.3, EN + ID, no overflow.
- Unit tests for the new `DayPeriod` ranges and the meal-window suggestion text/timing.
- Contrast test: assert dark `colorScheme.onPrimary` vs `primary` ≥ 4.5.
- `flutter analyze` and `flutter test` green. Journey test still passes.

## Done when
- First launch shows the feature overview, then 3 short question screens.
- All Part B items fixed.
- New entries appended to `docs/DECISIONS.md` with tag `[11-onboarding]`.
- One commit: `feat(onboarding): 4-step onboarding with feature overview + UX fixes`.
