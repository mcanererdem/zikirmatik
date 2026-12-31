/// Lifetime trophy totals. The trophies screen must not use the resettable
/// session counter (`current_count`).
class TrophyLifetime {
  static int resolve(int? storedTotalZikrs) {
    if (storedTotalZikrs == null || storedTotalZikrs < 0) return 0;
    return storedTotalZikrs;
  }

  static bool isUnlocked({
    required int lifetimeTotal,
    required int requirement,
    required bool previouslyUnlocked,
  }) {
    return previouslyUnlocked || lifetimeTotal >= requirement;
  }
}
