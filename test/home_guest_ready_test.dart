import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('home counting waits until the saved user id and count are loaded', () {
    final source = File('lib/screens/home_page.dart').readAsStringSync();
    expect(source.contains('bool _settingsReady = false;'), isTrue);
    expect(source.contains('if (!_settingsReady) return;'), isTrue);
    expect(
      source.contains("String _currentUserId = 'user_\${DateTime.now().millisecondsSinceEpoch}';"),
      isTrue,
    );

    final increment = source.indexOf('void _incrementCounter()');
    final reset = source.indexOf('void _resetCounter()');
    expect(increment, greaterThanOrEqualTo(0));
    expect(reset, greaterThan(increment));
    expect(
      source.substring(increment, increment + 80).contains('if (!_settingsReady) return;'),
      isTrue,
    );
    expect(
      source.substring(reset, reset + 80).contains('if (!_settingsReady) return;'),
      isTrue,
    );
  });

  test('guest counting does not require a login screen', () {
    final mainSource = File('lib/main.dart').readAsStringSync();
    expect(mainSource.contains('Login'), isFalse);
    expect(mainSource.contains('signIn'), isFalse);
    expect(File('lib/screens/home_page.dart').existsSync(), isTrue);
  });
}
