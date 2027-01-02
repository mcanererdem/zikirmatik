import 'package:flutter/material.dart';

/// Shared launch look for the native splash handoff and the Flutter splash.
///
/// Sky, greeting, and glow follow Sanzo Wada plate 126:
/// Deep Lyons Blue, Ivory Buff, and Yellow Ocher. The moon stays white.
class LaunchBrand {
  static const Color background = Color(0xFF1C4286);
  static const Color crescent = Color(0xFFF4C14D);
  static const Color moon = Color(0xFFF7F4EE);
  static const Color glow = Color(0xFFE2B540);
  static const Color greeting = Color(0xFFF7F4EE);
  static const Color version = Color(0x99EBD3A2);
  static const Color rights = Color(0x73EBD3A2);
  static const Color cloudLight = Color(0xFF97ACC8);
  static const Color cloudMid = Color(0xFF5A82B3);
  static const Color cloudDeep = Color(0xFF12354E);
  static const String markAsset = 'assets/icons/launch_mark.png';

  /// Moon widget size shared by the native still and the Flutter splash.
  static const double moonSize = 216;

  /// Greeting face for the launch screen. Aref Ruqaa is a ruqʿah
  /// calligraphy face. The lockup is sized to span the width.
  static const String greetingFont = 'ArefRuqaa';

  /// Splash ends when the moon motion ends. There is no extra idle hold.
  static const Duration hold = motion;

  /// Full moon to crescent, rise from the bottom-left, and cloud drift.
  /// Slower than the earlier 3600 ms path so the moon stays readable.
  static const Duration motion = Duration(milliseconds: 5600);

  /// The launch greeting stays Arabic in every language.
  static const String greetingText = 'السلام عليكم';

  /// Full Arabic salawat, shown with the greeting. No Latin abbreviation.
  static const String salawatText = 'صلى الله عليه وسلم';

  static const String launchPhrase = '$greetingText $salawatText';

  static const String rightsText = 'All rights reserved';
}
