import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether this install has already created a Supabase profile row.
class CloudProfileFlag {
  CloudProfileFlag._();

  static const String prefsKey = 'cloud_profile_created';

  static Future<bool> wasCreated() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(prefsKey) ?? false) return true;
    if (prefs.getBool('show_in_leaderboard') ?? false) {
      await prefs.setBool(prefsKey, true);
      return true;
    }
    return false;
  }

  static Future<void> markCreated() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefsKey, true);
  }

  /// Older installs that already share have a cloud row even if the flag is new.
  static Future<void> markCreatedIfSharingOn() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('show_in_leaderboard') ?? false) {
      await prefs.setBool(prefsKey, true);
    }
  }
}
