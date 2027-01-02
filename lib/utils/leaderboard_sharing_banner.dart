/// Banner rules for the leaderboard when sharing or refresh fails.
class LeaderboardSharingBanner {
  static bool visible({
    required bool sharingEnabled,
    required bool fetchFailed,
  }) {
    return !sharingEnabled || fetchFailed;
  }

  static bool usesSharingOffCopy({required bool sharingEnabled}) {
    return !sharingEnabled;
  }
}
