import 'dart:convert';

import '../../domain/entities/daily_inspiration.dart';
import '../../domain/services/inspiration_service.dart';
import '../db/database.dart';

/// One JSON row in the settings table. It isn't a setting, so it stays out of
/// backups: the next day simply picks a new line.
class DriftInspirationStore implements InspirationStore {
  DriftInspirationStore(this._db);

  static const _key = 'inspirationState';

  final AppDatabase _db;

  @override
  Future<InspirationState> load() async {
    final row = await (_db.select(
      _db.settingsTable,
    )..where((t) => t.key.equals(_key))).getSingleOrNull();
    if (row == null) return const InspirationState();
    try {
      final json = jsonDecode(row.value);
      return json is Map<String, Object?>
          ? InspirationState.fromJson(json)
          : const InspirationState();
    } on Object {
      return const InspirationState();
    }
  }

  @override
  Future<void> save(InspirationState state) => _db
      .into(_db.settingsTable)
      .insertOnConflictUpdate(
        SettingsTableCompanion.insert(
          key: _key,
          value: jsonEncode(state.toJson()),
        ),
      );
}
