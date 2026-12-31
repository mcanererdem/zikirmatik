/// How a cached leaderboard segment should appear on screen.
enum LeaderboardCacheView { missing, empty, rows }

class LeaderboardCachePolicy {
  /// A fetched empty list is a real empty board.
  /// A missing entry means this segment has not been loaded.
  /// Age does not turn a previous board into an empty board.
  static LeaderboardCacheView viewFor(List<Map<String, dynamic>>? cached) {
    if (cached == null) return LeaderboardCacheView.missing;
    if (cached.isEmpty) return LeaderboardCacheView.empty;
    return LeaderboardCacheView.rows;
  }

  /// Manual refresh must keep the last good board until the new fetch succeeds.
  static bool get clearCacheBeforeRefresh => false;

  /// After a failed fetch, keep any board that is already on screen or in cache.
  static bool shouldKeepPreviousBoard({
    required bool cacheHasEntries,
    required bool boardHasRows,
  }) {
    return cacheHasEntries || boardHasRows;
  }

  /// Period queries must never substitute all-time totals.
  static List<Map<String, dynamic>> periodRowsAfterQueryError({
    required bool networkError,
  }) {
    if (networkError) {
      throw StateError('network');
    }
    return const [];
  }
}
