import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('widget sync creates the local user id before applying pending taps', () {
    final source = File('lib/services/widget_service.dart').readAsStringSync();
    expect(source.contains('static Future<String> ensureUserId()'), isTrue);
    final sync = source.indexOf('static Future<int> syncWidgetCounter()');
    expect(sync, greaterThanOrEqualTo(0));
    final body = source.substring(sync);
    expect(body.contains('await ensureUserId()'), isTrue);
    expect(body.contains('userId: userId'), isTrue);
  });

  test('home load uses the same local user id helper', () {
    final source = File('lib/screens/home_page.dart').readAsStringSync();
    expect(source.contains('WidgetService.ensureUserId()'), isTrue);
  });
}
