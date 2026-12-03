import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/services/ai_key_store.dart';

/// [AiKeyStore] in the platform's encrypted storage (Android Keystore).
/// Its file is excluded from Android auto backup (res/xml backup rules).
class SecureAiKeyStore implements AiKeyStore {
  const SecureAiKeyStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  static String _name(String slot) => 'ai-key.$slot';

  @override
  Future<String?> read(String slot) async {
    try {
      final key = await _storage.read(key: _name(slot));
      return (key == null || key.isEmpty) ? null : key;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> write(String slot, String key) async {
    final value = key.trim();
    try {
      if (value.isEmpty) {
        await _storage.delete(key: _name(slot));
      } else {
        await _storage.write(key: _name(slot), value: value);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> delete(String slot) async {
    try {
      await _storage.delete(key: _name(slot));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> clear() async {
    try {
      await _storage.deleteAll();
      return true;
    } catch (_) {
      return false;
    }
  }
}
