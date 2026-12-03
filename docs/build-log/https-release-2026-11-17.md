STATUS: PARTIAL — IMPLEMENTED; USER VALIDATION PENDING

## Request and behavior

The user explicitly approved HTTPS-only distributed builds, retaining local HTTP for development. Preserve the Stempel design and existing local data/key storage. No commit, deployment or database encryption change.

- `lib/domain/entities/ai_endpoint.dart`: pure-Dart compile-time policy mirrors Flutter kDebugMode (`dart.vm.product` and `dart.vm.profile`). Both release and profile reject every HTTP endpoint. Only debug retains loopback/private IPv4 HTTP; credentials on HTTP remain loopback-only. Optional `allowLocalHttp` can tighten policy but cannot bypass the build restriction.
- Existing settings validation and engine-status consumers share the validator, so old saved HTTP choices become unavailable in release/profile. Request-time GET/POST/audio guards independently reject HTTP before opening a connection or sending content. Addresses are not silently rewritten to HTTPS, and existing keys are retained.
- `lib/core/ai_catalog.dart`: HTTP LocalAI presets are debug-only. HTTPS custom servers remain supported in all builds.
- `lib/data/services/http_inspiration_source.dart`: optional legacy verse base URL also follows the build policy before adding its reference query. Quote URL is fixed HTTPS. This does not deploy or require Vercel.
- Updated EN/ID validation errors and Terms to explain HTTPS release and debug-only local HTTP; generated localizations refreshed.

## Tests written (unrun)

- `test/domain/entities/ai_endpoint_test.dart`: Flutter/domain build-mode parity; HTTPS-only rules with/without keys and IPv4/IPv6 loopback/LAN; release/profile cannot be opted into HTTP; old HTTP engine readiness; debug-only presets.
- `test/data/services/http_security_test.dart`: GET, JSON POST and multipart each reject HTTP without connecting/sending, with and without a key, under HTTPS-only policy. HTTPS succeeds and redirects stay disabled. Existing transport safety tests retained.
- Existing settings test updated for the new localized error copy.

## Verification

- Changed Dart formatting and `flutter gen-l10n`: successful.
- `git diff --check`: clean.
- Source review: every existing validator consumer uses the compiled build policy by default; all three AI request factories validate before network calls; no assert-only guard and no user setting/dart-define added to allow release HTTP.
- **No flutter analyze or flutter test**, per CLAUDE.md manual-session rules; the user runs them. No release APK/profile build or device traffic capture performed. Tests exercise the restricted policy in a debug test harness; actual release/profile artifacts still need verification.
- Official build-flag reference: https://api.flutter.dev/flutter/foundation/kDebugMode-constant.html .

## User decisions retained

Sela is distributed as an APK through GitHub. Vercel belongs to the user's separate portfolio; old verse-proxy code is optional. Full database/backup encryption remains deferred. Existing broader security report is not a claim of full MASVS compliance.

## Next verification

User runs analyze/full tests, then checks a signed release APK: custom HTTP save/Test and previously stored HTTP engines must not send text/audio; custom HTTPS providers must still work. Check debug local-server requests separately (platform policy may independently block HTTP). No Vercel setup is required for this request.
