import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_app/models/theme_model.dart';
import 'package:zikirmatik_app/screens/about_screen_new.dart';
import 'package:zikirmatik_app/screens/leaderboard_screen.dart';
import 'package:zikirmatik_app/screens/settings_screen.dart';
import 'package:zikirmatik_app/screens/support_screen_new.dart';
import 'package:zikirmatik_app/utils/app_version.dart';
import 'package:zikirmatik_app/utils/dynamic_localization_helper.dart';
import 'package:zikirmatik_app/utils/initial_language.dart';
import 'package:zikirmatik_app/utils/leaderboard_sharing_banner.dart';
import 'package:zikirmatik_app/utils/localizations.dart';

const _faqQuestion = {
  'tr': 'Liderlik tablosunu görmek için paylaşım gerekli mi?',
  'en': 'Do I need sharing to see the leaderboard?',
  'ar': 'هل أحتاج إلى المشاركة لرؤية لوحة المتصدرين؟',
  'id': 'Apakah saya perlu berbagi untuk melihat papan peringkat?',
  'ur': 'کیا لیڈر بورڈ دیکھنے کے لیے شیئرنگ ضروری ہے؟',
  'bn': 'লিডারবোর্ড দেখতে শেয়ারিং কি প্রয়োজন?',
  'ms': 'Perlukah perkongsian untuk melihat papan pendahulu?',
  'fa': 'آیا برای دیدن جدول امتیازات باید اشتراک‌گذاری را روشن کنم؟',
  'fr': 'Faut-il activer le partage pour voir le classement ?',
  'zh': '查看排行榜需要开启分享吗？',
  'ja': 'ランキングを見るのに共有は必要ですか？',
  'ru': 'Нужно ли включать публикацию, чтобы увидеть таблицу лидеров?',
  'de': 'Muss die Freigabe aktiv sein, um die Rangliste zu sehen?',
  'sw': 'Je, ninahitaji kushiriki ili kuona ubao wa wanaoongoza?',
  'ha': 'Shin ina bukatar rabawa don ganin jadawalin jagoranci?',
};

const _faqAnswer = {
  'tr':
      'Hayır. Herkese açık sıralamayı paylaşım kapalıyken de görebilirsiniz. Paylaşım yalnızca listede görünmek için gerekir. Tabloyu yüklemek için internet gerekir.',
  'en':
      'No. You can view public rankings with sharing off. Sharing is needed only to appear on the board. Loading the board needs an internet connection.',
  'ar':
      'لا. يمكنك رؤية التصنيف العام والمشاركة متوقفة. المشاركة مطلوبة فقط لتظهر في اللوحة. تحميل اللوحة يحتاج إلى اتصال بالإنترنت.',
  'id':
      'Tidak. Anda dapat melihat peringkat publik saat berbagi dimatikan. Berbagi hanya diperlukan agar Anda tampil di papan. Memuat papan memerlukan koneksi internet.',
  'ur':
      'نہیں۔ شیئرنگ بند ہونے پر بھی عوامی درجہ بندی دیکھی جا سکتی ہے۔ شیئرنگ صرف فہرست میں نظر آنے کے لیے ضروری ہے۔ فہرست لوڈ کرنے کے لیے انٹرنیٹ درکار ہے۔',
  'bn':
      'না। শেয়ারিং বন্ধ থাকলেও সর্বজনীন র‍্যাঙ্কিং দেখা যায়। তালিকায় দেখাতেই শেয়ারিং লাগে। তালিকা লোড করতে ইন্টারনেট দরকার।',
  'ms':
      'Tidak. Anda boleh melihat kedudukan awam walaupun perkongsian dimatikan. Perkongsian hanya diperlukan untuk muncul di papan. Memuatkan papan memerlukan sambungan internet.',
  'fa':
      'خیر. رتبه‌بندی عمومی را با اشتراک‌گذاری خاموش هم می‌توان دید. اشتراک‌گذاری فقط برای ظاهر شدن در جدول لازم است. بارگذاری جدول به اینترنت نیاز دارد.',
  'fr':
      'Non. Vous pouvez voir le classement public même si le partage est désactivé. Le partage sert uniquement à y apparaître. Le chargement du classement nécessite une connexion Internet.',
  'zh': '不需要。关闭分享时仍可查看公开排名。只有要出现在榜上才需要开启分享。加载排行榜需要网络连接。',
  'ja': 'いいえ。共有がオフでも公開ランキングは見られます。共有はランキングに載るためにだけ必要です。表示にはインターネット接続が必要です。',
  'ru':
      'Нет. Публичный рейтинг можно смотреть при выключенной публикации. Публикация нужна только чтобы появиться в таблице. Для загрузки таблицы нужен интернет.',
  'de':
      'Nein. Öffentliche Ranglisten sind auch bei ausgeschalteter Freigabe sichtbar. Die Freigabe ist nur nötig, um selbst zu erscheinen. Zum Laden der Liste wird eine Internetverbindung benötigt.',
  'sw':
      'Hapana. Unaweza kuona orodha ya umma hata kushiriki kumezimwa. Kushiriki kunahitajika tu ili uonekane kwenye ubao. Kupakia ubao kunahitaji intaneti.',
  'ha':
      'A\'a. Za ka iya ganin jerin jama\'a ko da rabawa a kashe. Ana bukatar rabawa ne kawai don ka bayyana a jerin. Ana bukatar intanet don loda jerin.',
};

const _sharingOffBanner = {
  'tr':
      'Paylaşım kapalı olduğu için satırınız gizlendi. Ayarlar’dan açınca listede görünürsünüz.',
  'en':
      'Your row is hidden because leaderboard sharing is off. Turn sharing on in Settings to appear here.',
  'ar':
      'صفك مخفي لأن مشاركة لوحة المتصدرين متوقفة. فعّل المشاركة من الإعدادات لتظهر هنا.',
  'id':
      'Baris Anda disembunyikan karena berbagi papan peringkat dimatikan. Nyalakan berbagi di Pengaturan agar Anda tampil di sini.',
  'ur':
      'شیئرنگ بند ہونے کی وجہ سے آپ کی قطار چھپی ہوئی ہے۔ یہاں نظر آنے کے لیے ترتیبات میں شیئرنگ آن کریں۔',
  'bn':
      'শেয়ারিং বন্ধ থাকায় আপনার সারি লুকানো। এখানে দেখাতে সেটিংসে শেয়ারিং চালু করুন।',
  'ms':
      'Baris anda disembunyikan kerana perkongsian papan pendahulu dimatikan. Hidupkan perkongsian dalam Tetapan untuk muncul di sini.',
  'fa':
      'ردیف شما پنهان است چون اشتراک جدول خاموش است. برای دیده شدن، اشتراک را در تنظیمات روشن کنید.',
  'fr':
      'Votre ligne est masquée car le partage du classement est désactivé. Activez le partage dans les paramètres pour apparaître ici.',
  'zh': '由于排行榜分享已关闭，您的排名行已隐藏。请在设置中开启分享以便出现在这里。',
  'ja': 'ランキング共有がオフのため、あなたの行は非表示です。ここに表示するには設定で共有をオンにしてください。',
  'ru':
      'Ваша строка скрыта, потому что публикация в таблице лидеров выключена. Включите её в настройках, чтобы появиться здесь.',
  'de':
      'Ihre Zeile ist ausgeblendet, weil die Bestenlisten-Freigabe aus ist. Schalten Sie die Freigabe in den Einstellungen ein, um hier zu erscheinen.',
  'sw':
      'Safu yako imefichwa kwa sababu kushiriki orodha kumezimwa. Washa kushiriki kwenye Mipangilio ili uonekane hapa.',
  'ha':
      'An ɓoye layinka saboda an kashe raba jerin. Kunna rabawa a Saituna don ka bayyana a nan.',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({
      'language_code': 'en',
      'language': 'en',
    });
    await DynamicLocalizationHelper.setLanguage('en');
    PackageInfo.setMockInitialValues(
      appName: 'Zikirmatik',
      packageName: 'com.mcanererdem.zikirmatik',
      version: '1.4.17',
      buildNumber: '41',
      buildSignature: '',
    );
  });

  test('package version helper returns the running build version', () async {
    expect(await currentAppVersion(), '1.4.17');
    expect(File('pubspec.yaml').readAsStringSync(),
        contains('version: 1.4.17+41'));
  });

  test('settings and backup no longer hardcode a stale version', () {
    final settings =
        File('lib/screens/settings_screen.dart').readAsStringSync();
    final backup =
        File('lib/screens/import_export_screen.dart').readAsStringSync();
    final about = File('lib/screens/about_screen_new.dart').readAsStringSync();
    expect(settings.contains("appVersion: '1.4.10'"), isFalse);
    expect(settings.contains('currentAppVersion()'), isTrue);
    expect(backup.contains("'appVersion': '1.0.0'"), isFalse);
    expect(
      File('lib/utils/backup_payload.dart').readAsStringSync().contains(
            "'appVersion': await currentAppVersion()",
          ),
      isTrue,
    );
    expect(about.contains('currentAppVersion()'), isTrue);
  });

  test('sharing-off banner stays visible when public rows load', () {
    expect(
      LeaderboardSharingBanner.visible(
          sharingEnabled: false, fetchFailed: false),
      isTrue,
    );
    expect(
      LeaderboardSharingBanner.usesSharingOffCopy(sharingEnabled: false),
      isTrue,
    );
    expect(
      LeaderboardSharingBanner.visible(
          sharingEnabled: true, fetchFailed: false),
      isFalse,
    );
    expect(
      LeaderboardSharingBanner.visible(sharingEnabled: true, fetchFailed: true),
      isTrue,
    );
  });

  test('FAQ and sharing banner copy exist for all 15 languages', () {
    final support =
        File('lib/screens/support_screen_new.dart').readAsStringSync();
    final leaderboard =
        File('lib/screens/leaderboard_screen.dart').readAsStringSync();
    expect(support.contains('Will there be more language support?'), isFalse);
    expect(support.contains('more languages are planned'), isFalse);
    expect(
      support.contains(
        'Leaderboard requires internet connection and sharing setting to be enabled.',
      ),
      isFalse,
    );
    expect(supportedAppLanguages, hasLength(15));
    String sourceLiteral(String value) => value.replaceAll("'", r"\'");
    for (final language in supportedAppLanguages) {
      expect(_faqQuestion[language], isNotNull, reason: language);
      expect(_faqAnswer[language], isNotNull, reason: language);
      expect(_sharingOffBanner[language], isNotNull, reason: language);
      expect(
        support.contains(sourceLiteral(_faqQuestion[language]!)),
        isTrue,
        reason: language,
      );
      expect(
        support.contains(sourceLiteral(_faqAnswer[language]!)),
        isTrue,
        reason: language,
      );
      expect(
        leaderboard.contains(sourceLiteral(_sharingOffBanner[language]!)),
        isTrue,
        reason: language,
      );
    }
  });

  testWidgets('About shows the package version instead of 1.4.10',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AboutScreenNew(
          themeConfig: AppThemes.getTheme('calm'),
          localizations: AppLocalizations('en'),
          appVersion: '1.4.10',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Version 1.4.17'), findsOneWidget);
    expect(find.text('Version 1.4.10'), findsNothing);
  });

  testWidgets('settings About opens the real package version', (tester) async {
    tester.view.physicalSize = const Size(420, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          themeConfig: AppThemes.getTheme('calm'),
          localizations: AppLocalizations('en'),
          currentUserId: 'user_test',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.scrollUntilVisible(find.text('About'), 300);
    await tester.tap(find.text('About'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Version 1.4.17'), findsOneWidget);
    expect(find.text('Version 1.4.10'), findsNothing);
  });

  testWidgets('contact FAQ no longer requires sharing to view the board',
      (tester) async {
    tester.view.physicalSize = const Size(420, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: SupportScreenNew(
          themeConfig: AppThemes.getTheme('calm'),
          localizations: AppLocalizations('en'),
        ),
      ),
    );
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Do I need sharing to see the leaderboard?'),
      300,
    );
    expect(
      find.text(
        'No. You can view public rankings with sharing off. Sharing is needed only to appear on the board. Loading the board needs an internet connection.',
      ),
      findsOneWidget,
    );
    expect(find.text('Will there be more language support?'), findsNothing);
    expect(
      find.text(
          'Leaderboard requires internet connection and sharing setting to be enabled.'),
      findsNothing,
    );
  });

  testWidgets('leaderboard shows the sharing-off banner when sharing is off',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'language_code': 'en',
      'language': 'en',
      'show_in_leaderboard': false,
    });
    await DynamicLocalizationHelper.setLanguage('en');

    await tester.pumpWidget(
      MaterialApp(
        home: LeaderboardScreen(
          themeConfig: AppThemes.getTheme('calm'),
          localizations: AppLocalizations('en'),
          currentUserId: 'user_test',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    expect(
      find.text(
        'Your row is hidden because leaderboard sharing is off. Turn sharing on in Settings to appear here.',
      ),
      findsOneWidget,
    );
  });
}
