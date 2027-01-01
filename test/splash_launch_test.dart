import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/screens/splash_screen.dart';
import 'package:zikirmatik_app/ui/launch_brand.dart';
import 'package:zikirmatik_app/utils/localizations.dart';
import 'package:zikirmatik_app/utils/initial_language.dart';

void main() {
  test('every supported language has a short launch greeting', () {
    const expected = {
      'tr': 'Selamün aleyküm',
      'en': 'Peace be upon you',
      'ar': 'السلام عليكم',
      'id': "Assalamu'alaikum",
      'ur': 'السلام علیکم',
      'bn': 'আসসালামু আলাইকুম',
      'ms': 'Assalamualaikum',
      'fa': 'سلام علیکم',
      'fr': 'Assalamu alaykum',
      'zh': '你好',
      'ja': 'こんにちは',
      'ru': 'Здравствуйте',
      'de': 'Hallo',
      'sw': 'Assalamu alaikum',
      'ha': 'Assalamu alaikum',
    };

    expect(supportedAppLanguages, expected.keys.toSet());
    for (final entry in expected.entries) {
      expect(AppLocalizations(entry.key).launchGreeting, entry.value);
    }
  });

  test('native launch assets keep the crescent on the calm brand color', () {
    final v21 = File('android/app/src/main/res/drawable-v21/launch_background.xml')
        .readAsStringSync();
    final base = File('android/app/src/main/res/drawable/launch_background.xml')
        .readAsStringSync();
    expect(v21.contains('@drawable/splash_mark'), isTrue);
    expect(base.contains('@drawable/splash_mark'), isTrue);
    expect(v21.contains('@drawable/launch_greeting'), isTrue);
    expect(v21.contains('?android:colorBackground'), isFalse);

    expect(
      File('android/app/src/main/res/drawable-tr-mdpi/launch_greeting.png')
          .existsSync(),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/values-tr/strings.xml')
          .readAsStringSync()
          .contains('Selamün aleyküm'),
      isTrue,
    );
    expect(
      File('ios/Runner/tr.lproj/LaunchScreen.strings')
          .readAsStringSync()
          .contains('Selamün aleyküm'),
      isTrue,
    );

    final colors =
        File('android/app/src/main/res/values/colors.xml').readAsStringSync();
    expect(colors.contains('#10243A'), isTrue);

    final v31 = File('android/app/src/main/res/values-v31/styles.xml')
        .readAsStringSync();
    expect(v31.contains('windowSplashScreenAnimatedIcon'), isTrue);
    expect(v31.contains('@drawable/splash_icon'), isTrue);

    final launchImage = File(
      'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png',
    );
    final bytes = launchImage.readAsBytesSync();
    expect(bytes.length, greaterThan(200));
    final size = _pngSize(bytes);
    expect(size.$1, greaterThan(1));
    expect(size.$2, greaterThan(1));

    final storyboard =
        File('ios/Runner/Base.lproj/LaunchScreen.storyboard').readAsStringSync();
    expect(storyboard.contains('LaunchImage'), isTrue);
    expect(storyboard.contains('Peace be upon you'), isTrue);
    expect(storyboard.contains('red="1" green="1" blue="1"'), isFalse);
  });

  test('splash and main no longer hardcode the old launch copy', () {
    final splash = File('lib/screens/splash_screen.dart').readAsStringSync();
    final main = File('lib/main.dart').readAsStringSync();
    expect(splash.contains('v1.0.0'), isFalse);
    expect(splash.contains('Yükleniyor'), isFalse);
    expect(splash.contains('Zikir Huzuru'), isFalse);
    expect(splash.contains('launchGreeting'), isTrue);
    expect(main.contains('milliseconds: 100'), isFalse);
    expect(main.contains('LaunchBrand.hold'), isTrue);
    expect(LaunchBrand.hold.inMilliseconds, lessThan(1200));
  });

  testWidgets('splash greets in the app language and shows the real version',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          localizations: AppLocalizations('tr'),
          version: '1.4.15',
        ),
      ),
    );

    expect(find.text('Selamün aleyküm'), findsOneWidget);
    expect(find.text('v1.4.15'), findsOneWidget);
    expect(find.text('v1.0.0'), findsNothing);
    expect(find.text('Yükleniyor...'), findsNothing);

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          localizations: AppLocalizations('en'),
          version: '1.4.15',
        ),
      ),
    );
    expect(find.text('Peace be upon you'), findsOneWidget);
  });
}

(int, int) _pngSize(Uint8List bytes) {
  final width = ByteData.sublistView(bytes, 16, 20).getUint32(0);
  final height = ByteData.sublistView(bytes, 20, 24).getUint32(0);
  return (width, height);
}
