import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/theme_model.dart';
import 'app_icons.dart';
import 'theme_atmosphere.dart';

/// Calm surfaces for pages, cards, dialogs, and menus.
/// Colors always come from [ThemeConfig], so Cat and Calm recolor together.
abstract final class CalmStyle {
  static bool isLight(ThemeConfig theme) =>
      theme.textColor.computeLuminance() < 0.5;

  static Color onAccent(ThemeConfig theme) =>
      theme.accentColor.computeLuminance() > 0.55
          ? theme.textColor
          : Colors.white;

  /// Label color for [ThemeConfig.buttonGradient] buttons.
  /// Picks white, near-black, or the theme text color, whichever contrasts
  /// best with the button fill.
  static Color onButton(ThemeConfig theme) {
    final fill = theme.buttonGradient.colors.first;
    const dark = Color(0xFF1A1A1A);
    final candidates = <Color>[Colors.white, dark, theme.textColor];
    var best = candidates.first;
    var bestContrast = 0.0;
    for (final candidate in candidates) {
      final contrast = _contrastRatio(fill, candidate);
      if (contrast > bestContrast) {
        bestContrast = contrast;
        best = candidate;
      }
    }
    return best;
  }

  static double _contrastRatio(Color a, Color b) {
    final lighter = a.computeLuminance() > b.computeLuminance() ? a : b;
    final darker = identical(lighter, a) ? b : a;
    return (lighter.computeLuminance() + 0.05) /
        (darker.computeLuminance() + 0.05);
  }

  static Color surface(ThemeConfig theme) =>
      theme.textColor.withValues(alpha: isLight(theme) ? 0.06 : 0.08);

  static Color border(ThemeConfig theme) =>
      theme.textColor.withValues(alpha: isLight(theme) ? 0.10 : 0.14);

  static Color muted(ThemeConfig theme) =>
      theme.textColor.withValues(alpha: 0.62);

  static BoxDecoration card(ThemeConfig theme, {double radius = 18}) {
    return BoxDecoration(
      color: surface(theme),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border(theme)),
    );
  }

  static BoxDecoration dialog(ThemeConfig theme) {
    return BoxDecoration(
      gradient: theme.backgroundGradient,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: border(theme)),
    );
  }

  static TextStyle title(ThemeConfig theme, {double size = 22, String? text}) {
    return ThemeAtmosphere.titleStyle(theme, size: size, text: text);
  }

  static TextStyle body(ThemeConfig theme, {double size = 15, double alpha = 1}) {
    return GoogleFonts.notoSans(
      color: theme.textColor.withValues(alpha: alpha),
      fontSize: size,
    );
  }

  /// Floating toast that uses the current theme surface instead of a stock green.
  static SnackBar snackBar(
    ThemeConfig theme, {
    required Widget content,
    Duration duration = const Duration(seconds: 3),
  }) {
    return SnackBar(
      backgroundColor: theme.backgroundColor,
      behavior: SnackBarBehavior.floating,
      elevation: 2,
      duration: duration,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border(theme)),
      ),
      content: DefaultTextStyle(
        style: GoogleFonts.notoSans(
          color: theme.textColor,
          fontSize: 14,
        ),
        child: IconTheme(
          data: IconThemeData(color: theme.textColor),
          child: content,
        ),
      ),
    );
  }
}

class CalmPage extends StatelessWidget {
  final ThemeConfig theme;
  final Widget child;

  const CalmPage({
    super.key,
    required this.theme,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: ThemeAtmosphere.decoration(theme, context),
        child: SafeArea(child: child),
      ),
    );
  }
}

class CalmHeader extends StatelessWidget {
  final ThemeConfig theme;
  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;

  const CalmHeader({
    super.key,
    required this.theme,
    required this.title,
    this.trailing,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack ?? () => Navigator.pop(context),
                icon: Icon(AppIcons.back, color: theme.textColor),
              ),
              Expanded(
                child: Text(
                  title,
                  style: CalmStyle.title(theme, text: title),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
        ThemeHeaderMotif(theme: theme),
      ],
    );
  }
}
