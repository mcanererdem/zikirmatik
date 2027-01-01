import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/weekly_chart_scale.dart';

void main() {
  test('weekly chart covers seven days', () {
    expect(WeeklyChartScale.dayCount, 7);
  });

  test('zero days stay at zero height even when another day has counts', () {
    expect(WeeklyChartScale.maxCount(const [0, 0, 0, 0, 4, 0, 0]), 4);
    expect(WeeklyChartScale.fillFactor(count: 0, maxCount: 4), 0);
    expect(WeeklyChartScale.fillFactor(count: 4, maxCount: 4), 1);
    expect(WeeklyChartScale.fillFactor(count: 2, maxCount: 4), 0.5);
  });

  test('an empty week does not draw full-height bars', () {
    expect(WeeklyChartScale.maxCount(const [0, 0, 0, 0, 0, 0, 0]), 0);
    expect(WeeklyChartScale.fillFactor(count: 0, maxCount: 0), 0);
  });
}
