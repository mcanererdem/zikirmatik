import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/localizations.dart';

void main() {
  const languages = [
    'tr',
    'en',
    'ar',
    'id',
    'ur',
    'bn',
    'ms',
    'fa',
    'fr',
    'zh',
    'ja',
    'ru',
    'de',
    'sw',
    'ha',
  ];

  test('Android manifest does not declare CAMERA', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest.contains('android.permission.CAMERA'), isFalse);
    expect(
      manifest.contains('android.permission.WRITE_EXTERNAL_STORAGE'),
      isTrue,
    );
  });

  test('profile photo picker opens the gallery and never the camera', () {
    final source = File('lib/screens/profile_screen.dart').readAsStringSync();
    expect(source.contains('source: ImageSource.gallery'), isTrue);
    expect(source.contains('useAndroidPhotoPicker = true'), isTrue);
    expect(source.contains('ImageSource.camera'), isFalse);
    expect(source.contains('pickVideo'), isFalse);
  });

  test('all 15 app languages remain available', () {
    final source = File('lib/utils/localizations.dart').readAsStringSync();
    for (final code in languages) {
      expect(source.contains("    '$code': {"), isTrue, reason: code);
      final localizations = AppLocalizations(code);
      expect(localizations.languageCode, code);
      expect(localizations.settings, isNotEmpty, reason: code);
      expect(localizations.settings, isNot('settings'), reason: code);
    }
  });
}
