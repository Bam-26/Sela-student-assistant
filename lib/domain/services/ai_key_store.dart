/// The user's own AI keys, one per slot (see `textKeySlot`). Kept apart from
/// settings so they never reach backups, exports or logs. Implementations
/// never throw: an unreadable key counts as missing.
abstract interface class AiKeyStore {
  Future<String?> read(String slot);

  /// Saves [key] (trimmed); an empty key deletes the slot. False when the
  /// platform refused, so the UI can say it was not saved.
  Future<bool> write(String slot, String key);

  Future<bool> delete(String slot);
  Future<bool> clear();
}
