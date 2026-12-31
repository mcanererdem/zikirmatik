import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/models/theme_model.dart';
import 'package:zikirmatik_app/utils/cute_nickname.dart';
import 'package:zikirmatik_app/utils/initial_language.dart';
import 'package:zikirmatik_app/utils/leaderboard_identity.dart';
import 'package:zikirmatik_app/utils/leaderboard_period.dart';
import 'package:zikirmatik_app/utils/leaderboard_privacy.dart';
import 'package:zikirmatik_app/utils/trophy_lifetime.dart';

void main() {
  test('calm is the default theme and cat is a separate theme', () {
    expect(AppThemes.defaultThemeId, 'calm');
    expect(AppThemes.getTheme('calm').id, 'calm');
    expect(AppThemes.getTheme('cat').id, 'cat');
    expect(AppThemes.getTheme('missing').id, 'calm');
    expect(AppThemes.themes.map((theme) => theme.id), containsAll(['calm', 'cat']));
  });

  test('trophies use lifetime total, not the session counter', () {
    const sessionCount = 27;
    const lifetimeTotal = 1200;
    expect(TrophyLifetime.resolve(lifetimeTotal), 1200);
    expect(TrophyLifetime.resolve(lifetimeTotal) == sessionCount, isFalse);
    expect(
      TrophyLifetime.isUnlocked(
        lifetimeTotal: lifetimeTotal,
        requirement: 1000,
        previouslyUnlocked: false,
      ),
      isTrue,
    );
    expect(
      TrophyLifetime.isUnlocked(
        lifetimeTotal: sessionCount,
        requirement: 1000,
        previouslyUnlocked: false,
      ),
      isFalse,
    );
  });

  test('period tabs use that period count instead of lifetime total', () {
    expect(
      LeaderboardPeriodScore.forCurrentUser(
        mode: 'zikr',
        period: 'daily',
        lifetime: 9000,
        daily: 12,
        weekly: 40,
        monthly: 80,
      ),
      12,
    );
    expect(
      LeaderboardPeriodScore.forCurrentUser(
        mode: 'zikr',
        period: 'weekly',
        lifetime: 9000,
        daily: 12,
        weekly: 40,
        monthly: 80,
      ),
      40,
    );
    expect(
      LeaderboardPeriodScore.forCurrentUser(
        mode: 'zikr',
        period: 'monthly',
        lifetime: 9000,
        daily: 12,
        weekly: 40,
        monthly: 80,
      ),
      80,
    );
    expect(
      LeaderboardPeriodScore.forCurrentUser(
        mode: 'zikr',
        period: 'all',
        lifetime: 9000,
        daily: 12,
        weekly: 40,
        monthly: 80,
      ),
      9000,
    );
    expect(
      LeaderboardPeriodScore.shouldInsertCurrentUser(
        sharingEnabled: true,
        alreadyListed: false,
        mode: 'zikr',
        period: 'daily',
        score: 0,
      ),
      isFalse,
    );
  });

  test('sharing off blocks cloud user rows and trophy publishes', () {
    expect(LeaderboardPrivacy.cloudWritesAllowed(false), isFalse);
    expect(LeaderboardPrivacy.shouldCreateCloudUserRow(false), isFalse);
    expect(LeaderboardPrivacy.shouldPublishTrophyUnlock(false), isFalse);
    expect(LeaderboardPrivacy.cloudWritesAllowed(true), isTrue);
  });

  test('opt-in nicknames are generated cute names, not real-name prompts', () {
    final nickname = CuteNickname.generate(Random(7));
    expect(CuteNickname.isValidDisplayName(nickname), isTrue);
    expect(CuteNickname.isGeneratedShape(nickname), isTrue);
    expect(CuteNickname.isPlaceholder('Caner'), isFalse);
    expect(CuteNickname.isPlaceholder('Dhikr'), isTrue);
    expect(nickname.contains(' '), isTrue);
  });

  test('username stays opaque', () {
    final username = LeaderboardIdentity.opaqueUsernameFor(
      '123e4567-e89b-12d3-a456-426614174000',
    );
    expect(LeaderboardIdentity.isOpaqueUsername(username), isTrue);
    expect(username.startsWith('user_'), isTrue);
    expect(username.contains('Caner'), isFalse);
  });

  test('all 15 languages remain supported, including Turkish', () {
    expect(supportedAppLanguages.length, 15);
    expect(supportedAppLanguages.contains('tr'), isTrue);
  });
}
