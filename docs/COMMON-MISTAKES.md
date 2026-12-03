# Common mistakes

Mistakes already made on Sela. Read this at the start of a session, and add to it when one repeats.

## Working with the user
- **Answer first when asked to.** If the user says "jawab dulu", answer and make no changes until they say to continue.
- **Don't run `flutter test` or `flutter analyze`.** The user runs them, and they cost too many tokens. Report them as not run.
- **Change what was asked, not more.** Asked for new mascot moods, Claude drew new mascots. The approved mascot's shape stays; only faces and colour change.
- **Give one consistent answer on security.** Answers on storing the NLT key changed between messages. The rule: the key lives only in Vercel's environment variables.

## Daily inspiration
- **The day's line never changes before midnight**, even if the phone comes online later.
- **NLT only.** No other Bible translation, not even as an offline fallback.

## Flutter
- **Keyboard height:** inside a Scaffold body, `MediaQuery.viewInsets` has the keyboard removed. Use `View.of(context).viewInsets`.
- **Pumping twice:** calling `pumpSelaApp` twice in one test reuses the provider scope. Use one test for each setup.

## Database
- **Migration tests need the whole old schema.** The v1 test only created `items`, so the v3 step on `expenses` failed even though real v1 databases have that table.

## Parser
- **Check new words against existing lists.** "got paid" counted as spending because "paid" is a spend word, and "kena tilang 100rb" stopped being spending when "kena" became an intent word.

## Tests
- **Update tests when copy changes.** Many tests look for exact UI text, so search `test/` for the old string.
- **`tester.pageBack()` only works in English.** It finds the back button by its "Back" tooltip, which is "Kembali" in Indonesian. In tests that run in both languages, tap `find.byType(BackButton)`.
- **Tests written without running them are unproven.** Check them against the real classes and say they haven't been run.
