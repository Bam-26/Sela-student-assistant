/// Moves backup files in and out of the app (share sheet / file picker).
abstract interface class BackupFileService {
  /// Offers [json] as a file called [fileName] (e.g. the Android share
  /// sheet, so the user can save it to Drive or Files).
  Future<void> share(String json, String fileName);

  /// Lets the user pick a backup file; returns its text (null = cancelled).
  Future<String?> pickJson();
}
