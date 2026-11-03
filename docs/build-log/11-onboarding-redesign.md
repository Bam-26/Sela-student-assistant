STATUS: PARTIAL

`flutter analyze` and `flutter test` were not run, at the user's request. Change this to DONE once both pass.

## What was built
- Onboarding reduced from 8 screens to 4, with a feature overview, labelled step progress, Back and Skip, and restore from backup.
- Part B: dark-mode text on brand, new greeting ranges, meal-time suggestion text and timing, example chips on Today's empty state.

## Files/areas touched
- `lib/features/onboarding/`, `lib/core/widgets/pickers.dart`, `lib/core/theme/`, `lib/core/greeting.dart`, `lib/core/l10n/`
- `lib/domain/engines/suggestion_engine.dart`, `lib/features/suggestions/widgets/sela_card.dart`
- `lib/features/input/`, `lib/features/today/screens/today_screen.dart`, `lib/features/settings/widgets/data_settings.dart`, `lib/features/calendar/widgets/week_grid_parts.dart`

## Tests added
None, at the user's request. Existing onboarding, journey, greeting and suggestion engine tests were adjusted but not run.

## Decisions made
See the `[11-onboarding]` entries in `docs/DECISIONS.md`.

## Known gaps / TODO for later increments
- The increment's new tests are not written: Skip and Back behaviour, restore path, text scale, `DayPeriod` and meal timing additions, dark contrast.
- Layout at 360 dp and text scale 1.3 was reviewed from the code only.
