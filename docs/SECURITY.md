# Security checklist

Reviewed by reading the code on 2026-11-03. Nothing here was tested against a live deployment. Sela has no user accounts or backend database: data stays on the phone.

| Check | Status | Evidence | Still to do |
|---|---|---|---|
| Validate input | Partial | `vercel/api/verse.js` only accepts its allow-list and GET. Wish links accept http/https only (DECISIONS, 12-wishlist). | Backup import was not reviewed in this pass. |
| API keys and secrets | Fixed | `NLT_API_KEY` is read from `process.env` only. A search of `lib`, `vercel`, `docs`, `test` and `android/app/src` found no Google or `sk-` style keys. `.env`, `.vercel/`, keystores and Firebase config files were not ignored; they are now in `.gitignore`. A search of git history for Google keys and a filled-in `NLT_API_KEY` found none. | `sela-autobuild.zip` is removed from the project. It stays in git history, but a pattern search found no secrets in it. |
| Authorization | Not applicable yet | No accounts. | Needed if accounts or sync are added. |
| Safe errors | OK | The function returns short messages, with no upstream body or stack trace. | |
| IDOR | Not applicable yet | No server-side user data. | Needed if accounts or sync are added. |
| Database rules | Not applicable yet | Local Drift database. | Firebase Security Rules if Firestore is used. |
| API protection and sensitive data | Partial | HTTPS on all addresses. The function serves 62 fixed references with a 24-hour CDN cache, which limits API use. There is no per-user rate limit. The local database isn't encrypted. | Confirm the cache works after deploying (`docs/PROGRESS.md`). Database encryption is not needed for now; see DECISIONS. |

For each review, record the file, the evidence, the risk, and how to verify the fix.

2026-11-16: user AI keys (bring your own key) are stored only in `flutter_secure_storage`, never in settings, backups or logs; Android auto backup is off so the encrypted store is not copied. Stage 2: keys are sent only in request headers to the chosen provider over HTTPS (a custom address may be http, e.g. a local server; the user types it), never in URLs, logs or error messages. Not tested against live providers.
