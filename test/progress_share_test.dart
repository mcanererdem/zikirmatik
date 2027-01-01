import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/initial_language.dart';
import 'package:zikirmatik_app/utils/localizations.dart';
import 'package:zikirmatik_app/utils/progress_share.dart';

void main() {
  const cups = 2;
  const total = 150;

  test('share text keeps the old summary and adds the Play URL in 15 languages',
      () {
    expect(ProgressShare.languages.toSet(), supportedAppLanguages);
    expect(supportedAppLanguages.length, 15);

    const existingSnippets = {
      'tr': 'Zikirmatik ile zikir sayıyorum.',
      'en': 'I count dhikr with Zikirmatik.',
      'ar': 'أعدد الذكر مع Zikirmatik.',
      'id': 'Saya hitung zikir dengan Zikirmatik.',
      'fr': 'Je compte le dhikr avec Zikirmatik.',
      'zh': '我用 Zikirmatik 数赞念。',
      'ja': 'Zikirmatikでジクルを数えています。',
      'ru': 'Считаю зикр в Zikirmatik.',
      'de': 'Ich zähle Dhikr mit Zikirmatik.',
      'ur': 'میں Zikirmatik سے ذکر گنتا ہوں۔',
      'bn': 'আমি Zikirmatik দিয়ে জিকির গণনা করি।',
      'ms': 'Saya mengira zikir dengan Zikirmatik.',
      'fa': 'من با Zikirmatik ذکر می‌شمارم.',
      'sw': 'Ninahesabu dhikr kwa Zikirmatik.',
      'ha': 'Ina ƙidaya zikiri da Zikirmatik.',
    };

    for (final language in supportedAppLanguages) {
      final text = ProgressShare.build(
        language: language,
        cups: cups,
        totalZikrs: total,
        dailyWarriorUnlockedToday: false,
      );
      expect(text, contains(ProgressShare.playStoreUrl), reason: language);
      expect(text, contains(existingSnippets[language]!), reason: language);
      expect(text, contains('$cups'), reason: language);
      expect(text, contains('$total'), reason: language);
      expect(
        text,
        isNot(contains(AppLocalizations(language).dailyWarrior)),
        reason: '$language should omit Daily Warrior when it is locked',
      );
    }
  });

  test('share text includes Daily Warrior when it was unlocked that day', () {
    for (final language in supportedAppLanguages) {
      final loc = AppLocalizations(language);
      final text = ProgressShare.build(
        language: language,
        cups: cups,
        totalZikrs: total,
        dailyWarriorUnlockedToday: true,
      );
      expect(text, contains(ProgressShare.playStoreUrl), reason: language);
      expect(text, contains(loc.dailyWarrior), reason: language);
      expect(
        text,
        contains(ProgressShare.existingBody(
          language: language,
          cups: cups,
          totalZikrs: total,
        )),
        reason: language,
      );
    }
  });
}
