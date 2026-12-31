/// Offline / failed leaderboard payload: no sample names, only the local user.
class LeaderboardLocalFallback {
  static Map<String, dynamic> currentUserRow({
    required String userId,
    required String displayName,
    required int totalZikrs,
  }) {
    return {
      'user_id': userId,
      'username': displayName,
      'display_name': displayName,
      'total_zikrs': totalZikrs,
      'cup_count': 0,
      'bronze_count': 0,
      'silver_count': 0,
      'gold_count': 0,
      'diamond_count': 0,
      'platinum_count': 0,
      'rank': 0,
    };
  }
}
