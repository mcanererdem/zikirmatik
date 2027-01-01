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

  test('widget reset then +1 keeps the post-reset session count', () {
    expect(
      WidgetCountSync.sessionCountAfterEvents(
        appCount: 10,
        widgetCount: 1,
        pendingDelta: 1,
        pendingReset: true,
      ),
      1,
    );
    expect(
      WidgetCountSync.fallbackDelta(
        appCount: 10,
        widgetCount: 1,
        pendingDelta: 1,
        pendingReset: true,
      ),
      1,
    );
  });

  test('widget +1 then reset leaves the session count at zero', () {
    expect(
      WidgetCountSync.sessionCountAfterEvents(
        appCount: 10,
        widgetCount: 0,
        pendingDelta: 1,
        pendingReset: true,
      ),
      0,
    );
  });

  test('widget increments without reset add to the app session count', () {
    expect(
      WidgetCountSync.sessionCountAfterEvents(
        appCount: 10,
        widgetCount: 13,
        pendingDelta: 3,
        pendingReset: false,
      ),
      13,
    );
  });
}
