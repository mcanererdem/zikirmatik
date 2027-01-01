import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('trophies become visible before unlock flags are persisted', () {
    final source = File('lib/screens/kupa_screen_new.dart').readAsStringSync();
    final refresh = source.indexOf('Future<void> _refreshData()');
    final persist = source.indexOf('await _persistUnlockedCups(prefs);', refresh);
    final visible = source.indexOf('_isLoading = false;', refresh);
    expect(refresh, greaterThanOrEqualTo(0));
    expect(visible, greaterThan(refresh));
    expect(persist, greaterThan(visible));
  });

  test('leaderboard open fetches the five boards together', () {
    final source =
        File('lib/screens/leaderboard_screen.dart').readAsStringSync();
    final fetch = source.indexOf('Future<void> _fetchAndCacheAllDatasets()');
    expect(fetch, greaterThanOrEqualTo(0));
    final body = source.substring(fetch, fetch + 1800);
    expect(body.contains('await Future.wait(['), isTrue);
    expect(body.contains('getAllTimeLeaderboard'), isTrue);
    expect(body.contains('getDailyLeaderboard'), isTrue);
    expect(body.contains('getWeeklyLeaderboard'), isTrue);
    expect(body.contains('getMonthlyLeaderboard'), isTrue);
    expect(body.contains('getCupLeaderboard'), isTrue);
  });

  test('home still waits for the saved guest id before settings finish', () {
    final source = File('lib/screens/home_page.dart').readAsStringSync();
    final generate = source.indexOf('Future<void> _generateUserId()');
    expect(generate, greaterThanOrEqualTo(0));
    final body = source.substring(generate, generate + 220);
    expect(body.contains('_currentUserId = await WidgetService.ensureUserId();'), isTrue);
    expect(body.contains('millisecondsSinceEpoch'), isFalse);
  });

  test('statistics loading still offers a back button', () {
    final source =
        File('lib/screens/statistics_screen_new.dart').readAsStringSync();
    final loading = source.indexOf('child: _isLoading');
    expect(loading, greaterThanOrEqualTo(0));
    expect(
      source.substring(loading, loading + 700).contains('Navigator.pop(context)'),
      isTrue,
    );
  });
}
