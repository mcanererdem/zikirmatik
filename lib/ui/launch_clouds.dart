import 'package:flutter/material.dart';
import 'launch_brand.dart';

/// Soft, numerous cumulus. Clouds drift left and right on their own.
class LaunchClouds extends StatelessWidget {
  final double drift;

  const LaunchClouds({
    super.key,
    required this.drift,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LaunchCloudPainter(drift: drift),
      child: const SizedBox.expand(),
    );
  }
}

class _LaunchCloudPainter extends CustomPainter {
  final double drift;

  const _LaunchCloudPainter({required this.drift});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = drift.clamp(0.0, 1.0);

    final mist = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          LaunchBrand.background.withValues(alpha: 0),
          LaunchBrand.cloudDeep.withValues(alpha: 0.10),
          LaunchBrand.cloudDeep.withValues(alpha: 0.22),
        ],
      ).createShader(Rect.fromLTWH(0, h * 0.36, w, h * 0.64));

    final clouds = <_CloudSpec>[
      _CloudSpec(Offset(w * 0.02, h * 0.22), w * 0.38, h * 0.16, 0.28, 0.16, -18),
      _CloudSpec(Offset(w * 0.58, h * 0.20), w * 0.40, h * 0.17, 0.26, 0.15, 16),
      _CloudSpec(Offset(w * 0.28, h * 0.30), w * 0.34, h * 0.15, 0.24, 0.14, -12),
      _CloudSpec(Offset(-w * 0.10, h * 0.36), w * 0.62, h * 0.26, 0.36, 0.18, 22),
      _CloudSpec(Offset(w * 0.52, h * 0.38), w * 0.64, h * 0.28, 0.34, 0.17, -20),
      _CloudSpec(Offset(w * 0.18, h * 0.46), w * 0.46, h * 0.22, 0.30, 0.15, 14),
      _CloudSpec(Offset(-w * 0.14, h * 0.54), w * 0.72, h * 0.32, 0.40, 0.18, -16),
      _CloudSpec(Offset(w * 0.46, h * 0.56), w * 0.74, h * 0.34, 0.38, 0.17, 18),
      _CloudSpec(Offset(w * 0.08, h * 0.66), w * 0.58, h * 0.28, 0.36, 0.16, -14),
      _CloudSpec(Offset(w * 0.40, h * 0.70), w * 0.70, h * 0.30, 0.34, 0.15, 12),
      _CloudSpec(Offset(-w * 0.06, h * 0.78), w * 0.78, h * 0.28, 0.38, 0.14, 20),
      _CloudSpec(Offset(w * 0.36, h * 0.82), w * 0.76, h * 0.26, 0.36, 0.13, -18),
    ];

    for (final cloud in clouds) {
      _cumulus(
        canvas,
        cloud.origin + Offset(cloud.travel * t, 0),
        cloud.width,
        cloud.height,
        LaunchBrand.cloudMid.withValues(alpha: cloud.bodyAlpha),
        LaunchBrand.cloudLight.withValues(alpha: cloud.lightAlpha),
      );
    }

    canvas.drawRect(Rect.fromLTWH(0, h * 0.36, w, h * 0.64), mist);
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
      (0.16, 0.58, 0.40, 0.62),
      (0.34, 0.36, 0.48, 0.74),
      (0.54, 0.26, 0.46, 0.72),
      (0.74, 0.44, 0.40, 0.64),
      (0.46, 0.54, 0.58, 0.58),
      (0.26, 0.48, 0.34, 0.50),
      (0.64, 0.52, 0.36, 0.52),
      (0.50, 0.40, 0.32, 0.46),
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
        width: width * puff.$3 * 0.70,
        height: height * puff.$4 * 0.58,
      ));
    }
    canvas.drawPath(bodyPath, bodyPaint);
    canvas.drawPath(lightPath, lightPaint);
  }

  @override
  bool shouldRepaint(covariant _LaunchCloudPainter oldDelegate) {
    return oldDelegate.drift != drift;
  }
}

class _CloudSpec {
  final Offset origin;
  final double width;
  final double height;
  final double bodyAlpha;
  final double lightAlpha;
  final double travel;

  const _CloudSpec(
    this.origin,
    this.width,
    this.height,
    this.bodyAlpha,
    this.lightAlpha,
    this.travel,
  );
}
