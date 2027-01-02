import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/screens/splash_screen.dart';
import 'package:zikirmatik_app/ui/launch_brand.dart';
import 'package:zikirmatik_app/ui/launch_greeting.dart';
import 'package:zikirmatik_app/ui/launch_moon.dart';
import 'package:zikirmatik_app/utils/localizations.dart';
import 'package:zikirmatik_app/utils/initial_language.dart';

void main() {
  test('every supported language keeps the Arabic launch greeting', () {
    expect(supportedAppLanguages, hasLength(15));
    for (final code in supportedAppLanguages) {
      expect(AppLocalizations(code).launchGreeting, 'السلام عليكم');
      expect(AppLocalizations(code).launchSalawat, 'صلى الله عليه وسلم');
    }
    expect(LaunchBrand.greetingText, 'السلام عليكم');
    expect(LaunchBrand.salawatText, 'صلى الله عليه وسلم');
    expect(LaunchBrand.launchPhrase, 'السلام عليكم صلى الله عليه وسلم');
    expect(LaunchBrand.launchPhrase.contains('PBUH'), isFalse);
    expect(LaunchBrand.launchPhrase.contains('SAW'), isFalse);
    expect(LaunchBrand.launchPhrase.contains('pbuh'), isFalse);
  });

  test('native launch assets keep the full moon on the calm brand color', () {
    final v21 = File('android/app/src/main/res/drawable-v21/launch_background.xml')
        .readAsStringSync();
    final base = File('android/app/src/main/res/drawable/launch_background.xml')
        .readAsStringSync();
    expect(v21.contains('@drawable/splash_mark'), isTrue);
    expect(base.contains('@drawable/splash_mark'), isTrue);
    expect(v21.contains('@drawable/launch_greeting'), isTrue);
    expect(v21.contains('@drawable/launch_clouds'), isTrue);
    expect(base.contains('@drawable/launch_clouds'), isTrue);
    expect(v21.contains('android:width="216dp"'), isTrue);
    expect(v21.contains('android:gravity="bottom|left"'), isTrue);
    expect(v21.contains('android:gravity="top|center_horizontal"'), isTrue);
    expect(v21.contains('?android:colorBackground'), isFalse);

    expect(
      File('android/app/src/main/res/drawable-mdpi/launch_greeting.png')
          .existsSync(),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/drawable-nodpi/launch_clouds.png')
          .existsSync(),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/drawable-tr-mdpi/launch_greeting.png')
          .existsSync(),
      isFalse,
    );
    expect(
      File('android/app/src/main/res/values-tr/strings.xml')
          .readAsStringSync()
          .contains('السلام عليكم'),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/values-tr/strings.xml')
          .readAsStringSync()
          .contains('صلى الله عليه وسلم'),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/values/strings.xml')
          .readAsStringSync()
          .contains('السلام عليكم'),
      isTrue,
    );
    expect(
      File('android/app/src/main/res/values/strings.xml')
          .readAsStringSync()
          .contains('صلى الله عليه وسلم'),
      isTrue,
    );
    expect(
      File('ios/Runner/tr.lproj/LaunchScreen.strings')
          .readAsStringSync()
          .contains('صلى الله عليه وسلم'),
      isTrue,
    );
    expect(
      File('ios/Runner/en.lproj/LaunchScreen.strings')
          .readAsStringSync()
          .contains('صلى الله عليه وسلم'),
      isTrue,
    );

    final colors =
        File('android/app/src/main/res/values/colors.xml').readAsStringSync();
    expect(colors.contains('#1C4286'), isTrue);
    expect(LaunchBrand.background, const Color(0xFF1C4286));
    expect(LaunchBrand.greeting, const Color(0xFFF7F4EE));
    expect(LaunchBrand.glow, const Color(0xFFE2B540));

    final v31 = File('android/app/src/main/res/values-v31/styles.xml')
        .readAsStringSync();
    expect(v31.contains('windowSplashScreenAnimatedIcon'), isTrue);
    expect(v31.contains('@drawable/splash_icon'), isTrue);
    expect(v31.contains('windowSplashScreenBrandingImage'), isFalse);

    final splashMark = File(
      'android/app/src/main/res/drawable-mdpi/splash_mark.png',
    );
    expect(_pngSize(splashMark.readAsBytesSync()), (216, 216));

    final launchImage = File(
      'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png',
    );
    final bytes = launchImage.readAsBytesSync();
    expect(bytes.length, greaterThan(200));
    expect(_pngSize(bytes), (216, 216));

    final greetingPng = File(
      'android/app/src/main/res/drawable-mdpi/launch_greeting.png',
    );
    expect(_pngSize(greetingPng.readAsBytesSync()), (340, 176));

    final storyboard =
        File('ios/Runner/Base.lproj/LaunchScreen.storyboard').readAsStringSync();
    expect(storyboard.contains('LaunchImage'), isTrue);
    expect(storyboard.contains('LaunchClouds'), isTrue);
    expect(storyboard.contains('LaunchGreeting'), isTrue);
    expect(storyboard.contains('السلام عليكم'), isTrue);
    expect(storyboard.contains('صلى الله عليه وسلم'), isTrue);
    expect(storyboard.contains('Peace be upon you'), isFalse);
    expect(storyboard.contains('PBUH'), isFalse);
    expect(storyboard.contains('red="1" green="1" blue="1"'), isFalse);
    expect(storyboard.contains('0.10980392156862745'), isTrue);
    expect(storyboard.contains('constant="216"'), isTrue);
    expect(
      File('ios/Runner/Assets.xcassets/LaunchGreeting.imageset/LaunchGreeting.png')
          .existsSync(),
      isTrue,
    );
  });

  test('splash and main keep a readable hold and the settle motion', () {
    final splash = File('lib/screens/splash_screen.dart').readAsStringSync();
    final greeting =
        File('lib/ui/launch_greeting.dart').readAsStringSync();
    final main = File('lib/main.dart').readAsStringSync();
    expect(splash.contains('v1.0.0'), isFalse);
    expect(splash.contains('Yükleniyor'), isFalse);
    expect(splash.contains('Zikir Huzuru'), isFalse);
    expect(splash.contains('LaunchGreetingLockup'), isTrue);
    expect(splash.contains('LaunchBrand.motion'), isTrue);
    expect(splash.contains('LaunchBrand.rightsText'), isTrue);
    expect(splash.contains('LaunchMoon'), isTrue);
    expect(splash.contains('LaunchClouds'), isTrue);
    expect(greeting.contains('LaunchBrand.greetingFont'), isTrue);
    expect(greeting.contains('LaunchBrand.salawatText'), isTrue);
    expect(greeting.contains('LaunchBrand.greetingText'), isTrue);
    expect(
      File('lib/ui/launch_moon.dart').readAsStringSync().contains('LaunchBrand.glow'),
      isTrue,
    );
    expect(
      File('lib/ui/launch_moon.dart').readAsStringSync().contains('PathOperation.difference'),
      isTrue,
    );
    expect(
      File('lib/ui/launch_moon.dart').readAsStringSync().contains('width: 216'),
      isTrue,
    );
    expect(
      File('lib/ui/launch_moon.dart').readAsStringSync().contains('canvas.drawCircle(outerCenter'),
      isFalse,
    );
    expect(File('assets/fonts/Amiri-Bold.ttf').existsSync(), isTrue);
    expect(File('assets/fonts/ArefRuqaa-Regular.ttf').existsSync(), isTrue);
    expect(File('assets/fonts/NotoSansArabic-Bold.ttf').existsSync(), isTrue);
    expect(LaunchBrand.greetingFont, 'ArefRuqaa');
    expect(LaunchBrand.rightsText, 'All rights reserved');
    expect(LaunchBrand.moon, const Color(0xFFF7F4EE));
    expect(main.contains('milliseconds: 100'), isFalse);
    expect(main.contains('LaunchBrand.motion'), isTrue);
    expect(main.contains('runApp(const MyApp())'), isTrue);
    expect(LaunchBrand.hold.inMilliseconds, LaunchBrand.motion.inMilliseconds);
    expect(LaunchBrand.motion.inMilliseconds, greaterThan(3600));
    expect(greeting.contains('FontWeight.w400'), isTrue);
    expect(greeting.contains('BoxFit.fitWidth'), isTrue);
    expect(splash.contains('Curves.linear'), isTrue);
  });

  testWidgets('splash shows the Arabic greeting and the real version',
      (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          localizations: AppLocalizations('tr'),
          version: '1.4.15',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('السلام عليكم'), findsOneWidget);
    expect(find.text('صلى الله عليه وسلم'), findsOneWidget);
    expect(find.text('PBUH'), findsNothing);
    expect(find.text('SAW'), findsNothing);
    expect(
      tester.widget<Text>(find.text('السلام عليكم')).style?.color,
      LaunchBrand.greeting,
    );
    expect(
      tester.widget<Text>(find.text('صلى الله عليه وسلم')).style?.color,
      LaunchBrand.greeting,
    );
    expect(
      tester.widget<Text>(find.text('السلام عليكم')).style?.fontFamily,
      'ArefRuqaa',
    );
    expect(
      tester.widget<Text>(find.text('صلى الله عليه وسلم')).style?.fontFamily,
      'ArefRuqaa',
    );
    final startMoon = tester.getRect(find.byType(LaunchMoon));
    final greetingRect = tester.getRect(find.text('السلام عليكم'));
    final salawatRect = tester.getRect(find.text('صلى الله عليه وسلم'));
    final greetingY = greetingRect.center.dy;
    expect(greetingY, lessThan(130));
    expect(greetingRect.top, greaterThan(8));
    expect(greetingRect.width, greaterThan(280));
    expect(salawatRect.top, greaterThan(greetingRect.bottom - 4));
    expect(find.byType(LaunchGreetingLockup), findsOneWidget);
    expect(startMoon.left, lessThan(24));
    expect(startMoon.bottom, greaterThan(780));

    await tester.pump(LaunchBrand.motion);

    expect(find.text('السلام عليكم'), findsOneWidget);
    expect(find.text('صلى الله عليه وسلم'), findsOneWidget);
    expect(find.text('Selamün aleyküm'), findsNothing);
    expect(find.text('v1.4.15'), findsOneWidget);
    expect(find.text('All rights reserved'), findsOneWidget);
    expect(find.text('v1.0.0'), findsNothing);
    expect(find.text('Yükleniyor...'), findsNothing);

    final versionY = tester.getCenter(find.text('v1.4.15')).dy;
    final rightsY = tester.getCenter(find.text('All rights reserved')).dy;
    expect(versionY, greaterThan(greetingY + 80));
    expect(rightsY, greaterThan(versionY));
    expect(
      tester.widget<Text>(find.text('v1.4.15')).style?.fontSize,
      lessThan(13),
    );
    expect(
      tester.widget<Text>(find.text('All rights reserved')).style?.fontSize,
      lessThan(12),
    );

    final settledMoon = tester.getRect(find.byType(LaunchMoon));
    expect(startMoon.center.dy, greaterThan(settledMoon.center.dy + 180));
    expect(settledMoon.center.dx, greaterThan(startMoon.center.dx + 80));
    expect(settledMoon.center.dy, lessThan(852 * 0.42));

    await tester.pumpWidget(
      MaterialApp(
        home: SplashScreen(
          key: const ValueKey('en-splash'),
          localizations: AppLocalizations('en'),
          version: '1.4.15',
        ),
      ),
    );
    await tester.pump(LaunchBrand.motion);
    expect(find.text('السلام عليكم'), findsOneWidget);
    expect(find.text('صلى الله عليه وسلم'), findsOneWidget);
    expect(find.text('All rights reserved'), findsOneWidget);
    expect(find.text('Peace be upon you'), findsNothing);
  });
}

(int, int) _pngSize(Uint8List bytes) {
  final width = ByteData.sublistView(bytes, 16, 20).getUint32(0);
  final height = ByteData.sublistView(bytes, 20, 24).getUint32(0);
  return (width, height);
}
