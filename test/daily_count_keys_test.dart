import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/daily_count_keys.dart';

void main() {
  test('canonical daily keys written by the counter are parsed', () {
    final date = DailyCountKeys.parseDate('daily_count_2026_12_31');
    expect(date, DateTime(2026, 12, 31));
    expect(DailyCountKeys.isCanonical('daily_count_2026_12_31'), isTrue);
  });

  test('legacy user-suffixed daily keys are parsed for that user only', () {
    expect(
      DailyCountKeys.parseDate('daily_count_2026_1_5_user_1', userId: 'user_1'),
      DateTime(2026, 1, 5),
    );
    expect(
      DailyCountKeys.parseDate('daily_count_2026_1_5_user_1', userId: 'other'),
      isNull,
    );
    expect(DailyCountKeys.isCanonical('daily_count_2026_1_5_user_1'), isFalse);
  });

  test('unrelated keys are ignored', () {
    expect(DailyCountKeys.parseDate('total_zikrs_user_1'), isNull);
    expect(DailyCountKeys.parseDate('daily_count_bad'), isNull);
  });

  test('Daily Warrior reads the canonical daily key the counter writes', () {
    final date = DateTime(2026, 12, 31);
    expect(DailyCountKeys.canonicalKey(date), 'daily_count_2026_12_31');
    expect(
      DailyCountKeys.legacyKey(date, 'user_1'),
      'daily_count_2026_12_31_user_1',
    );
    expect(
      DailyCountKeys.readCount(canonicalCount: 1000, legacyCount: 12),
      1000,
    );
    expect(
      DailyCountKeys.readCount(canonicalCount: null, legacyCount: 1000),
      1000,
    );
    expect(
      DailyCountKeys.readCount(canonicalCount: 0, legacyCount: 1000),
      0,
    );
  });
}
