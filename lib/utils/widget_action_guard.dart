/// Count changes from the home-screen widget are accepted only from this app.
class WidgetActionGuard {
  WidgetActionGuard._();

  static const String incrementAction = 'INCREMENT_COUNTER';
  static const String resetAction = 'RESET_COUNTER';

  static bool isCountAction(String? action) {
    return action == incrementAction || action == resetAction;
  }

  /// [fromOwnWidget] is true only when the sender is this app's widget
  /// PendingIntent / non-exported receiver path.
  static bool shouldApplyCountAction({
    required String? action,
    required bool fromOwnWidget,
    required String? token,
    required String? expectedToken,
  }) {
    if (!fromOwnWidget) return false;
    if (!isCountAction(action)) return false;
    if (expectedToken == null || expectedToken.isEmpty) return false;
    if (token == null || token.isEmpty) return false;
    return token == expectedToken;
  }

  /// External view / deep-link intents must never change the count.
  static bool shouldIgnoreExternalViewIntent({
    required String? scheme,
    required String? host,
    required String? path,
  }) {
    final normalizedScheme = scheme?.toLowerCase();
    if (normalizedScheme == 'homewidget') return true;
    final target = '${host ?? ''}${path ?? ''}'.toLowerCase();
    return target.contains('increment') ||
        target.contains('decrement') ||
        target.contains('reset');
  }
}
