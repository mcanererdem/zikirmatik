import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_log.dart';

class SecureStorageService {
  SecureStorageService._();
  static final SecureStorageService instance = SecureStorageService._();

  static const FlutterSecureStorage _secure = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static String _fallbackKey(String key) => 'secure_fallback_$key';

  Future<void> _writeFallback(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fallbackKey(key), value);
  }

  Future<String?> _readFallback(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_fallbackKey(key));
    if (value == null || value.isEmpty) return null;
    return value;
  }

  Future<void> _deleteFallback(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_fallbackKey(key));
  }

  Future<String?> read(String key) async {
    try {
      final value = await _secure.read(key: key);
      if (value != null && value.isNotEmpty) {
        return value;
      }
      return _readFallback(key);
    } catch (e) {
      appLog('Secure storage read failed, using local fallback: $e');
      return _readFallback(key);
    }
  }

  Future<void> write(String key, String value) async {
    try {
      await _secure.write(key: key, value: value);
      await _deleteFallback(key);
    } catch (e) {
      await _writeFallback(key, value);
      appLog('Secure storage write failed, kept local fallback: $e');
    }
  }

  Future<void> delete(String key) async {
    await _deleteFallback(key);
    try {
      await _secure.delete(key: key);
    } catch (e) {
      appLog('Secure storage delete failed: $e');
    }
  }

  Future<String?> readWithMigration({
    required String secureKey,
    required String legacyPrefsKey,
  }) async {
    final secureValue = await read(secureKey);
    if (secureValue != null && secureValue.isNotEmpty) {
      return secureValue;
    }

    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(legacyPrefsKey);
    if (legacy != null && legacy.isNotEmpty) {
      await write(secureKey, legacy);
      await prefs.remove(legacyPrefsKey);
      return legacy;
    }
    return null;
  }
}
