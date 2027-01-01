import 'initial_language.dart';

/// Settings share text. Existing trophy and count lines stay, with the Play
/// Store URL added for every in-app language. Daily Warrior is appended only
/// when it was unlocked on the current day.
class ProgressShare {
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.mcanererdem.zikirmatik';

  static const Map<String, String> _existingBodies = {
    'tr':
        '🏆 Başarı Açıldı!\n\n{cups} kupa kazandım • {total} zikir\nZikirmatik ile zikir sayıyorum.',
    'en':
        '🏆 Achievement Unlocked!\n\n{cups} trophies earned • {total} dhikrs\nI count dhikr with Zikirmatik.',
    'ar':
        '🏆 إنجاز جديد!\n\n{cups} كؤوس • {total} ذكر\nأعدد الذكر مع Zikirmatik.',
    'id':
        '🏆 Pencapaian Terbuka!\n\n{cups} piala • {total} zikir\nSaya hitung zikir dengan Zikirmatik.',
    'fr':
        '🏆 Succès débloqué!\n\n{cups} trophées • {total} dhikrs\nJe compte le dhikr avec Zikirmatik.',
    'zh': '🏆 成就达成！\n\n{cups} 个奖杯 • {total} 赞念\n我用 Zikirmatik 数赞念。',
    'ja':
        '🏆 実績解除！\n\n{cups} 個のトロフィー • {total} ジクル\nZikirmatikでジクルを数えています。',
    'ru':
        '🏆 Достижение разблокировано!\n\n{cups} трофеев • {total} зикров\nСчитаю зикр в Zikirmatik.',
    'de':
        '🏆 Erfolg freigeschaltet!\n\n{cups} Trophäen • {total} Zikr\nIch zähle Dhikr mit Zikirmatik.',
    'ur':
        '🏆 کامیابی کھل گئی!\n\n{cups} ٹرافیاں • {total} ذکر\nمیں Zikirmatik سے ذکر گنتا ہوں۔',
    'bn':
        '🏆 অর্জন আনলক!\n\n{cups} ট্রফি • {total} জিকির\nআমি Zikirmatik দিয়ে জিকির গণনা করি।',
    'ms':
        '🏆 Pencapaian Dibuka!\n\n{cups} piala • {total} zikir\nSaya mengira zikir dengan Zikirmatik.',
    'fa':
        '🏆 دستاورد باز شد!\n\n{cups} جام • {total} ذکر\nمن با Zikirmatik ذکر می‌شمارم.',
    'sw':
        '🏆 Mafanikio Yamefunguliwa!\n\n{cups} tuzo • {total} dhikr\nNinahesabu dhikr kwa Zikirmatik.',
    'ha':
        '🏆 An Buɗe Nasara!\n\n{cups} kofuna • {total} zikiri\nIna ƙidaya zikiri da Zikirmatik.',
  };

  static const Map<String, String> _dailyWarriorLines = {
    'tr': '⚔️ Günlük Savaşçı bugün açıldı!',
    'en': '⚔️ Daily Warrior unlocked today!',
    'ar': '⚔️ فُتح المحارب اليومي اليوم!',
    'id': '⚔️ Pejuang Harian terbuka hari ini!',
    'fr': '⚔️ Guerrier du jour débloqué aujourd\'hui !',
    'zh': '⚔️ 今日解锁每日勇士！',
    'ja': '⚔️ 今日デイリーウォリアーを解除しました！',
    'ru': '⚔️ Сегодня открыт Ежедневный воин!',
    'de': '⚔️ Täglicher Krieger heute freigeschaltet!',
    'ur': '⚔️ روزانہ جنگجو آج کھل گیا!',
    'bn': '⚔️ দৈনিক যোদ্ধা আজ আনলক হয়েছে!',
    'ms': '⚔️ Pahlawan Harian dibuka hari ini!',
    'fa': '⚔️ جنگجوی روزانه امروز باز شد!',
    'sw': '⚔️ Shujaa wa Kila Siku amefunguliwa leo!',
    'ha': '⚔️ An buɗe Jarumin Yau a yau!',
  };

  static String existingBody({
    required String language,
    required int cups,
    required int totalZikrs,
  }) {
    final template =
        _existingBodies[language] ?? _existingBodies['en']!;
    return template
        .replaceAll('{cups}', '$cups')
        .replaceAll('{total}', '$totalZikrs');
  }

  static String dailyWarriorLine(String language) {
    return _dailyWarriorLines[language] ?? _dailyWarriorLines['en']!;
  }

  static String build({
    required String language,
    required int cups,
    required int totalZikrs,
    required bool dailyWarriorUnlockedToday,
  }) {
    final lang = supportedAppLanguages.contains(language) ? language : 'en';
    final buffer = StringBuffer(
      existingBody(language: lang, cups: cups, totalZikrs: totalZikrs),
    );
    if (dailyWarriorUnlockedToday) {
      buffer
        ..writeln()
        ..write(dailyWarriorLine(lang));
    }
    buffer
      ..writeln()
      ..writeln()
      ..write(playStoreUrl);
    return buffer.toString();
  }

  static Iterable<String> get languages => _existingBodies.keys;
}
