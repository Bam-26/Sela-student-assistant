import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../data/db/database.dart';
import '../data/repositories/drift_expense_repository.dart';
import '../data/repositories/drift_item_repository.dart';
import '../data/repositories/drift_rules_repository.dart';
import '../data/repositories/drift_schedule_repository.dart';
import '../data/repositories/drift_settings_repository.dart';
import '../data/repositories/drift_suggestion_feedback_repository.dart';
import '../data/services/byok_text_ai.dart';
import '../data/services/disabled_ai_service.dart';
import '../data/services/gemini_ai_service.dart';
import '../data/services/json_backup_service.dart';
import '../data/services/local_notification_scheduler.dart';
import '../data/services/platform_backup_file_service.dart';
import '../data/services/platform_timetable_file_picker.dart';
import '../data/services/secure_ai_key_store.dart';
import '../domain/entities/ai_engine.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/time_types.dart';
import '../domain/repositories/expense_repository.dart';
import '../domain/repositories/item_repository.dart';
import '../domain/repositories/rules_repository.dart';
import '../domain/repositories/schedule_repository.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/repositories/suggestion_feedback_repository.dart';
import '../domain/services/ai_key_store.dart';
import '../domain/services/ai_service.dart';
import '../domain/services/backup_file_service.dart';
import '../domain/services/backup_service.dart';
import '../domain/services/notification_scheduler.dart';
import '../domain/services/timetable_file_picker.dart';

import 'ai_providers.dart';
import 'clock.dart';

/// The app-wide clock. Override in tests with a `FakeClock`.
final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// "Now", refreshed at every minute boundary so time-based views (the
/// timeline's now-line, free slots) recompute. Reads [clockProvider].
final nowProvider = NotifierProvider<NowNotifier, DateTime>(NowNotifier.new);

class NowNotifier extends Notifier<DateTime> {
  Timer? _timer;

  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    ref.onDispose(() => _timer?.cancel());
    final now = clock.now();
    _schedule(clock, now);
    return now;
  }

  void _schedule(Clock clock, DateTime now) {
    _timer?.cancel();
    final untilNextMinute = Duration(
      seconds: 60 - now.second,
      milliseconds: -now.millisecond,
    );
    _timer = Timer(untilNextMinute, () {
      final next = clock.now();
      state = next;
      _schedule(clock, next);
    });
  }

  /// Re-reads the clock now (pull to refresh).
  void refresh() {
    final clock = ref.read(clockProvider);
    final now = clock.now();
    state = now;
    _schedule(clock, now);
  }
}

/// Today's date. Only changes at midnight, so widgets that need the date
/// but not the minute (calendar headers, month cells) don't rebuild on
/// every [nowProvider] tick.
final todayProvider = Provider<LocalDate>(
  (ref) => ref.watch(nowProvider.select(LocalDate.fromDateTime)),
);

/// Creates ids for new entities (UUID v4). Override in tests for stable ids.
final idGeneratorProvider = Provider<String Function()>(
  (ref) =>
      () => const Uuid().v4(),
);

/// Picks timetable HTML files. Tests override it with a fake.
final timetableFilePickerProvider = Provider<TimetableFilePicker>(
  (ref) => const PlatformTimetableFilePicker(),
);

/// Shares exported backups and picks backup files. Tests override it.
final backupFileServiceProvider = Provider<BackupFileService>(
  (ref) => const PlatformBackupFileService(),
);

/// "0.1.0 (1)" from the platform. Tests override it.
final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

/// Local notifications (briefings, reminders). Tests override it with a
/// fake so no plugin is ever called.
final notificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => LocalNotificationScheduler(),
);

/// The on-device database, opened lazily on first query.
/// Tests override the repository providers (in-memory fakes) instead.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.onDevice();
  ref.onDispose(db.close);
  return db;
});

final itemRepositoryProvider = Provider<ItemRepository>(
  (ref) => DriftItemRepository(ref.watch(databaseProvider)),
);

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) => DriftExpenseRepository(ref.watch(databaseProvider)),
);

final scheduleRepositoryProvider = Provider<ScheduleRepository>(
  (ref) => DriftScheduleRepository(ref.watch(databaseProvider)),
);

final rulesRepositoryProvider = Provider<RulesRepository>(
  (ref) => DriftRulesRepository(ref.watch(databaseProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(databaseProvider)),
);

final suggestionFeedbackRepositoryProvider =
    Provider<SuggestionFeedbackRepository>(
      (ref) => DriftSuggestionFeedbackRepository(ref.watch(databaseProvider)),
    );

/// Not wrapped in a DB transaction by default (each repository's
/// `replaceAll` is atomic on its own); see DECISIONS.
final backupServiceProvider = Provider<BackupService>(
  (ref) => JsonBackupService(
    items: ref.watch(itemRepositoryProvider),
    expenses: ref.watch(expenseRepositoryProvider),
    schedule: ref.watch(scheduleRepositoryProvider),
    rules: ref.watch(rulesRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    feedback: ref.watch(suggestionFeedbackRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Current settings; use [SettingsNotifier.save]/[SettingsNotifier.edit] to
/// change them (persists, then updates state).
final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  @override
  Future<AppSettings> build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> save(AppSettings settings) async {
    await _repo.save(settings);
    state = AsyncData(settings);
  }

  /// Applies [change] to the current (or default) settings and saves.
  Future<void> edit(AppSettings Function(AppSettings current) change) async {
    final current = state.value ?? await future;
    await save(change(current));
  }
}

/// Whether `Firebase.initializeApp` succeeded at startup (main.dart
/// overrides it). False until the user runs `flutterfire configure`.
final firebaseReadyProvider = Provider<bool>((ref) => false);

/// The user's own text AI when one is chosen (Settings → AI & Voice),
/// else Gemini through Firebase when that is set up, else a service that
/// never answers. Tests override it with a fake.
final aiServiceProvider = Provider<AiService>((ref) {
  final choice = ref.watch(settingsProvider.select((s) => s.value?.textAi));
  if (choice != null) {
    final keys = ref.watch(aiKeySlotsProvider).value ?? const <String>{};
    return ByokTextAi(
      choice: choice,
      keys: ref.watch(aiKeyStoreProvider),
      transport: ref.watch(aiTransportProvider),
      ready: textEngineStatus(choice, keys) == EngineStatus.ready,
      onReport: ref.read(aiUsageProvider.notifier).record,
    );
  }
  return ref.watch(firebaseReadyProvider)
      ? GeminiAiService()
      : const DisabledAiService();
});

/// The user's own AI keys (encrypted on the phone). Tests override it.
final aiKeyStoreProvider = Provider<AiKeyStore>(
  (ref) => const SecureAiKeyStore(),
);

/// Not configured / ready / switched off (Settings shows it).
final aiStatusProvider = Provider<AiStatus>(
  (ref) => aiStatusOf(
    available: ref.watch(aiServiceProvider).isAvailable,
    enabled: ref.watch(settingsProvider).value?.aiEnabled ?? true,
  ),
);
