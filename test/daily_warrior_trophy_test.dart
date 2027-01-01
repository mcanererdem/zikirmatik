import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_app/utils/daily_count_keys.dart';
import 'package:zikirmatik_app/utils/daily_warrior_trophy.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final today = DateTime(2027, 1, 1);

  test('unlocks from the canonical daily count of 1000', () async {
    SharedPreferences.setMockInitialValues({
      DailyCountKeys.canonicalKey(today): 1000,
    });
    final prefs = await SharedPreferences.getInstance();
    expect(
      DailyWarriorTrophy.isUnlockedToday(
        prefs: prefs,
        userId: 'user_test',
        now: today,
      ),
      isTrue,
    );
  });

  test('stays locked below 1000 when the flag is from another day', () async {
    SharedPreferences.setMockInitialValues({
      DailyCountKeys.canonicalKey(today): 12,
      DailyWarriorTrophy.unlockedKey('user_test'): true,
      DailyWarriorTrophy.lastCheckKey('user_test'): '2026_12_31',
    });
    final prefs = await SharedPreferences.getInstance();
    expect(
      DailyWarriorTrophy.isUnlockedToday(
        prefs: prefs,
        userId: 'user_test',
        now: today,
      ),
      isFalse,
    );
  });

  test('honors today\'s unlock flag when the home check already ran', () async {
    SharedPreferences.setMockInitialValues({
      DailyCountKeys.canonicalKey(today): 40,
      DailyWarriorTrophy.unlockedKey('user_test'): true,
      DailyWarriorTrophy.lastCheckKey('user_test'): '2027_1_1',
    });
    final prefs = await SharedPreferences.getInstance();
    expect(
      DailyWarriorTrophy.isUnlockedToday(
        prefs: prefs,
        userId: 'user_test',
        now: today,
      ),
      isTrue,
    );
  });
}
