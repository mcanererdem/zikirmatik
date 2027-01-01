import 'package:shared_preferences/shared_preferences.dart';
import 'daily_count_keys.dart';

/// Local Daily Warrior trophy: 1,000 dhikr on the current calendar day.
///
/// The home screen stores `daily_warrior_unlocked_<userId>` and clears it on a
/// new day. The trophies screen and share summary read today's count as well,
/// so the tile stays correct even if the home check has not run yet.
class DailyWarriorTrophy {
  static const String id = 'daily_warrior';
  static const int requirement = 1000;

  static String unlockedKey(String userId) => 'daily_warrior_unlocked_$userId';

  static String lastCheckKey(String userId) =>
      'last_achievement_check_$userId';

  static String todayKey(DateTime date) =>
      '${date.year}_${date.month}_${date.day}';

  static bool isUnlockedToday({
    required SharedPreferences prefs,
    required String userId,
    DateTime? now,
  }) {
    final date = now ?? DateTime.now();
    final todayCount = DailyCountKeys.readCount(
      canonicalCount: prefs.getInt(DailyCountKeys.canonicalKey(date)),
      legacyCount: prefs.getInt(DailyCountKeys.legacyKey(date, userId)),
    );
    if (todayCount >= requirement) return true;

    final flagged = prefs.getBool(unlockedKey(userId)) ?? false;
    if (!flagged) return false;
    final lastCheck = prefs.getString(lastCheckKey(userId)) ?? '';
    return lastCheck == todayKey(date);
  }
}
