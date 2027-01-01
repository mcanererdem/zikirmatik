import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/theme_model.dart';

/// Starting set: 2 plain, 2 motif, 2 cute. Graphite stays plain.
enum ThemeKind { plain, motif, cute }

/// Theme atmosphere shared by home and opened pages.
/// Motifs stay behind content. The counter is never covered by a header drawing.
abstract final class ThemeAtmosphere {
  static const List<String> startingThemeIds = [
    'calm',
    'pure_dark',
    'ocean_blue',
    'emerald_green',
    'cat',
    'rose_pink',
  ];

  static ThemeKind kindOf(ThemeConfig theme) {
    switch (theme.id) {
      case 'ocean_blue':
      case 'emerald_green':
        return ThemeKind.motif;
      case 'cat':
      case 'rose_pink':
        return ThemeKind.cute;
      case 'calm':
      case 'pure_dark':
      default:
        return ThemeKind.plain;
    }
  }

  static bool isPlain(ThemeConfig theme) => kindOf(theme) == ThemeKind.plain;

  /// Overlay asset for motif and cute themes. Plain themes, including Graphite,
  /// return null so the page stays a clean gradient.
  static String? overlayAsset(ThemeConfig theme) {
    switch (theme.id) {
      case 'ocean_blue':
        return 'assets/generated/motifs/azure_night.png';
      case 'emerald_green':
        return 'assets/generated/motifs/verdant_garden.png';
      case 'rose_pink':
        return 'assets/generated/motifs/sunset_rose.png';
      case 'cat':
        return 'assets/generated/motifs/cat_paws.png';
      default:
        return null;
    }
  }

  static double overlayOpacity(ThemeConfig theme) {
    switch (theme.id) {
      case 'ocean_blue':
        return 0.42;
      case 'emerald_green':
        return 0.38;
      case 'rose_pink':
        return 0.40;
      case 'cat':
        return 0.28;
      default:
        return 0;
    }
  }

  static BoxDecoration decoration(ThemeConfig theme, BuildContext context) {
    final asset = overlayAsset(theme);
    final screenWidthPx =
        (MediaQuery.sizeOf(context).width * MediaQuery.devicePixelRatioOf(context))
            .round()
            .clamp(1, 1600);
    return BoxDecoration(
      gradient: theme.backgroundGradient,
      image: asset == null
          ? null
          : DecorationImage(
              image: ResizeImage(AssetImage(asset), width: screenWidthPx),
              fit: BoxFit.cover,
              opacity: overlayOpacity(theme),
            ),
    );
  }

  static String? cuteFamily(ThemeConfig theme) {
    switch (theme.id) {
      case 'cat':
        return 'Nunito';
      case 'rose_pink':
        return 'Quicksand';
      default:
        return null;
    }
  }

  /// Cute faces cover Latin titles. Arabic, Persian, Urdu, Bengali, Chinese,
  /// and Japanese stay on the readable Noto faces. Quicksand also yields
  /// Cyrillic titles to Noto Sans.
  static bool cuteFontFits(String text, String family) {
    for (final rune in text.runes) {
      if (_isIgnorable(rune) || _isLatin(rune)) continue;
      if (family == 'Nunito' && _isCyrillic(rune)) continue;
      return false;
    }
    return true;
  }

  static bool containsArabicScript(String text) {
    for (final rune in text.runes) {
      if (_isArabic(rune)) return true;
    }
    return false;
  }

  static TextStyle titleStyle(
    ThemeConfig theme, {
    double size = 22,
    FontWeight weight = FontWeight.w600,
    String? text,
  }) {
    final family = cuteFamily(theme);
    final sample = text ?? '';
    if (family != null && (sample.isEmpty || cuteFontFits(sample, family))) {
      return TextStyle(
        fontFamily: family,
        fontFamilyFallback: const ['Noto Sans', 'Noto Sans Arabic'],
        color: theme.textColor,
        fontSize: size,
        fontWeight: weight,
      );
    }
    if (containsArabicScript(sample)) {
      return TextStyle(
        fontFamily: 'Noto Sans Arabic',
        fontFamilyFallback: const ['Noto Sans'],
        color: theme.textColor,
        fontSize: size,
        fontWeight: weight,
      );
    }
    return GoogleFonts.notoSans(
      color: theme.textColor,
      fontSize: size,
      fontWeight: weight,
    );
  }

  /// Counter digits stay on Noto Sans on every theme, including Cat.
  static TextStyle counterStyle(
    ThemeConfig theme, {
    required double size,
  }) {
    return TextStyle(
      fontFamily: 'Noto Sans',
      fontFamilyFallback: const ['Noto Sans Arabic'],
      fontSize: size,
      fontWeight: FontWeight.w600,
      color: theme.textColor,
      height: 1,
      letterSpacing: -1,
    );
  }

  static bool _isIgnorable(int rune) {
    return rune <= 0x40 ||
        (rune >= 0x5B && rune <= 0x60) ||
        (rune >= 0x7B && rune <= 0xBF) ||
        rune == 0x2013 ||
        rune == 0x2014 ||
        rune == 0x2018 ||
        rune == 0x2019 ||
        rune == 0x201C ||
        rune == 0x201D;
  }

  static bool _isLatin(int rune) {
    return (rune >= 0x41 && rune <= 0x5A) ||
        (rune >= 0x61 && rune <= 0x7A) ||
        (rune >= 0xC0 && rune <= 0x024F) ||
        (rune >= 0x1E00 && rune <= 0x1EFF);
  }

  static bool _isCyrillic(int rune) => rune >= 0x0400 && rune <= 0x04FF;

  static bool _isArabic(int rune) {
    return (rune >= 0x0600 && rune <= 0x06FF) ||
        (rune >= 0x0750 && rune <= 0x077F) ||
        (rune >= 0x08A0 && rune <= 0x08FF) ||
        (rune >= 0xFB50 && rune <= 0xFDFF) ||
        (rune >= 0xFE70 && rune <= 0xFEFF);
  }
}

/// Quiet header drawing. It sits in the header band and never over the count.
class ThemeHeaderMotif extends StatelessWidget {
  final ThemeConfig theme;

  const ThemeHeaderMotif({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 6),
      child: SizedBox(
        height: 16,
        width: double.infinity,
        child: CustomPaint(
          painter: _HeaderMotifPainter(theme),
        ),
      ),
    );
  }
}

class _HeaderMotifPainter extends CustomPainter {
  final ThemeConfig theme;

  _HeaderMotifPainter(this.theme);

  @override
  void paint(Canvas canvas, Size size) {
    final kind = ThemeAtmosphere.kindOf(theme);
    final accent = theme.accentColor;
    final line = Paint()
      ..color = accent.withValues(alpha: kind == ThemeKind.plain ? 0.28 : 0.34)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final midY = size.height / 2;
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), line);

    if (kind == ThemeKind.plain) return;

    final fill = Paint()
      ..color = accent.withValues(alpha: 0.78)
      ..style = PaintingStyle.fill;
    final soft = Paint()
      ..color = theme.textColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    const count = 5;
    for (var i = 0; i < count; i++) {
      final x = size.width * (i + 1) / (count + 1);
      switch (theme.id) {
        case 'ocean_blue':
          _star(canvas, Offset(x, midY), 4.2, fill);
          break;
        case 'emerald_green':
        case 'rose_pink':
          _flower(canvas, Offset(x, midY), 4.5, fill, soft);
          break;
        case 'cat':
          _paw(canvas, Offset(x, midY), 3.4, fill);
          break;
      }
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final ang = -math.pi / 2 + i * math.pi / 5;
      final rad = i.isEven ? r : r * 0.42;
      final p = Offset(
        c.dx + rad * math.cos(ang),
        c.dy + rad * math.sin(ang),
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _flower(Canvas canvas, Offset c, double r, Paint petal, Paint center) {
    for (var i = 0; i < 5; i++) {
      final ang = i * 2 * math.pi / 5;
      canvas.drawCircle(
        Offset(
          c.dx + math.cos(ang) * r * 0.55,
          c.dy + math.sin(ang) * r * 0.55,
        ),
        r * 0.42,
        petal,
      );
    }
    canvas.drawCircle(c, r * 0.28, center);
  }

  void _paw(Canvas canvas, Offset c, double s, Paint paint) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + s * 0.25),
        width: s * 1.5,
        height: s * 1.15,
      ),
      paint,
    );
    canvas.drawCircle(Offset(c.dx - s * 0.7, c.dy - s * 0.45), s * 0.32, paint);
    canvas.drawCircle(Offset(c.dx - s * 0.22, c.dy - s * 0.72), s * 0.32, paint);
    canvas.drawCircle(Offset(c.dx + s * 0.22, c.dy - s * 0.72), s * 0.32, paint);
    canvas.drawCircle(Offset(c.dx + s * 0.7, c.dy - s * 0.45), s * 0.32, paint);
  }

  @override
  bool shouldRepaint(covariant _HeaderMotifPainter oldDelegate) =>
      oldDelegate.theme.id != theme.id ||
      oldDelegate.theme.accentColor != theme.accentColor ||
      oldDelegate.theme.textColor != theme.textColor;
}
