import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/activity_streak.dart';

void main() {
  final today = DateTime(2027, 1, 1);

  test('current streak counts consecutive days ending today', () {
    expect(
      ActivityStreak.current(
        dailyCounts: {
          DateTime(2026, 12, 30): 4,
          DateTime(2026, 12, 31): 2,
          DateTime(2027, 1, 1): 8,
        },
        today: today,
      ),
      3,
    );
  });

  test('yesterday keeps the streak when today is still empty', () {
    expect(
      ActivityStreak.current(
        dailyCounts: {
          DateTime(2026, 12, 30): 1,
          DateTime(2026, 12, 31): 5,
        },
        today: today,
      ),
      2,
    );
  });

  test('a missed day resets the current streak', () {
    expect(
      ActivityStreak.current(
        dailyCounts: {
          DateTime(2026, 12, 29): 9,
          DateTime(2026, 12, 31): 3,
        },
        today: today,
      ),
      1,
    );
  });

  test('longest streak uses the longest consecutive run', () {
    expect(
      ActivityStreak.longest({
        DateTime(2026, 12, 1): 1,
        DateTime(2026, 12, 2): 1,
        DateTime(2026, 12, 3): 1,
        DateTime(2026, 12, 10): 4,
        DateTime(2026, 12, 11): 4,
      }),
      3,
    );
  });

  test('streaks continue across a month boundary', () {
    expect(
      ActivityStreak.current(
        dailyCounts: {
          DateTime(2026, 12, 31): 2,
          DateTime(2027, 1, 1): 3,
        },
        today: today,
      ),
      2,
    );
    expect(
      ActivityStreak.longest({
        DateTime(2026, 12, 31): 2,
        DateTime(2027, 1, 1): 3,
      }),
      2,
    );
  });
}
