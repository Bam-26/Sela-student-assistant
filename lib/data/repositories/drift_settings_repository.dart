import 'dart:convert';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../db/database.dart';

/// Settings as key/value rows: key = [AppSettings.toJson] field name,
/// value = that field JSON-encoded. Missing keys → defaults.
class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  AppSettings _map(List<SettingRow> rows) => AppSettings.fromJson({
    for (final row in rows) row.key: _decode(row.value),
  });

  Object? _decode(String value) {
    try {
      return jsonDecode(value);
    } on FormatException {
      return null;
    }
  }

  @override
  Stream<AppSettings> watch() =>
      _db.select(_db.settingsTable).watch().map(_map);

  @override
  Future<AppSettings> load() async =>
      _map(await _db.select(_db.settingsTable).get());

  @override
  Future<void> save(AppSettings settings) => _db.batch((b) {
    b.insertAllOnConflictUpdate(_db.settingsTable, [
      for (final entry in settings.toJson().entries)
        SettingsTableCompanion.insert(
          key: entry.key,
          value: jsonEncode(entry.value),
        ),
    ]);
  });
}
