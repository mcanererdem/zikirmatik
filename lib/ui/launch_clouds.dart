import 'package:flutter/material.dart';
import 'launch_brand.dart';

/// Tall cumulus banks. The moon rises in the gap between them.
class LaunchClouds extends StatelessWidget {
  final double rise;

  const LaunchClouds({
    super.key,
    required this.rise,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LaunchCloudPainter(rise: rise),
      child: const SizedBox.expand(),
    );
  }
}

class _LaunchCloudPainter extends CustomPainter {
  final double rise;

  const _LaunchCloudPainter({required this.rise});

  @override
  void paint(Canvas canvas, Size size) {
    final lift = rise * 12;
    final w = size.width;
    final h = size.height;

    final mist = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          LaunchBrand.background.withValues(alpha: 0),
          LaunchBrand.cloudDeep.withValues(alpha: 0.28),
          LaunchBrand.cloudDeep.withValues(alpha: 0.55),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.38, w, h * 0.62));

    // Distant smaller, still rounded, clouds higher in the sky.
    _cumulus(canvas, Offset(w * 0.08, h * 0.34 + lift * 0.3), w * 0.34, h * 0.16,
        LaunchBrand.cloudMid.withValues(alpha: 0.55), LaunchBrand.cloudLight.withValues(alpha: 0.35));
    _cumulus(canvas, Offset(w * 0.62, h * 0.32 + lift * 0.3), w * 0.36, h * 0.17,
        LaunchBrand.cloudMid.withValues(alpha: 0.50), LaunchBrand.cloudLight.withValues(alpha: 0.32));

    // Mid banks, left and right of the moon.
    _cumulus(canvas, Offset(-w * 0.08, h * 0.42 + lift), w * 0.58, h * 0.28,
        LaunchBrand.cloudDeep.withValues(alpha: 0.82), LaunchBrand.cloudMid.withValues(alpha: 0.70));
    _cumulus(canvas, Offset(w * 0.50, h * 0.44 + lift * 0.7), w * 0.60, h * 0.30,
        LaunchBrand.cloudDeep.withValues(alpha: 0.78), LaunchBrand.cloudLight.withValues(alpha: 0.42));

    // Foreground masses with height, not a flat horizon.
    _cumulus(canvas, Offset(-w * 0.12, h * 0.58), w * 0.70, h * 0.36,
        LaunchBrand.cloudDeep.withValues(alpha: 0.92), LaunchBrand.cloudMid.withValues(alpha: 0.78));
    _cumulus(canvas, Offset(w * 0.42, h * 0.60), w * 0.74, h * 0.38,
        LaunchBrand.cloudDeep.withValues(alpha: 0.90), LaunchBrand.cloudLight.withValues(alpha: 0.48));
    _cumulus(canvas, Offset(w * 0.10, h * 0.72), w * 0.84, h * 0.34,
        LaunchBrand.cloudDeep.withValues(alpha: 0.96), LaunchBrand.cloudMid.withValues(alpha: 0.62));

    canvas.drawRect(Rect.fromLTWH(0, h * 0.38, w, h * 0.62), mist);
  }

  void _cumulus(
    Canvas canvas,
    Offset origin,
    double width,
    double height,
    Color body,
    Color highlight,
  ) {
    final bodyPaint = Paint()..color = body;
    final lightPaint = Paint()..color = highlight;
    final puffs = <(double, double, double, double)>[
      (0.18, 0.62, 0.42, 0.58),
      (0.38, 0.40, 0.50, 0.72),
      (0.58, 0.28, 0.46, 0.70),
      (0.76, 0.48, 0.40, 0.60),
      (0.48, 0.58, 0.62, 0.55),
      (0.30, 0.52, 0.36, 0.48),
      (0.66, 0.56, 0.38, 0.50),
    ];

    final bodyPath = Path();
    final lightPath = Path();
    for (final puff in puffs) {
      final center = origin + Offset(width * puff.$1, height * puff.$2);
      bodyPath.addOval(Rect.fromCenter(
        center: center,
        width: width * puff.$3,
        height: height * puff.$4,
      ));
      lightPath.addOval(Rect.fromCenter(
        center: center + Offset(-width * 0.03, -height * 0.08),
        width: width * puff.$3 * 0.72,
        height: height * puff.$4 * 0.62,
      ));
    }
    bodyPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(origin.dx, origin.dy + height * 0.58, width, height * 0.70),
      const Radius.circular(28),
    ));
    canvas.drawPath(bodyPath, bodyPaint);
    canvas.drawPath(lightPath, lightPaint);
  }

  @override
  bool shouldRepaint(covariant _LaunchCloudPainter oldDelegate) {
    return oldDelegate.rise != rise;
  }
}
