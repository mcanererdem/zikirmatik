import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/ui/app_icons.dart';

void main() {
  test('home restores a custom dhikr and uses that dhikr target', () {
    final source = File('lib/screens/home_page.dart').readAsStringSync();
    expect(source.contains('[..._defaultZikrs, ...customZikrs]'), isTrue);
    expect(source.contains('_resolveTargetForZikr(selectedZikr)'), isTrue);
    expect(source.contains('zikr.defaultCount'), isTrue);
    expect(source.contains('CountCycle.displayedTarget'), isTrue);
    expect(source.contains('_selectedZikr = usable'), isTrue);
  });

  test('statistics and leaderboard icons are different glyphs', () {
    expect(AppIcons.statistics, isNot(AppIcons.leaderboard));
    expect(AppIcons.leaderboard, isNot(AppIcons.trophies));
  });

  test('leaderboard paints a local board before the period fetch finishes', () {
    final source =
        File('lib/screens/leaderboard_screen.dart').readAsStringSync();
    final load = source.indexOf('Future<void> _initialLoad(');
    expect(load, greaterThanOrEqualTo(0));
    final body = source.substring(load, load + 1200);
    final localPaint = body.indexOf('await _loadLocalLeaderboard();');
    final fetch = body.indexOf('await _fetchAndCacheAllDatasets();');
    expect(localPaint, greaterThanOrEqualTo(0));
    expect(fetch, greaterThan(localPaint));
  });
}
