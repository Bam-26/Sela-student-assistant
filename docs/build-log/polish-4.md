STATUS: DONE

Theme: **bugs in the core loop** (polish theme 2), in the smart input (input → save).

## What was built
- **Double save fixed.** Pressing Enter or tapping Save again while a save was still running saved the
  same item twice. `SmartInputBar` now has a `_saving` guard: `_submit` and `_save` return early while a
  save runs, the Send button and the preview's Save are disabled (the card shows busy), and the flag is
  cleared in a `finally`.
- **Wrong currency fixed.** A preview that started as a task (so it had no currency) and was switched to
  Expense with the type chip showed "Amount (MYR)" and saved the expense in MYR, whatever the settings
  currency was. `ParsePreviewCard` now takes a `currency` (the settings currency, passed by the bar) to use
  when the result has none. `SmartInput.save` also fills in the settings currency for an expense that has
  none.

## Files/areas touched
- lib/features/input/widgets/smart_input_bar.dart
- lib/features/input/widgets/parse_preview_card.dart
- lib/features/input/providers.dart
- test/features/input/smart_input_test.dart
- docs/DECISIONS.md

## Tests added
- "Save and Enter while saving do not save twice": the item repository's save waits on a gate, and Save,
  Save and Enter give exactly one item.
- "switching the type to Expense uses the settings currency": with IDR settings, "beli buku" → Expense →
  amount 45000 is saved as IDR 45000.
- The full suite has 535 tests and all pass. `flutter analyze` reports no issues.

## Decisions made
- See DECISIONS [polish-4].

## Known gaps / TODO for later increments
- `outcomeOf` still falls back to 'MYR' when called directly without a currency. Its only caller is
  `SmartInput.save`, which now always passes a currency for expenses.
- Other core-loop areas (onboarding, close-day, reminders) were not re-read in this pass.
