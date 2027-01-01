import 'package:flutter/material.dart';

/// Shared launch look for the native splash handoff and the Flutter splash.
class LaunchBrand {
  static const Color background = Color(0xFF10243A);
  static const Color crescent = Color(0xFFF4C14D);
  static const Color moon = Color(0xFFF7F4EE);
  static const Color glow = Color(0xFF3A2E1C);
  static const Color greeting = Color(0xFFF6F1E6);
  static const Color version = Color(0x80F6F1E6);
  static const Color rights = Color(0x66F6F1E6);
  static const String markAsset = 'assets/icons/launch_mark.png';

  /// Short enough to read, long enough for the greeting to land.
  static const Duration hold = Duration(milliseconds: 800);

  /// Full moon to crescent, rise, glow, and greeting fade finish inside the hold.
  static const Duration motion = Duration(milliseconds: 720);

  /// The launch greeting stays Arabic in every language.
  static const String greetingText = 'السلام عليكم';

  static const String rightsText = 'All rights reserved';
}
