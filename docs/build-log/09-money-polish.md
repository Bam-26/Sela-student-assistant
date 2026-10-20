STATUS: DONE

## What was built
- **Money aggregation** (pure Dart, `domain/engines/money_summary.dart`):
  - `moneyTotals` (today / Monday–Sunday week / calendar month)
  - `monthByCategory` (largest first, empty categories hidden)
  - `groupByDay` (newest day first, with day totals)
  - Only the settings currency is summed.
- **Money tab** (SPEC F11), `features/money/`:
  - Three playful stat cards (Today sunny, This week mint, This month brand) with an icon badge. Amounts scale down to fit.
  - "This month by category" card with custom-painted horizontal bars (`CategoryBarPainter`) in category colors. The bars grow in, and are instant with reduced motion.
  - Expenses grouped by day ("Today", "Yesterday", "Mon 19 Oct", each with a day total). Swipe left deletes, with an Undo snackbar; tap edits.
  - Extended "+ Add expense" FAB. The empty state has the mascot and an add button.
  - Add/edit sheet: amount with a currency prefix, category chips, note, date. Validation is "Enter an amount above 0."
  - Money uses intl currency formatting in the UI locale: `formatCurrency` / `Fmt.money` gives "RM12.50" and "Rp15.000".
- **Settings complete** (SPEC F14):
  - New "Courses" row and a one-line AI explanation under the AI toggle.
  - **Your data**:
    - Export backup: JSON, `sela-backup-YYYY-MM-DD.json`, through the share_plus share sheet.
    - Import backup: file_picker `.json`, a "Replace all data?" confirmation, a snackbar for an invalid file, then settings reload.
    - Reset all data: two confirmations, then `BackupService.resetAll()`, then back to onboarding.
  - **About**: mascot, "Version x (build)" (package_info_plus) and tagline, plus Open-source licenses (`showLicensePage`). The Plus Jakarta Sans OFL is registered in `LicenseRegistry`.
  - Settings shows a loading or error state while settings load.
- **Polish pass**:
  - Shared `LoadingState` / `ErrorState` / `AsyncBody`. They are used by Money, Settings, Today, the Day page, the week and month views, Someday and Notes, so there is no empty-state flash while loading and a friendly message if a stream fails.
  - Haptics (`core/haptics.dart`): item save, done, move and delete; Put it here; smart-input save; expense save and delete; backup and reset; tab change; category chips.
  - Reduced motion is respected by the new bar animation. Existing animations already handled it.
  - New code uses the spacing tokens (4/8/12/16/24/32).
  - Text scale 1.3: Today, Calendar and Money were checked at 360×740 dp in EN and ID. No overflow was found.
- **Docs**:
  - Portfolio `README.md`: pitch, features, screenshot table, mermaid architecture diagram, increments table, key engineering decisions, run, Firebase AI Logic steps, tests, credits.
  - `docs/screenshots/README.md` (how to capture).
  - `docs/FIREBASE_SETUP.md` (detailed, in Indonesian, with troubleshooting).
  - The ARCHITECTURE packages table now lists package_info_plus.

## Files/areas touched
- **pubspec**: share_plus ^13.3.1, package_info_plus ^10.2.2, and `assets/fonts/OFL.txt` as an asset. The lock file also changed.
- **Core**:
  - lib/core/{format.dart, haptics.dart (new), providers.dart}
  - lib/core/widgets/{async_states.dart (new), app_shell.dart}
  - The l10n ARB files (EN and ID, 46 strings) and the regenerated code.
- **Domain**:
  - lib/domain/engines/money_summary.dart (new)
  - lib/domain/services/{backup_file_service.dart (new), backup_service.dart (`resetAll`)}
- **Data**: lib/data/services/{platform_backup_file_service.dart (new), json_backup_service.dart}.
- **Features**:
  - lib/features/money/** (providers, category_style, screen, and widgets: money_totals, category_bars, expense_day_list, expense_editor_sheet)
  - lib/features/settings/{screens/settings_screen.dart, widgets/data_settings.dart, widgets/about_settings.dart}
  - Loading/error states and haptics in today_screen, day_screen, week_page, month_view, someday_screen, notes_screen, items/providers, suggestions/providers and smart_input_bar.
- **App**: lib/main.dart (font license).
- **Test helpers**: `FakeBackupFileService`. `pumpSelaApp` now overrides the backup file service and the app version.
- **Docs**: README.md, docs/FIREBASE_SETUP.md, docs/screenshots/README.md, docs/ARCHITECTURE.md, docs/DECISIONS.md.

## Tests added
25 new tests. The full suite has 489 tests and all pass; analyze reports no issues.
- `test/domain/engines/money_summary_test.dart` (7):
  - Boundaries: the first and last minute of the day, Monday at 00:00, the Sunday before, the Sunday ending the week, next Monday, the 1st of the month, the last day of the previous month, and last year.
  - A week that spans two months.
  - Only the main currency counts.
  - Zeros.
  - Category sums, order, skipping and ties.
  - Day grouping and ordering, and day totals.
- `test/core/format_money_test.dart` (1): intl currency formatting for MYR, IDR, USD and a free-text code.
- `test/features/money/money_screen_test.dart` (5):
  - Totals from a fake repo (RM12.50 / RM17.50 / RM40.50), category bars, and the day list.
  - Swipe delete updates the totals, and undo restores.
  - Add: validation, then save (amount, category, note, spentAt = now), then the totals update. Tap to edit keeps the time.
  - Empty state, then the first expense.
  - A failing stream shows the error state.
- `test/features/settings/backup_settings_test.dart` (6):
  - Export shares a dated JSON containing everything.
  - Import after confirming (cancel first) replaces data and reloads settings.
  - An invalid file is rejected and data stays.
  - Picking nothing does nothing.
  - Reset needs both confirmations, the second can be cancelled, and it ends on onboarding.
  - About shows the version and the licenses page.
- `test/features/text_scale_test.dart` (6): text scale 1.3 at 360×740 in EN and ID with no overflow:
  - Today, scrolled.
  - Calendar week, all days, month and the Day page.
  - Money, scrolled, plus the editor.

## Decisions made
See the docs/DECISIONS.md entries tagged [09-money-polish]:
- the money aggregation rules and currency handling
- intl formatting
- category colors
- the expense sheet's time rules
- the backup file service, import confirmation and reload
- reset semantics
- about and licenses
- loading and error states
- haptics
- the text-scale check

## Known gaps / TODO for later increments
- **Not built for Android here.** There is no Android SDK on this machine. share_plus and package_info_plus are standard plugins, but the share sheet and file picker are unverified on a device. Tests use `FakeBackupFileService`.
- **Import confirmation comes before validation.** The user confirms "Replace all data?" before we know whether the file is valid. An invalid file is still rejected safely, with data untouched.
- **Import and reset are not one DB transaction.** Each repository's `replaceAll` is atomic on its own; see the 01-data decision.
- **Money totals use one currency.** Expenses in another currency are listed but not summed, and there is no conversion.
- **Today's error state has no retry button.** Its message asks the user to try again later. Money and Settings do have retry.
- **No screenshots yet.** The README image links point to `docs/screenshots/*.png`, which still need capturing (see the guide there).
- **Unused leftovers.** `PlaceholderScreen` and the `emptySettings`, `emptyCalendar` and `emptyRules` strings are now unused but kept.
- **`week_page.dart` is about 320 lines**, slightly over the guideline.
