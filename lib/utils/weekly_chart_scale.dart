/// Weekly chart bar heights. A zero day stays at zero; the tallest day fills
/// the track. The chart itself always lays out all seven days.
class WeeklyChartScale {
  static const int dayCount = 7;

  static int maxCount(Iterable<int> counts) {
    var max = 0;
    for (final count in counts) {
      if (count > max) max = count;
    }
    return max;
  }

  /// Fraction of the track filled by [count]. Zero counts return 0.
  static double fillFactor({
    required int count,
    required int maxCount,
  }) {
    if (maxCount <= 0 || count <= 0) return 0;
    final factor = count / maxCount;
    if (factor > 1) return 1;
    return factor;
  }
}
