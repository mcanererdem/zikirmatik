import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/widget_action_guard.dart';

void main() {
  test('count actions apply only from this app widget with a matching token', () {
    expect(
      WidgetActionGuard.shouldApplyCountAction(
        action: WidgetActionGuard.incrementAction,
        fromOwnWidget: true,
        token: 'abc',
        expectedToken: 'abc',
      ),
      isTrue,
    );
    expect(
      WidgetActionGuard.shouldApplyCountAction(
        action: WidgetActionGuard.incrementAction,
        fromOwnWidget: false,
        token: 'abc',
        expectedToken: 'abc',
      ),
      isFalse,
    );
    expect(
      WidgetActionGuard.shouldApplyCountAction(
        action: WidgetActionGuard.resetAction,
        fromOwnWidget: true,
        token: 'other',
        expectedToken: 'abc',
      ),
      isFalse,
    );
  });

  test('external view intents cannot change the count', () {
    expect(
      WidgetActionGuard.shouldIgnoreExternalViewIntent(
        scheme: 'homewidget',
        host: 'increment',
        path: '/',
      ),
      isTrue,
    );
    expect(
      WidgetActionGuard.shouldIgnoreExternalViewIntent(
        scheme: 'https',
        host: 'example.com',
        path: '/reset',
      ),
      isTrue,
    );
  });

  test('widget provider stays exported only for updates and count actions use a private receiver', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest.contains('android:name="com.mcanererdem.zikirmatik.ZikrWidgetProvider"'), isTrue);
    expect(manifest.contains('INCREMENT_COUNTER'), isFalse);
    expect(manifest.contains('RESET_COUNTER'), isFalse);
    expect(manifest.contains('homewidget'), isFalse);
    expect(
      manifest.contains('android:name="com.mcanererdem.zikirmatik.ZikrWidgetActionReceiver"'),
      isTrue,
    );
    expect(manifest.contains('android:exported="false"'), isTrue);
    expect(manifest.contains('android:usesCleartextTraffic="false"'), isTrue);
    expect(manifest.contains('android:allowBackup="true"'), isTrue);

    final provider = File(
      'android/app/src/main/kotlin/com/mcanererdem/zikirmatik/ZikrWidgetProvider.kt',
    ).readAsStringSync();
    expect(provider.contains('FLAG_IMMUTABLE'), isTrue);
    expect(provider.contains('FLAG_MUTABLE'), isFalse);
    expect(provider.contains('ZikrWidgetActionReceiver'), isTrue);

    final receiver = File(
      'android/app/src/main/kotlin/com/mcanererdem/zikirmatik/ZikrWidgetActionReceiver.kt',
    ).readAsStringSync();
    expect(receiver.contains('shouldApplyCountAction'), isTrue);
  });
}
