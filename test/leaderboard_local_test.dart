import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/leaderboard_local.dart';

void main() {
  test('offline fallback keeps only the local user count', () {
    final row = LeaderboardLocalFallback.currentUserRow(
      userId: 'user_1',
      displayName: 'Dhikr',
      totalZikrs: 42,
    );

    expect(row['user_id'], 'user_1');
    expect(row['total_zikrs'], 42);
    expect(row['display_name'], 'Dhikr');
    expect(row.containsValue('Ahmet Yılmaz'), isFalse);
    expect(row.containsValue('Mehmet Kaya'), isFalse);
  });
}
