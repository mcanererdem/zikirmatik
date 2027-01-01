/// Decides how home-widget taps should be applied to the in-app count.
///
/// The native widget records pending events. Flutter is the only writer of
/// persisted totals. A displayed counter that is merely stale must not be
/// treated as a reset.
class WidgetCountSync {
  /// Taps recorded by the widget and not yet written to app storage.
  static int pendingIncrements(int pendingDelta) {
    return pendingDelta < 0 ? 0 : pendingDelta;
  }

  /// Fallback for a widget that only bumped its displayed counter.
  /// A lower widget count is ignored so a stale display cannot undo in-app taps.
  static int fallbackDelta({
    required int appCount,
    required int widgetCount,
    required int pendingDelta,
    required bool pendingReset,
  }) {
    final pending = pendingIncrements(pendingDelta);
    if (pending > 0 || pendingReset) return pending;
    if (widgetCount > appCount) return widgetCount - appCount;
    return 0;
  }

  /// Session count after pending widget taps are written to totals.
  ///
  /// A widget reset zeros the session counter, then later widget +1 taps
  /// raise the widget display again. That displayed value is the session
  /// count. Totals still include every pending tap, including those before
  /// the reset.
  static int sessionCountAfterEvents({
    required int appCount,
    required int widgetCount,
    required int pendingDelta,
    required bool pendingReset,
  }) {
    if (pendingReset) {
      return widgetCount < 0 ? 0 : widgetCount;
    }
    final pending = pendingIncrements(pendingDelta);
    if (pending > 0) return appCount + pending;
    if (widgetCount > appCount) return widgetCount;
    return appCount;
  }
}
