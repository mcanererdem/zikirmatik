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
}
