STATUS: DONE

## What was built
- **Rule extractor** (pure Dart):
  - `domain/entities/rule.dart`: a sealed `Rule` (`MinBlockRule`, `NoMealUnderRule`, `QuietAfterRule`, `QuietBeforeRule`), plus `RuleLine` and `ExtractedRules` with `minBlockFor(title, tags)`.
  - `domain/engines/rule_vocab.dart`: EN/ID number words (including setengah/half), durations, and times with am/pm/pagi/siang/sore/malam.
  - `domain/engines/rule_extractor.dart`: `extractRules` and `extractLine`.
- **Suggestion engine** (pure Dart, `domain/engines/suggestion_engine.dart`):
  - `suggest(date, now, slots, tasks, someday, rules, feedback)` returns ranked `Suggestion`s {slot, window, startMinutes, kind doTask|someday|meal|rest, reason + dueInDays, needsMinutes, minBlockMinutes, item}.
  - It respects min blocks, quiet hours and the meal rule, and ignores slots under 15 min.
  - It never offers an item again after it was dismissed today, and skips a slot after Later.
- **My Rules screen** (More → My Rules):
  - It opens in preview: each line is rendered as markdown with ✓ chips under it ("Min 2h for: paper, report", "No meal ideas in gaps of 1h or less", "No study suggestions after 22:00"), and a count reads "Sela understood x of y lines".
  - Edit mode is a markdown text field.
  - The localized SPEC F8 examples are prefilled and saved on first open. Edits save automatically.
- **Floating Sela card on Today** (`features/suggestions/widgets/sela_card.dart`):
  - Shows the focus-mood mascot, "Free 09:00–11:00 · 2h", "Work on FYP paper?", a reason ("Due tomorrow") and "needs 1h ✓".
  - Buttons: Put it here (MOVE into the slot, then a snackbar), Later and Dismiss. Meal and rest suggestions show "Got it" instead of Put it here.
  - "›" cycles through suggestions.
  - The card springs in, and is hidden when there is nothing to suggest.
- **Providers**: `rulesDocProvider` / `extractedRulesProvider` (features/rules), `suggestionFeedbackProvider(date)`,
  `suggestionsProvider` and `SuggestionActions` (putHere / later / dismiss, persisted through `SuggestionFeedbackRepository`).
- About 32 new EN and ID strings.

## Files/areas touched
- New domain code: lib/domain/entities/rule.dart and lib/domain/engines/{rule_extractor,rule_vocab,suggestion_engine}.dart.
- New features code: lib/features/rules/{providers.dart, widgets/rule_lines_preview.dart} and lib/features/suggestions/**.
- Changed: lib/features/rules/screens/rules_screen.dart (the placeholder is replaced) and lib/features/today/screens/today_screen.dart (the card is added).
- l10n: the ARB files and regenerated code.
- Docs: docs/DECISIONS.md.
- Tests updated:
  - test/features/today/today_screen_test.dart: the free-slot text finders are now scoped to the timeline, because the card legitimately repeats the slot text.
  - test/features/app_shell_test.dart: My Rules is no longer a placeholder, so the expected text changed.

## Tests added
55 new tests. The full suite has 432 tests and all pass; analyze reports no issues.
- `rule_extractor_test` (34):
  - 28 single-line phrasing cases in EN and ID:
    - the three SPEC/increment examples in both languages
    - min blocks with number words, `1,5 jam`, half an hour and `#tag`
    - meal rules with under, with "only", and with no duration
    - quiet before/after with am/pm, malam, a bare hour, "only before", sleep/tidur, wake/bangun, and both rules on one line
    - 4 lines that are not rules
  - The EN and ID prefills.
  - Markers and blank lines are handled, and unrecognized lines are kept.
  - Merging, `minBlockFor`, and empty input.
- `suggestion_engine_test` (16):
  - A 1h slot doesn't get the paper task that needs 2h; a 2h slot does.
  - The 30-min default estimate.
  - Meal rule: a 1h slot at 12:00 gets no meal suggestion; a 90-min slot at 12:30 does. Each meal window is used once.
  - Quiet after 22:00 blocks evening study and clips the slot; quiet before moves the placement.
  - A dismissed task stays out all day; Later skips only that slot; feedback from other days is ignored.
  - Urgency ordering: overdue, today, tomorrow, later, undated. Tasks due more than 7 days out are excluded.
  - Each task is offered once; done, scheduled and non-task items are excluded.
  - Someday fallback and the breather.
  - Trimming by now, 5-min rounding, and past days.
- Widget tests:
  - `sela_card_test` (3):
    - The card shows on Today with fake data. Put it here moves the task (repo startAt/endAt plus accepted feedback) and the card advances.
    - › cycles. Dismiss records feedback and hides that suggestion; dismissing the last one hides the card.
    - A My Rules min block ("needs 2h ✓") applies end to end. Later on the only fitting slot hides the card.
  - `rules_screen_test` (2):
    - The prefill is saved and shows ✓ chips.
    - In Indonesian, editing saves automatically and the preview shows both understood and plain lines.

## Decisions made
See the docs/DECISIONS.md entries tagged [07-suggestions-rules]:
- the rule model and merging
- the phrasing heuristics
- engine ordering and scoring
- what each feedback action means
- how the card and the rules screen behave

## Known gaps / TODO for later increments
- Unrecognized rule lines are not yet sent to the AI as context, and `AiService.interpretRules` is still unused. `ExtractedRules.unrecognized` already holds the data.
- Suggestions appear only on Today; the Calendar Day page has no card.
- Notifications are out of scope.
- The extractor is heuristic. Unusual phrasings are reported as not understood: those lines get no chip.
- Feedback housekeeping (`deleteBefore`) is not called yet.
- The `emptyRules` string is now unused but stays in the ARB files.
