import '../entities/app_settings.dart';

/// User preferences. Unsaved values come back as [AppSettings] defaults.
abstract interface class SettingsRepository {
  Stream<AppSettings> watch();

  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}
