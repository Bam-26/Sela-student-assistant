import 'package:flutter_riverpod/misc.dart';
import 'package:sela/core/providers.dart';
import 'package:sela/data/services/json_backup_service.dart';
import 'package:sela/domain/entities/app_settings.dart';

import 'fake_clock.dart';
import 'fake_repositories.dart';

/// One set of in-memory repositories, plus the provider overrides that put
/// them into a `ProviderScope` (so widget tests never open a real database).
class FakeData {
  FakeData({
    AppSettings settings = const AppSettings(),
    TransactionRunner? transaction,
  }) : settings = FakeSettingsRepository(settings),
       _transaction = transaction ?? ((action) => action());

  final items = FakeItemRepository();
  final expenses = FakeExpenseRepository();
  final schedule = FakeScheduleRepository();
  final rules = FakeRulesRepository();
  final FakeSettingsRepository settings;
  final feedback = FakeSuggestionFeedbackRepository();
  final TransactionRunner _transaction;

  JsonBackupService backupService(FakeClock clock) => JsonBackupService(
    items: items,
    expenses: expenses,
    schedule: schedule,
    rules: rules,
    settings: settings,
    feedback: feedback,
    clock: clock,
  );

  List<Override> get overrides => [
    transactionRunnerProvider.overrideWithValue(_transaction),
    itemRepositoryProvider.overrideWithValue(items),
    expenseRepositoryProvider.overrideWithValue(expenses),
    scheduleRepositoryProvider.overrideWithValue(schedule),
    rulesRepositoryProvider.overrideWithValue(rules),
    settingsRepositoryProvider.overrideWithValue(settings),
    suggestionFeedbackRepositoryProvider.overrideWithValue(feedback),
  ];
}
