import 'dart:math';

import '../services/secure_storage_service.dart';
import 'cute_nickname.dart';

/// Public leaderboard identity: opaque username, generated display nickname.
class LeaderboardIdentity {
  static String opaqueUsernameFor(String userId) {
    final compact = userId.replaceAll('-', '').toLowerCase();
    final suffix = compact.length >= 10 ? compact.substring(0, 10) : compact;
    final cleaned = suffix.replaceAll(RegExp(r'[^a-z0-9]'), '');
    final body = cleaned.isEmpty ? 'anonuser01' : cleaned;
    final username = 'user_$body';
    return username.length <= 20 ? username : username.substring(0, 20);
  }

  static bool isOpaqueUsername(String? username) {
    if (username == null) return false;
    return RegExp(r'^user_[a-z0-9]{3,15}$').hasMatch(username.trim());
  }

  static Future<String> ensureOpaqueUsername({
    required String userId,
    required SecureStorageService storage,
  }) async {
    final existing = await storage.readWithMigration(
      secureKey: 'username_$userId',
      legacyPrefsKey: 'username_$userId',
    );
    if (isOpaqueUsername(existing)) return existing!.trim();
    final generated = opaqueUsernameFor(userId);
    await storage.write('username_$userId', generated);
    return generated;
  }

  /// Assign a cute nickname at opt-in. Replaces placeholders and free-text names.
  static Future<String> assignOnOptIn({
    required String userId,
    required SecureStorageService storage,
    Random? random,
  }) async {
    final existing = await storage.readWithMigration(
      secureKey: 'display_name_$userId',
      legacyPrefsKey: 'display_name_$userId',
    );
    if (existing != null && CuteNickname.isGeneratedShape(existing)) {
      return existing.trim();
    }
    final nickname = CuteNickname.generate(random);
    await storage.write('display_name_$userId', nickname);
    await ensureOpaqueUsername(userId: userId, storage: storage);
    return nickname;
  }

  static Future<String> regenerate({
    required String userId,
    required SecureStorageService storage,
    Random? random,
  }) async {
    final nickname = CuteNickname.generate(random);
    await storage.write('display_name_$userId', nickname);
    return nickname;
  }
}
