STATUS: PARTIAL

The code is complete and the changed test files pass, but `flutter analyze` and the full test suite were not run, as this run's rules forbid them. Change this to DONE once both pass.

## What was built
- Close-the-day sheet redesigned: date-only header, Today section, Spending today section, structured Tomorrow list, pinned Good night footer.
- Parser understands end times with no start (sampe, sampai, hingga, sehingga, s/d, until, till, to) and `malem`.

## Files/areas touched
- `lib/features/briefing/widgets/`: `close_day_sheet.dart`, new `close_day_spending.dart`, new `close_day_tomorrow.dart`.
- `lib/domain/engines/close_day.dart`: `tomorrowRows`, `expensesOn`, `totalIn`.
- `lib/features/today/widgets/`: `class_block.dart` (status helpers now public), `timeline_blocks.dart` (`StatusBadge` semantics).
- `lib/domain/parsing/`: `time_parser.dart`, `local_parser.dart`, `vocab.dart`.
- l10n EN + ID.

## Tests added
- `local_parser_test.dart`: group `end times`.
- `close_day_test.dart`: `tomorrowRows`, `expensesOn`, `totalIn`.
- `close_day_sheet_test.dart`: rewritten for the new sheet, including 360 dp at text scale 1.3.

## Decisions made
See the `[13-close-day]` lines in `docs/DECISIONS.md`.

## Known gaps / TODO for later increments
- Run `flutter analyze` and the full `flutter test` suite.
- Check on a device: keyboard behaviour with the draggable sheet, and the row fade-in.
- The Gemini prompt was not changed, so input the local parser still misses can get a wrong end time from AI.
