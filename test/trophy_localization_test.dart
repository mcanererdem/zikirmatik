import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/initial_language.dart';
import 'package:zikirmatik_app/utils/localizations.dart';

void main() {
  test('trophy snackbar strings exist for all 15 languages', () {
    const keys = [
      'bronze_cup',
      'silver_cup',
      'gold_cup',
      'diamond_cup',
      'platinum_cup',
      'cup_unlocked_congratulations',
      'daily_warrior',
      'daily_warrior_description',
    ];

    for (final language in supportedAppLanguages) {
      final loc = AppLocalizations(language);
      for (final key in keys) {
        final value = loc.translate(key);
        expect(value, isNot(equals(key)), reason: '$language missing $key');
        expect(value.trim(), isNotEmpty, reason: '$language empty $key');
      }
      expect(
        loc.getCupUnlockedMessage(loc.bronzeCup),
        contains(loc.bronzeCup),
      );
      if (language != 'tr') {
        expect(loc.bronzeCup, isNot(equals('Bronz Kupa')));
        expect(loc.dailyWarrior, isNot(equals('Günlük Savaşçı')));
      }
    }

    expect(AppLocalizations('tr').dailyWarrior, 'Günlük Savaşçı');
    expect(AppLocalizations('en').dailyWarrior, 'Daily Warrior');
    expect(AppLocalizations('en').bronzeCup, 'Bronze Cup');
  });
}
