import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_app/services/settings_service.dart';
import 'package:zikirmatik_app/utils/daily_count_keys.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final today = DateTime(2027, 1, 1);

  test('daily count prefers the canonical key the counter writes', () async {
    SharedPreferences.setMockInitialValues({
      DailyCountKeys.canonicalKey(today): 12,
      DailyCountKeys.legacyKey(today, 'user_test'): 40,
    });
    expect(await SettingsService().getDailyCount(today), 12);
  });

  test('daily count continues from a leftover user-suffixed key', () async {
    SharedPreferences.setMockInitialValues({
      DailyCountKeys.legacyKey(today, 'user_test'): 999,
    });
    expect(await SettingsService().getDailyCount(today), 999);
  });

  test('missing daily keys count as zero', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await SettingsService().getDailyCount(today), 0);
  });
}
