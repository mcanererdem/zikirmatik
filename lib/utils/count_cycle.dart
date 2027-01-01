/// Session count stays as-is. The line under the count advances by the
/// dhikr's own target after each completed round: 33, then 66, then 99.
abstract final class CountCycle {
  static int displayedTarget({
    required int count,
    required int sessionTarget,
  }) {
    final base = sessionTarget <= 0 ? 33 : sessionTarget;
    if (count <= base) return base;
    final rounds = ((count - 1) ~/ base) + 1;
    return rounds * base;
  }

  static double progress({
    required int count,
    required int sessionTarget,
  }) {
    final base = sessionTarget <= 0 ? 33 : sessionTarget;
    if (count <= 0) return 0;
    final displayed = displayedTarget(count: count, sessionTarget: base);
    final cycleStart = displayed - base;
    return ((count - cycleStart) / base).clamp(0.0, 1.0);
  }

  static bool completedRound({
    required int count,
    required int sessionTarget,
  }) {
    final base = sessionTarget <= 0 ? 33 : sessionTarget;
    return count > 0 && count % base == 0;
  }
}
