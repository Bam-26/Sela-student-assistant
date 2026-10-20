# Sela

A friendly personal assistant for university students. One input box, one "Today" timeline:
type like you'd text a friend and Sela files it as a task, event, note, someday plan or
expense. Your class timetable understands cancelled and replacement classes, a custom
calendar shows your weeks, and Sela points out free gaps you can actually use.
Local-first, free, English + Bahasa Indonesia.

Built incrementally — see `docs/` for the spec, architecture, design and build log.

## AI (optional)

Sela's smart input works offline with a local parser. When it is unsure (confidence < 0.6),
it can ask Gemini through Firebase AI Logic. This stays off until you configure Firebase:

1. Create a Firebase project and enable **Firebase AI Logic** (Gemini Developer API).
2. Install the FlutterFire CLI (`dart pub global activate flutterfire_cli`) and run
   `flutterfire configure` in this folder. It replaces the placeholder
   `lib/firebase_options.dart` and adds `android/app/google-services.json`.
3. Add the Google Services Gradle plugin if `flutterfire configure` did not
   (`com.google.gms.google-services` in `android/settings.gradle.kts` and `android/app/build.gradle.kts`).
4. Rebuild. Settings → AI should say the assistant is ready. You can switch it off there.

The model id lives in `lib/core/ai_config.dart`. Any AI error or timeout (8 s) silently keeps
the local result.
