import 'package:flutter/material.dart';

/// Shared launch look for the native splash handoff and the Flutter splash.
class LaunchBrand {
  static const Color background = Color(0xFF10243A);
  static const Color crescent = Color(0xFFF4C14D);
  static const Color greeting = Color(0xFFF6F1E6);
  static const Color version = Color(0x99F6F1E6);
  static const String markAsset = 'assets/icons/launch_mark.png';

  /// Short enough to read, long enough for the greeting to land.
  static const Duration hold = Duration(milliseconds: 800);
}
