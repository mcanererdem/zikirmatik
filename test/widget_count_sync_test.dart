import 'package:flutter_test/flutter_test.dart';
import 'package:zikirmatik_app/utils/widget_count_sync.dart';

void main() {
  test('pending widget taps are applied once', () {
    expect(WidgetCountSync.pendingIncrements(5), 5);
    expect(WidgetCountSync.pendingIncrements(-2), 0);
    expect(
      WidgetCountSync.fallbackDelta(
        appCount: 10,
        widgetCount: 15,
        pendingDelta: 5,
        pendingReset: false,
      ),
      5,
    );
  });

  test('a stale lower widget count is not treated as a reset or a delta', () {
    expect(
      WidgetCountSync.fallbackDelta(
        appCount: 12,
        widgetCount: 10,
        pendingDelta: 0,
        pendingReset: false,
      ),
      0,
    );
    expect(
      WidgetCountSync.fallbackDelta(
        appCount: 12,
        widgetCount: 0,
        pendingDelta: 0,
        pendingReset: true,
      ),
      0,
    );
  });

  test('an old widget that only raised its displayed counter still counts', () {
    expect(
      WidgetCountSync.fallbackDelta(
        appCount: 4,
        widgetCount: 7,
        pendingDelta: 0,
        pendingReset: false,
      ),
      3,
    );
  });
}
