/// Cloud leaderboard writes stay off until the user opts in.
class LeaderboardPrivacy {
  static const String sharingPrefsKey = 'show_in_leaderboard';

  static bool cloudWritesAllowed(bool sharingEnabled) => sharingEnabled;

  static bool shouldCreateCloudUserRow(bool sharingEnabled) => sharingEnabled;

  static bool shouldPublishTrophyUnlock(bool sharingEnabled) => sharingEnabled;
}
