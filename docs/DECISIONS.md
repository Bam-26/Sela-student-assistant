# Decisions log

Format: `- [date] [increment] Decision — reason`. Append new ones at the bottom. Follow all of these.

## Made before the build (with the user)
- [2026-10-19] [plan] Process model: Incremental, 11 increments, each ends green + committed — safe unattended build, demonstrable for portfolio.
- [2026-10-19] [plan] Platform: Flutter, Android primary (android + ios folders only).
- [2026-10-19] [plan] Local-first, no login, no sync in v1 (Supabase sync is a later version).
- [2026-10-19] [plan] Calendar is fully custom-built; no Google Calendar integration, no third-party calendar widget — user dislikes Google Calendar's design.
- [2026-10-19] [plan] AI: Gemini via Firebase AI Logic (Gemini Developer API, free tier). Firebase is set up by the user AFTER the overnight build: ship a placeholder `firebase_options.dart`, try/catch init, fall back to DisabledAiService. Local parser always runs first.
- [2026-10-19] [plan] Assistant name: Sela (from "sela waktu" = gap in time).
- [2026-10-19] [plan] Suggestions MOVE a task into a slot (set scheduled time), never copy.
- [2026-10-19] [plan] Study days are user-configurable incl. Saturday (the first user has a Saturday class: SWE407 Sat 09:00–15:00).
- [2026-10-19] [plan] Languages: English + Bahasa Indonesia UI (gen-l10n); parser understands EN/ID/MS.
- [2026-10-19] [plan] State: Riverpod without codegen. DB: Drift. Routing: go_router.
- [2026-10-19] [plan] Notifications: local only, inexact scheduling (no SCHEDULE_EXACT_ALARM).
- [2026-10-19] [plan] If Drift tests cannot load native sqlite on the Windows dev machine, tag them `db`, exclude via `dart_test.yaml`, and test repository logic through in-memory fakes implementing the same interface.
- [2026-10-19] [plan] Bare hour 1–7 without am/pm in input = afternoon (13:00–19:00).
- [2026-10-19] [plan] Money stored as integer minor units; default currency MYR.

## Made during the build
- [2026-10-20] [00-fondasi] Bottom-nav shell uses go_router `StatefulShellRoute.indexedStack` (a ShellRoute variant) — each tab keeps its own stack/scroll state. More's sub-pages (notes, rules, timetable, settings) are nested routes under `/more/...` inside the More branch; route paths live in `AppRoutes`.
- [2026-10-20] [00-fondasi] Plus Jakarta Sans bundled as the single variable TTF (`assets/fonts/PlusJakartaSans.ttf`, wght 200–800) + OFL.txt; family name `PlusJakartaSans` (`selaFontFamily`).
- [2026-10-20] [00-fondasi] gen-l10n outputs to `lib/core/l10n/` (no synthetic package; `nullable-getter: false`) and the generated `app_localizations*.dart` files are committed so analyze works before generation. Import `core/l10n/app_localizations.dart`.
- [2026-10-20] [00-fondasi] Riverpod 3.x (flutter_riverpod ^3.4), go_router ^18, drift ^2.35 + drift_flutter ^0.3 — latest compatible with Flutter 3.47 / Dart 3.13.
- [2026-10-20] [00-fondasi] `clockProvider` lives in `lib/core/providers.dart`; tests override it with `FakeClock`. `routerProvider` builds the GoRouter; tests override it with a fresh `createRouter()`.
- [2026-10-20] [00-fondasi] Greeting periods (`DayPeriod`): morning 05–11, afternoon 11–15, evening 15–19, night 19–05; distinct from mascot moods (`SelaMood.forTime`: morning 05–11, day 11–17, night 17–05, per DESIGN.md).
- [2026-10-20] [00-fondasi] Dark-mode `brandSoft` (not in DESIGN.md) = `#2E2D52`.
- [2026-10-20] [00-fondasi] Course block tint = full color at 14% alpha blended over the surface (`CoursePalette.tint`); text color chosen by WCAG contrast between dark ink and white (`CoursePalette.onColor`).
- [2026-10-20] [00-fondasi] Added `lib/features/more/` for the More tab hub (not in ARCHITECTURE's feature list).
