# Security review — 2026-11-17

**Status: source review and hardening implemented; Flutter/device/deployment verification pending.** This is not a penetration test or release approval. Work resumed after the user's pause. No commit or deployment was made.

Review covered local storage, imports/exports, AI requests/output, voice, Markdown, external links, notifications, native configuration and the Vercel verse proxy. Sela has no accounts or server database. Existing BYOK/voice work was preserved. See the [implementation log](build-log/inbox-repeat-search-security-2026-11-17.md).

**Later clarification, 2026-11-17:** Sela distributes APKs through GitHub; Vercel is planned for the user's separate portfolio. The old verse proxy is optional and is not required for the APK release. The user deferred additional database encryption and approved HTTPS-only release/profile requests with local HTTP limited to debug. See [this follow-up](build-log/https-release-2026-11-17.md). This decision does not establish full MASVS compliance.

## Findings and fixes

Severity describes potential impact before the fix. Fixes are written locally; Flutter regression tests are **unrun**.

| Finding / risk | Evidence and change | How to verify |
|---|---|---|
| High: credentials could follow provider redirects | `lib/data/services/ai_http.dart:69`, `:116`, `:140`: GET/JSON POST/multipart disable redirects. All current provider key-header names are recognized. | Fake-client tests in `test/data/services/http_security_test.dart`; controlled device redirect check pending. |
| High: imported AI choices could send a saved custom key/data elsewhere | `lib/data/services/json_backup_service.dart:80`: retain device text/voice choices; consent becomes `local.aiEnabled && imported.aiEnabled`. Restore cannot enable AI. Confirmation/Terms explain this. | Endpoint/consent tests in `test/data/backup_security_test.dart`. |
| High: failed restore could leave mixed old/new tables | `lib/core/providers.dart:147` and `lib/data/services/json_backup_service.dart:84`: production restore/reset use one outer Drift transaction; parse/validate before writes. | Added SQLite rollback test in `test/data/drift_repositories_test.dart`; existing round-trip tests retained. |
| Medium: unbounded bodies/files could exhaust resources | `lib/data/services/bounded_http.dart:9`: 2 MiB streamed-response cap, inactivity/total-read deadlines. AI connection/response timeouts, request/audio limits, random multipart boundary and CR/LF rejection. Backup limit 10 MiB, timetable 5 MiB, each record collection at most 50,000. | Fake HTTP byte/timeout/abort/injection tests; invalid-backup tests. File-picker internals are outside these app-read bounds. |
| Medium: malformed backup values and HTML spans could corrupt planning/amplify CPU | `lib/data/services/backup_validation.dart:13`: unique IDs, numeric/date/range/reference/recurrence/rule limits. `lib/domain/importers/xmum_timetable_parser.dart:163`: bounded column occupancy replaces expanding rowspans; ignore duplicate weekday headers. | Added inline importer/backup regression cases; existing fixture files untouched. |
| Medium: unsafe imported Wishlist links bypassed editor checks | `lib/features/wishlist/wish_actions.dart:122`: validate again before OS launch. Backup rejects unsupported schemes. Route IDs for notes/courses are URI-encoded. | Rejected file/intent backup cases and fake-launcher test for an already-stored unsafe link. |
| Medium: HTTP engines could expose credentials/text/audio | `lib/domain/entities/ai_endpoint.dart:3`: release/profile require HTTPS, including previously saved local addresses. Shared compile-time policy rejects HTTP even if an optional override requests it. Debug alone permits restricted loopback/private IPv4; HTTP keys remain loopback-only. Settings/status/GET/POST/upload and optional verse source use the policy. | Added `test/domain/entities/ai_endpoint_test.dart` and pre-connect rejection/HTTPS-success tests for every transport; unrun. |
| Medium: reset retained keys; failed removal appeared successful | `lib/data/services/secure_ai_key_store.dart:40`, `lib/core/providers.dart:167`: deletion/clear report success; reset clears keys first and invalidates key/status state. Failed cleanup stops reset. | `test/data/key_reset_test.dart` success/refusal cases; cross-store caveat below. |
| Medium: Markdown images could track or read local files | `lib/core/widgets/local_markdown.dart:17`: all note/rule images become privacy placeholders; formatting retained. | `test/features/settings/local_markdown_test.dart`: HTTPS/file/data images never create Image widgets. |
| Medium: old cancellation/cleanup could race a new audio clip | `lib/data/services/record_audio_recorder.dart:23`: serialized native operations, cleanup after stop/cancel/read/start failures, 2 MiB file-read limit. | Fake recorder ordering/failure tests; device behavior pending. |
| Medium: release used debug signing | `android/app/build.gradle.kts:40`: optional ignored key.properties config; no debug fallback. Unconfigured release stays unsigned. | Source review only; no keystore generated or APK build run. |
| Medium: verse upstream could hang, redirect a key or return a large body | `vercel/api/verse.js:93`: fixed GET/reference/query allowlist, safe no-store errors, 8-second timeout, redirect rejection, 256 KiB cap. Success keeps CDN caching; key remains in server environment. | **3 offline Node tests passed**; deployment/CDN/firewall checks pending. |
| Defense in depth: raw exceptions could expose data in debug logs | Generic startup/notification/feedback/inspiration/backup diagnostics replace exception interpolation. AI/key paths do not log bodies/headers. | Source search; runtime logs not captured. |
| Defense in depth: AI numeric output lacked sufficient bounds | `lib/domain/parsing/parse_result.dart:102`: finite numbers, time/money/duration/title/tag bounds. Invalid optional values omitted or fallback used. Output retains the existing preview before save. | `test/domain/parsing/ai_bounds_test.dart`; real providers untested. |

## Checks actually performed

- Secret-pattern inventory: **577 current nonignored file entries and 1,028 HEAD-reachable blobs visited; zero detected candidates**. Search applies only to eligible text up to 5 MiB per file/blob. Binary/archive contents, ignored files, other branches and remote stores were not inspected. This limited pattern scan cannot prove all secrets absent. Matched contents are never printed/saved.
- Advisory lookup: **164 locked hosted Dart packages queried; OSV returned zero advisories** on 2026-11-17. Only public package names/versions were sent; no dependency upgrades. Native Android/iOS transitive SDKs, Flutter, undisclosed issues and deployment configuration are outside this result.
- Reproduction: `python tool/security_inventory.py`, then `node --use-system-ca tool/query_advisories.mjs` where system CA is required. TLS verification stayed enabled. Reports are ignored under `.dart_tool/security-audit/`.
- `node --test vercel/test/verse.test.js`: **3 passed, 0 failed**, mocked upstream.
- Drift v4 generated successfully with build_runner; l10n regenerated after final EN/ID changes; changed Dart formatted; Android manifest/iOS plist parse as XML. These do not establish type correctness/runtime behavior.
- **No flutter analyze or flutter test**, following manual-session rules in CLAUDE.md. The user runs them. The `db` tag in dart_test.yaml is registered and **not excluded** by default.

## Remaining risks / release checks

1. **Optional old proxy:** caching and the 62-reference allowlist are not a rate limiter. Persistent/shared rate limiting, spend caps and live firewall/cache review apply if the verse proxy is deployed later. It is not part of the user's current GitHub APK distribution plan. Account configuration was not changed.
2. **Plaintext planning data:** local database/exported JSON remain unencrypted by the earlier product decision. Export creates a plaintext share-cache file the OS may retain. Device compromise, shared exports and lock-screen notification previews can expose plans. AI keys use separate secure storage; Android auto backup is off.
3. **Two storage systems:** keys clear before DB reset. If DB reset fails, its transaction rolls back but deleted keys must be re-entered. Reset/cancel cannot recall requests already sent.
4. **Provider trust:** custom HTTPS destinations receive submitted text/audio/key. Debug-only LAN HTTP is unencrypted and platform policy may block it; release/profile reject it. Provider retention and phone-recognizer network behavior were not independently verified. Release APK traffic still needs device verification.
5. **Runtime/native checks:** user runs analyze/full tests (including DB), then tests restore/reset, repeated microphone use/cancellation, redirects and both themes on a phone. Configure Android release signing privately. iOS permissions/build remain untested; valid XML is not a native build.
6. **Future accounts/sync:** authorization, IDOR and backend database rules need a new review if introduced. Current writes use Drift parameters; timetable HTML is parsed as data; notification payloads open Today/Close day rather than arbitrary URLs.

## Primary references

- [Dart redirects](https://api.dart.dev/dart-io/HttpClientRequest/followRedirects.html): custom headers may forward.
- [Drift transactions](https://drift.simonbinder.eu/dart_api/transactions/): outer/nested behavior.
- [OSV batch API](https://google.github.io/osv.dev/post-v1-querybatch/) and [Dart advisories](https://dart.dev/tools/pub/security-advisories): package/version advisory lookup.
- [Node AbortSignal timeout](https://nodejs.org/api/globals.html#static-method-abortsignaltimeoutdelay): upstream deadline.
- [OWASP network control](https://mas.owasp.org/MASVS/controls/MASVS-NETWORK-1/): transport protection baseline.

Keep later findings tied to file/line evidence, impact, actual verification and limitations. Never place keys or raw sensitive payloads in reports/logs.
