import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/initial_language.dart';
import 'package:zikirmatik_app/utils/leaderboard_cache.dart';

void main() {
  test('stale or aged cache still shows the previous rows', () {
    final cached = [
      {'user_id': 'a', 'total_zikrs': 12},
    ];
    expect(LeaderboardCachePolicy.viewFor(cached), LeaderboardCacheView.rows);
    expect(LeaderboardCachePolicy.viewFor(const []), LeaderboardCacheView.empty);
    expect(LeaderboardCachePolicy.viewFor(null), LeaderboardCacheView.missing);
  });

  test('failed refresh keeps the previous board', () {
    expect(LeaderboardCachePolicy.clearCacheBeforeRefresh, isFalse);
    expect(
      LeaderboardCachePolicy.shouldKeepPreviousBoard(
        cacheHasEntries: true,
        boardHasRows: false,
      ),
      isTrue,
    );
    expect(
      LeaderboardCachePolicy.shouldKeepPreviousBoard(
        cacheHasEntries: false,
        boardHasRows: true,
      ),
      isTrue,
    );
    expect(
      LeaderboardCachePolicy.shouldKeepPreviousBoard(
        cacheHasEntries: false,
        boardHasRows: false,
      ),
      isFalse,
    );
  });

  test('period query errors do not fall back to all-time totals', () {
    expect(
      LeaderboardCachePolicy.periodRowsAfterQueryError(networkError: false),
      isEmpty,
    );
    expect(
      () => LeaderboardCachePolicy.periodRowsAfterQueryError(networkError: true),
      throwsStateError,
    );

    final source = File('lib/services/supabase_service.dart').readAsStringSync();
    for (final method in [
      'getDailyLeaderboard',
      'getWeeklyLeaderboard',
      'getMonthlyLeaderboard',
    ]) {
      final start = source.indexOf('Future<List<Map<String, dynamic>>> $method');
      expect(start, greaterThanOrEqualTo(0), reason: method);
      final next = source.indexOf('Future<', start + 10);
      final body = source.substring(start, next == -1 ? source.length : next);
      expect(body.contains(".from('users')"), isFalse, reason: method);
      expect(body.contains('total_zikrs'), isTrue, reason: method);
      expect(body.contains("row['daily_count']") ||
          body.contains("row['weekly_count']") ||
          body.contains("row['monthly_count']"), isTrue, reason: method);
      expect(body.contains('rethrow'), isTrue, reason: method);
      expect(
        body.contains('if (_isNetworkError(e)) rethrow;'),
        isFalse,
        reason: method,
      );
    }
  });

  test('failed leaderboard reads rethrow so the last board can stay', () {
    final source = File('lib/services/supabase_service.dart').readAsStringSync();
    for (final method in [
      'getAllTimeLeaderboard',
      'getCupLeaderboard',
    ]) {
      final start = source.indexOf('Future<List<Map<String, dynamic>>> $method');
      expect(start, greaterThanOrEqualTo(0), reason: method);
      final next = source.indexOf('Future<', start + 10);
      final body = source.substring(start, next == -1 ? source.length : next);
      expect(body.contains('rethrow'), isTrue, reason: method);
    }
    expect(LeaderboardCachePolicy.clearCacheBeforeRefresh, isFalse);
  });

  test('fifteen languages stay available, including Turkish', () {
    expect(supportedAppLanguages.length, 15);
    expect(supportedAppLanguages.contains('tr'), isTrue);
  });
}
