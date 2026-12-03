# Future improvements

Ideas for later, not for now.

## Sinkronisasi antarperangkat — future enhancement
- (2026-12-01, keputusan pengguna) Tambahkan sinkronisasi opsional untuk tugas, catatan, jadwal, wishlist, dan catatan keuangan antarperangkat milik pengguna. Fitur ini direncanakan untuk versi mendatang, dengan rancangan akun, penggabungan perubahan offline, dan penanganan konflik data. Firebase dapat dievaluasi sebagai pilihan backend saat fitur ini dikerjakan. Sela saat ini menyimpan data lokal dan menyediakan AI opsional dengan API key pengguna.

## AI progress feedback
- (2026-12-01, user decision) Add an Asking AI state to the Sela suggestion card and parse preview in a future enhancement. The current delivery covers requirements/portfolio documentation and atomic timetable import.

## Parser: "mau + noun" wishes
- (2026-12-03, user decision: after the release) "Mau boba" is saved as a task because a bare "mau" is read as something to do ("mau makan"), and only "mau beli / pengen beli / mau coba / nanti / kapan-kapan / wishlist" make a wish. Its confidence is 0.7, above `LocalParser.aiThreshold` (0.6), so AI is never asked either. Workaround today: one tap on the type stamp → Wishlist, or type "pengen beli boba".
- Idea (option 1): when the line is only "mau/pengen + one or two words" with no date, time, place or amount, give it a confidence below 0.6 so AI decides when the user has a key; without AI it stays a task. Check the effect on auto-save (Enter) and on AI calls per line. Tests: "mau makan" stays a task without AI; "mau boba" goes to AI; "mau beli boba" stays a wish locally.
- Rejected for now (option 2): "pengen/pingin/ingin + noun" → Wishlist locally; "pengen tidur" would become a wish.

## Course nicknames (planned for 0.1.3)
- (2026-12-03, user idea, agreed: after this release) Each course can have a nickname the user sets, e.g. Programming Elective II → "PE", SWE403 → "IoT". Typing "kelas IoT dicancel besok" then finds the course directly. Today the automatic short names are title initials of 3+ letters only ("PEI", "TAAOIOT"), which students don't use.
- Work: a nullable `nickname` column on courses (drift schema bump + migration test that keeps existing courses); a Nickname field on the course page (Timetable); `matchCourse` checks nicknames first, like codes, as whole words, 2+ letters, case-insensitive; nicknames must be unique and not equal another course's code; include them in JSON backup/restore (older backups without the field still import); EN/ID strings.
- Keep the course code on Today tickets and the Pick course stub for now; showing the nickname there is a separate choice.
- Also fixes most cases of the ambiguous-name note below.

## Parser: ambiguous course names
- (2026-12-03, after the release) "kelas Technology and Application dicancel besok" fits SWE403 and SWE405, so no course is picked and Save asks for it. Idea: when several courses tie, prefer the one with a class on the parsed date (for cancel/extra). Needs the timetable in the parser or a check in `outcomeOf`.

## Language
- Bring back a language setting with a full Bahasa Indonesia UI. The `id` strings, `AppSettings.locale` and `SelaApp.locale` are still there. To restore it: finish the `id` text, add the choice back to Settings, and use `settings.locale` again in `lib/app.dart` and `notificationLanguage`.

## Security
- Only if the old `vercel/api/verse.js` endpoint is deployed later: configure persistent/shared rate limiting and spend caps, then verify live CDN/firewall behavior. Sela's current distribution is a GitHub-hosted APK, with Vercel reserved for the user's separate portfolio. Source review: `docs/SECURITY.md` (2026-11-17). Caching alone does not provide a rate limit.

## Onboarding (step 1, intro)
- (2026-11-06, user feedback) Show only points 1–3 on the intro: "Your day, at a glance", "Plans change? No worries!", "Just tell me!". Move "Privacy matters, too." (`onbPrivacyTitle`/body) to the Terms & Conditions / privacy text. Also drop "Make your free time count" (`onbFeatureFree*`) from the list; the Sela card on Today shows it in use. Optional: one short line under the button, e.g. "Free · works offline". Not implemented yet.

## Voice input (planning history, 2026-11-16)
- Status 2026-11-17: the BYOK, phone/cloud voice, quota display, number-word parser, privacy page and voice Test described here are now implemented locally. Analyze/tests/device/live-key verification remains pending; see `docs/PROGRESS.md`. The proposals below are retained as history, not the current implementation plan.
- Personal use + portfolio, not commercial. Options: (1) Android on-device `speech_to_text` (free, no key, offline with language pack, live text); (2) Gemini audio → parse in one call via existing `firebase_ai` (needs Firebase + internet); (3) ElevenLabs Scribe free tier (non-commercial only; key must stay on a server, e.g. the existing Vercel `api/`, never in the app). Voice results always go through the preview card (no auto-save). Parser should learn number words ("jam tujuh", "setengah delapan", "dua puluh lima ribu").
- Proposed plan (2026-11-16, awaiting go): one `VoiceService` with two engines. Cloud = ElevenLabs Scribe via a Vercel proxy (key only on the server, rate-limited, monthly cap), used while online and quota is left. Device = Android `speech_to_text` (live text, offline with language pack), used when offline, when cloud fails, or once Scribe returns a quota error (switch until the 1st of next month; also track seconds used locally to switch early). A recorded clip cannot be replayed into the device recognizer, so after a cloud failure Sela asks to say it again. Plus items 1–7: mic permission flow, mic button + listening state, voice always goes to the preview, number words in the parser, privacy note in T&C, ARB strings, fake voice service in tests.
- BYOK idea (2026-11-16, user): users bring their own Gemini and ElevenLabs keys in Settings; the app ships no AI keys (NLT + quotes stay on the Vercel proxy). Without keys: local parser + Android voice. Needs: Gemini via the Developer API REST with the user's key instead of Firebase AI Logic (behind the existing `AiService`; no `flutterfire configure` needed), keys in `flutter_secure_storage`, never in backups/exports/logs, a "Test key" button and status, links to get keys. Not built.
- Usage display (2026-11-16): ElevenLabs → `GET /v1/user/subscription` (`character_count`/`character_limit` = credits this period, `next_character_count_reset_unix`, tier); show credits left + estimated minutes (credits ÷ Scribe credits per minute; verify the rate per plan; key may need user-read permission). Gemini → no official remaining-quota API (limits are per project, reset daily; only a 429 tells you). Show Sela's own count (requests today + tokens from `usageMetadata`) and a link to AI Studio usage.
- Estimates (2026-11-16): show "≈ 18 min left" with an info tap ("Estimate from your credits; real use can differ"), next to the meter in Settings; also one line in Terms. Gemini own-count display approved.
- More providers (2026-11-16, user asks): one active text AI + one active voice engine, each picked from a list. Text: Gemini, OpenAI, Claude, OpenRouter, "OpenAI-compatible (custom URL)". Voice: phone, ElevenLabs, OpenAI transcription. Each is an `AiService` / voice engine; output validated against the ParseResult schema, else local parser. OpenAI/most providers expose no remaining quota for normal keys → own count + "USED UP" on 429/insufficient_quota.
- Voice engines list (2026-11-16, user wants more + custom): phone speech (default), ElevenLabs Scribe, OpenAI transcription, Groq (Whisper), Deepgram, AssemblyAI, Google Cloud Speech, Azure Speech, Gemini audio (reuses the Gemini key), on-device Whisper (downloaded model, fully offline), and Custom = any OpenAI-compatible `/v1/audio/transcriptions` URL + key + model (covers Groq, LocalAI, self-hosted faster-whisper). First version: phone, ElevenLabs, OpenAI-compatible custom (OpenAI/Groq as presets); others later.
