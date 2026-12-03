/// Exports all user data to a JSON string and imports it back (replace).
abstract interface class BackupService {
  /// A self-describing JSON document with every entity and the settings.
  Future<String> exportJson();

  /// Replaces planning data/general settings with the backup's contents.
  /// Keeps this device's AI destinations/keys; restore cannot enable AI.
  ///
  /// The document is fully validated before anything is deleted; on invalid
  /// input a [BackupFormatException] is thrown and local data is untouched.
  Future<void> importJson(String json);

  /// Deletes ALL local data and restores default settings (so onboarding
  /// starts again).
  Future<void> resetAll();
}

class BackupFormatException implements Exception {
  const BackupFormatException(this.message);

  final String message;

  @override
  String toString() => 'BackupFormatException: $message';
}
