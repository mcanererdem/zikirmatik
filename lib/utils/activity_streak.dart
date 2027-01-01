/// Consecutive-day activity streak from on-device daily counts.
///
/// Today still counts if it has dhikr. If today is empty, yesterday can keep
/// the streak alive. A gap of a full day resets the current streak to 0.
class ActivityStreak {
  static DateTime dayOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime previousDay(DateTime date) {
    final day = dayOnly(date);
    return DateTime(day.year, day.month, day.day - 1);
  }

  static int current({
    required Map<DateTime, int> dailyCounts,
    required DateTime today,
  }) {
    var day = dayOnly(today);
    if ((dailyCounts[day] ?? 0) <= 0) {
      day = previousDay(day);
    }
    var streak = 0;
    while ((dailyCounts[day] ?? 0) > 0) {
      streak++;
      day = previousDay(day);
    }
    return streak;
  }

  static int longest(Map<DateTime, int> dailyCounts) {
    final active = dailyCounts.entries
        .where((entry) => entry.value > 0)
        .map((entry) => dayOnly(entry.key))
        .toSet()
        .toList()
      ..sort();
    if (active.isEmpty) return 0;

    var best = 1;
    var run = 1;
    for (var i = 1; i < active.length; i++) {
      final expected = DateTime(
        active[i - 1].year,
        active[i - 1].month,
        active[i - 1].day + 1,
      );
      if (active[i] == expected) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }
}
