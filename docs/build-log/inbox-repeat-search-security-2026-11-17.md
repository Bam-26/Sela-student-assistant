STATUS: PARTIAL — IMPLEMENTED LOCALLY; USER VALIDATION PENDING

## Resumed checkpoint — 2026-11-17

The user explicitly resumed the paused task. Implementation and source security review continued; no commit or deployment. The older pause snapshot below is retained as history, not the current next-step list.

- Fixed editor transitions for work scheduled before the recurring deadline: title edits retain both dates; disabling Repeat or switching to Event retains the work date. An undated task can start repeating today; selecting a due date reflects the next allowed weekday. Midnight end times are retained on edit. Added domain/widget regressions for these cases.
- Regenerated all localizations after final EN/ID strings. Privacy/restore text now explains device AI destination preservation, consent, plaintext backup, HTTP development exception and hidden Markdown images.
- Added HTTP redirect/key-header/body/timeout/abort/multipart tests; secure key deletion/reset failure tests; no-image Markdown test; recorder ordering/cleanup tests; fake+Drift atomic mutation contract; v3-to-v4 migration and whole-import rollback tests. **All Flutter tests remain unrun.**
- Timetable parsing no longer expands untrusted rowspans into row-by-column allocations; duplicate weekday headers ignored. Inline regressions added; fixtures unchanged. Backup validates rule/feedback sizes/ranges and unsupported Wishlist links, as well as records/ranges/references.
- Additional security finding: imported Wishlist links bypassed editor scheme checks. Import and launch boundary now validate links; an already-stored unsafe link never reaches the OS launcher. Note/course route IDs are encoded. Added regression tests.
- Generic diagnostics replace raw exception logging in startup, notification, inspiration, feedback and backup paths. Network readers use bounded byte buffers, AI/inspiration connection timeouts are set, recorder reads are bounded.
- Secret scan: **577 source file entries and 1,028 HEAD-reachable blobs visited, zero detected candidates**, limited to nonignored eligible text up to 5 MiB; binary/archive contents/other branches not decoded or reviewed. Repro helper: `tool/security_inventory.py`.
- Advisory scan: **164 locked hosted Dart packages, zero OSV advisories returned**. Only public names/versions sent; native transitive SDKs/Flutter excluded. Initial DNS/TLS failures resolved using system CA with TLS verification enabled. Helper: `tool/query_advisories.mjs`; reports ignored under `.dart_tool/security-audit/`.
- Completed checks: changed Dart formatting; successful gen-l10n; native XML well-formedness; diff whitespace. Earlier v4 build_runner generation and **3 passing offline Vercel tests** remain valid. No analyze/test/native builds/live provider/deployment checks.
- Current security findings with code evidence, verification and residual risks: `docs/SECURITY.md`.

### Actual next steps

1. User runs `flutter analyze` and `flutter test`; fix any reported errors. DB-tagged tests are **not excluded** by dart_test.yaml and should run where native SQLite is available (the older pause note below was incorrect about exclusion).
2. Device review: Inbox/Search navigation, repeat completion/Undo/delete scopes, work date vs deadline, narrow display/large text/both themes, import/reset/key failures and microphone cancellation/reuse.
3. Before release: private Android signing; iOS build/permission verification; live provider traffic and Vercel cache/firewall/persistent rate limits/spend caps. Local planning DB/backups remain plaintext by earlier decision; share-cache copies may persist. Secure-key removal cannot roll back with SQLite.
4. Commit only on the user's instruction. Do not label DONE until the user confirms analyze/tests passed.

## Historical paused snapshot (superseded above)

## Resume here

The user stopped work because their five-hour limit was nearly exhausted. Do not resume automatically. Their authorized task is to implement Inbox, repeating tasks and global search from the approved Stempel mockup, then review overall app security. Preserve the current design. Current branch/worktree: `design/d-21st`, `C:\dev\sela-d-21st`. Nothing was committed. The working tree already contained voice/BYOK changes from earlier sessions; preserve those too.

Read `CLAUDE.md`, `docs/COMMON-MISTAKES.md`, `docs/PROGRESS.md`, `docs/design/inbox-repeat-search.md` and this note before continuing. No subagents were used or authorized. The manual-session rule leaves `flutter analyze` and `flutter test` to the user; neither command has been run.

## Features written, not yet verified end to end

- Inbox: `lib/features/inbox/screens/inbox_screen.dart`, `lib/domain/engines/inbox_queries.dart`. Open / No date / Upcoming / Overdue / Done filters; grouped task rows; counts; add/edit/search. Reuses the existing TaskTile and Stempel tokens. Lists now use builders to avoid creating every row at once.
- Search: `lib/features/search/screens/search_screen.dart`, `lib/domain/engines/global_search.dart`. Local literal matching across tasks/events/notes, bodies, tags, locations and course names; type filters; grouped results; existing item/note editors; query remains in the screen state. Highlighting guards against Unicode lowercase length changes. No AI call.
- Entry points: Inbox/Search routes under More; new More entries, Today All tasks / Without a date links and search action. Current five tabs stay in place. Today uses `context.go` to enter More's branch. Branch/back behavior needs widget/device verification.
- Recurrence: `lib/domain/entities/task_repeat.dart`: daily, weekdays, weekly with selected days, monthly; interval 1–12; optional end date; original monthly anchor retained over short/leap months. Calendar computation avoids expanding an unlimited backlog.
- Persistence: schema version 4, nullable `repeat_json` and `series_id` columns, entity/JSON/mappers updated. `database.g.dart` was regenerated successfully. Old tasks should migrate with null recurrence.
- Completion: `task_changes.dart`, `item_change.dart`, repository compare-and-swap transactions. One pending series head advances ONE occurrence; previous occurrence is saved as completed history. Overdue work is not silently skipped. Reopening historical completions makes an independent task. Delete one occurrence / this and following; history retained; Undo checks expected records and rejects stale writes.
- Shared UI: `item_feedback.dart` connects checkbox/swipe/menu to completion + guarded Undo. Move actions were also changed to guarded mutations. Repeat sheet and summary added to the existing item editor; `EditorSheet` has an optional Save-label override. Existing estimate controls were intentionally not removed in this scope.

## Exact stopping point / inspect first

The LAST patch separates a recurring task's due date from its scheduled work date, because suggestions may schedule a task before its deadline. It adds `ItemDraft.scheduledDate`, preserves the existing scheduled date on title edits, uses the due date as the recurrence editor anchor, and adds a Scheduled date row for timed repeating tasks. Files: `lib/domain/engines/item_draft.dart`, `lib/features/items/widgets/item_editor_sheet.dart`, EN/ID ARBs. THIS PATCH HAS NOT BEEN FORMATTED OR VERIFIED. Add a regression where a recurring task is scheduled Wednesday but due Friday; editing only the title must retain both dates. Review switching Repeat off, changing item type, choosing a new due date, and monthly anchor preservation.

Generated localizations are STALE after the latest ARB additions (`markdownImageHidden`, `repeatScheduleDate`, and revised endpoint error copy). Run `flutter gen-l10n` before expecting the app to compile. Do not hand-edit generated localization files.

## Security findings and code changes made

These are source-level findings and fixes written locally, not a completed penetration test or a claim of full security.

1. **AI credential redirects:** `ai_http.dart` previously followed redirects by default. Dart can forward custom API-key headers when redirecting. All AI GET/POST/upload requests now disable redirects. Official reference: https://api.dart.dev/dart-io/HttpClientRequest/followRedirects.html .
2. **Unbounded network data / multipart:** added `bounded_http.dart` (2 MiB response cap, read timeout); AI request/audio size limits; random multipart boundary; reject line breaks/oversized multipart fields. Requests abort on response/read failure. Inspiration responses use the bounded reader and disable redirects. Review total connection timeout and request/client disposal; these paths are not exercised yet.
3. **Custom endpoints:** new `ai_endpoint.dart`, shared with settings/status/transport. Reject credentials, query strings, fragments and public plain HTTP. HTTPS is accepted; plain HTTP is limited to loopback/RFC1918 development addresses. Keys over HTTP are restricted to loopback, not another LAN device. HTTP without a key on a LAN can still expose audio/text; document this deliberate local-development exception. Existing tests cover keyless LAN and loopback use.
4. **Backup transaction and validation:** production import/reset now uses one outer Drift transaction through `transactionRunnerProvider`; fakes override it. Added 10 MiB backup / 5 MiB timetable file limits, collection limits, duplicate-ID and model/range/reference validation before writes. Versions must match the supported backup version. Parser errors no longer include raw backup content in debug logs. References: https://drift.simonbinder.eu/dart_api/transactions/ .
5. **Imported AI settings could reuse stored credentials at a different destination:** import now retains THIS DEVICE's text/voice engine choices. AI consent can be turned off by a backup but cannot be turned on (`local.aiEnabled && imported.aiEnabled`). Existing normal backup round-trip expectations should remain valid for fixtures with AI off. Add/verify consent tests and explain the behavior in user-facing privacy/import text.
6. **Reset/key removal:** `AiKeyStore.delete` now returns success and a `clear()` operation was added to real/fake/draft implementations. Failed deletion no longer pretends to remove a key. Production reset clears secure keys before resetting the database and invalidates key/status providers. Secure storage and SQLite cannot share a transaction: if DB reset fails after key deletion, the user must re-enter keys. Review reset flows and failure tests.
7. **Untrusted AI numeric values:** `ParseResult.fromJson` now bounds start/end times, estimates, money, tags and title size; non-finite confidence is not accepted. Invalid optional values are dropped. Extremely long titles fail safely through the AI fallback. Tests added; not run.
8. **Markdown tracking/file images:** installed flutter_markdown_plus automatically loads network/file images. Notes and My Rules now use `LocalMarkdown`, which preserves text formatting but renders image placeholders instead of loading images. This is a deliberate privacy behavior change; add/verify regression tests for both remote and local image URLs. No new external dependency.
9. **Audio recorder race:** `RecordAudioRecorder` operations now run through a serial queue so an old cancellation/file cleanup cannot race a new recording. Internal `_cancel` avoids queue deadlock from start failure. Not exercised on a phone.
10. **Android release signing:** release builds no longer use the debug signing key. Optional ignored `android/key.properties` config is supported. Without it, release output remains unsigned. No key/keystore was created and no Android build ran. Validate Gradle and configure private release signing before distribution.
11. **iOS voice permission descriptions:** added microphone and speech-recognition descriptions to Info.plist. iOS remains unbuilt/untested.
12. **Vercel verse proxy:** added safe headers/no-store errors/Allow, rejected extra query parameters, 8 s upstream timeout, redirect rejection and 256 KiB upstream response cap. Existing fixed reference allowlist and successful CDN caching remain. Offline tests passed (see below).

## Checks actually completed

- `dart run build_runner build --delete-conflicting-outputs`: successful; generated v4 database code. Tool warns the delete-conflicting option is obsolete/ignored. No dependency was added.
- `flutter gen-l10n`: successful ONCE, before the last localization additions; must rerun.
- `dart format`: passed for earlier batches, including the list-builder and serialized recorder changes. Later patches/new tests/latest scheduled-date patch still need formatting.
- `node --test vercel/test/verse.test.js`: **3 passed, 0 failed**, no real network. Covers invalid methods/references/query parameters, sanitized cached success, timeout/redirect options, oversized body and safe errors.
- Read installed DropdownButtonFormField and Markdown image-builder APIs. Consulted official Dart redirect, Drift transaction, Node AbortSignal and OWASP MASVS network references.

NOT done: Flutter analyze/test (user runs them), latest full diff/compile review, phone run, APK/iOS build, live AI/voice requests, live Vercel/CDN/firewall checks, complete secret-pattern/history scan, dependency vulnerability scan. Do not describe the app as stable, fully audited, or secure yet.

## Tests written or updated (Flutter tests UNRUN)

- `test/domain/engines/task_repeat_test.dart`: monthly/leap/weekly phase/end dates, completion history/Undo, stale mutations, skipping/deleting, draft validation.
- `test/domain/engines/inbox_search_test.dart`: task grouping/filters and literal local search.
- `test/features/inbox/inbox_search_test.dart`: Today → More Inbox, checkbox/Undo, repeat editor, search type/query preservation. Uses DoneCheck (not IconButton) for the checkbox. Review lazy-list finders/scrolling and narrow layouts.
- `test/data/backup_security_test.dart`: invalid/duplicate backup rejection without writes; imported settings cannot redirect keys or enable AI.
- `test/domain/parsing/ai_bounds_test.dart`: AI values and endpoint policy.
- Existing DB migration test now expects v4 and checks null recurrence for old tasks. It remains tagged `db`, which is excluded by default on this Windows setup.
- Existing AI settings test error copy updated for the stricter endpoint policy.

Watch out: `Sample.task()` is DONE and SCHEDULED by default. Newly added tests were adjusted where needed to explicitly use unfinished/unscheduled tasks. Do not accidentally use it as an open task without overriding those fields.

## Next steps after the user resumes

1. Review the latest scheduled-date patch and all new UI/domain integration for compile/type/behavior mistakes; add the missing scheduled-before-due regression.
2. Regenerate l10n and format only touched files. Recheck generated schema/mappers and v3→v4 migration; add database transaction/rollback and mutation contract coverage.
3. Finish security review: masked secret scan (never print actual matches), dependency/advisory review, key/reset failure tests, bounded HTTP/redirect tests with fakes (no network), LocalMarkdown no-image tests, serialized recorder tests. Check custom endpoints, imports, prompts, external links, native permissions/signing and notification payloads.
4. Update `docs/SECURITY.md` into a dated findings report with exact file/line evidence, residual risks and verification status. It currently contains the earlier checklist plus a pointer to this unfinished audit.
5. Remaining deployment/release risks: no persistent/distributed rate limiter on public verse proxy; cache is not a rate limiter. Requires live Vercel firewall/rate-limit configuration/review. No production signing credentials; iOS untested. Local DB and exported backups remain plaintext by prior user decision. Imported Markdown images are now hidden. Static audit cannot prove absence of vulnerabilities.
6. User runs `flutter analyze`, `flutter test` (and explicitly the DB-tagged suite where native SQLite is available). Fix actual reported failures, then device review at 360 dp, text scale 1.3, both themes, completion/Undo/delete scopes, backup/reset and voice cancellation. Do not commit without the user's instruction.
