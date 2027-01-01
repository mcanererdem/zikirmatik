import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reselecting the same dhikr does not wipe the session count', () {
    final source = File('lib/screens/home_page.dart').readAsStringSync();
    final start = source.indexOf('onZikrSelected:');
    expect(start, greaterThanOrEqualTo(0));
    final end = source.indexOf('onEditZikr:', start);
    expect(end, greaterThan(start));
    final body = source.substring(start, end);

    expect(body.contains('zikr.id != _selectedZikr?.id'), isTrue);
    expect(body.contains('if (zikrChanged)'), isTrue);
    expect(body.contains('_counterLogic.resetCounter()'), isTrue);

    final resetAt = body.indexOf('_counter = 0');
    final guardAt = body.indexOf('if (zikrChanged)');
    expect(resetAt, greaterThan(guardAt));
  });
}
