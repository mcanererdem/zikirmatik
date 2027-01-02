import 'package:flutter/foundation.dart';

/// Debug-only diagnostics. Release builds stay quiet.
void appLog(String message) {
  if (kDebugMode) {
    debugPrint(message);
  }
}
