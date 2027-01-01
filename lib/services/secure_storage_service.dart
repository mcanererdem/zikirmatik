import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        await _writeFallback(key, value);
        return value;
      }
    } catch (e) {
      debugPrint('Secure storage read failed, using local fallback: $e');
    }
    return _readFallback(key);
  }

  Future<void> write(String key, String value) async {
    await _writeFallback(key, value);
    try {
      await _secure.write(key: key, value: value);
    } catch (e) {
      debugPrint('Secure storage write failed, kept local fallback: $e');
    }
  }

  Future<void> delete(String key) async {
    await _deleteFallback(key);
    try {
      await _secure.delete(key: key);
    } catch (e) {
      debugPrint('Secure storage delete failed: $e');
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
