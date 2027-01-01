import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/count_cycle.dart';

void main() {
  test('displayed target stays at the dhikr target until the count passes it', () {
    expect(CountCycle.displayedTarget(count: 0, sessionTarget: 33), 33);
    expect(CountCycle.displayedTarget(count: 33, sessionTarget: 33), 33);
    expect(CountCycle.displayedTarget(count: 34, sessionTarget: 33), 66);
    expect(CountCycle.displayedTarget(count: 37, sessionTarget: 33), 66);
    expect(CountCycle.displayedTarget(count: 66, sessionTarget: 33), 66);
    expect(CountCycle.displayedTarget(count: 67, sessionTarget: 33), 99);
  });

  test('custom dhikr targets advance by that same target', () {
    expect(CountCycle.displayedTarget(count: 100, sessionTarget: 100), 100);
    expect(CountCycle.displayedTarget(count: 101, sessionTarget: 100), 200);
    expect(CountCycle.displayedTarget(count: 12, sessionTarget: 7), 14);
  });

  test('progress resets for the next round after the target is passed', () {
    expect(CountCycle.progress(count: 0, sessionTarget: 33), 0);
    expect(CountCycle.progress(count: 33, sessionTarget: 33), 1);
    expect(CountCycle.progress(count: 34, sessionTarget: 33), closeTo(1 / 33, 0.0001));
    expect(CountCycle.completedRound(count: 33, sessionTarget: 33), isTrue);
    expect(CountCycle.completedRound(count: 37, sessionTarget: 33), isFalse);
    expect(CountCycle.completedRound(count: 66, sessionTarget: 33), isTrue);
  });
}
