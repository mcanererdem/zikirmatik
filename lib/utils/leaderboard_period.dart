/// Score shown for the current user on a leaderboard tab.
/// Daily, weekly, and monthly tabs use that period's count, not lifetime total.
class LeaderboardPeriodScore {
  static int forCurrentUser({
    required String mode,
    required String period,
    required int lifetime,
    required int daily,
    required int weekly,
    required int monthly,
  }) {
    if (mode == 'cups' || period == 'all') return lifetime;
    switch (period) {
      case 'daily':
        return daily;
      case 'weekly':
        return weekly;
      case 'monthly':
        return monthly;
      default:
        return lifetime;
    }
  }

  /// Insert the opted-in user only when they belong on this board.
  /// A zero period count must not fill an otherwise empty Daily/Weekly/Monthly list.
  static bool shouldInsertCurrentUser({
    required bool sharingEnabled,
    required bool alreadyListed,
    required String mode,
    required String period,
    required int score,
  }) {
    if (!sharingEnabled || alreadyListed) return false;
    if (mode == 'cups' || period == 'all') return true;
    return score > 0;
  }
}
