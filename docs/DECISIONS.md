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
