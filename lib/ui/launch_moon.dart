import 'package:flutter/material.dart';
import 'launch_brand.dart';

/// Full moon that settles into the brand crescent.
class LaunchMoon extends StatelessWidget {
  final double phase;
  final double glow;

  const LaunchMoon({
    super.key,
    required this.phase,
    required this.glow,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 188,
      height: 188,
      child: CustomPaint(
        painter: _LaunchMoonPainter(
          phase: phase.clamp(0.0, 1.0),
          glow: glow,
        ),
      ),
    );
  }
}

class _LaunchMoonPainter extends CustomPainter {
  final double phase;
  final double glow;

  const _LaunchMoonPainter({
    required this.phase,
    required this.glow,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 1024;
    final outerCenter = Offset(491.4 * scale, 532.0 * scale);
    final outerRadius = 272.0 * scale;
    final settledBite = Offset(573.7 * scale, 488.9 * scale);
    final biteRadius = 218.4 * scale;
    final startBite = Offset(
      outerCenter.dx + outerRadius + biteRadius + 8,
      settledBite.dy,
    );
    final biteCenter = Offset.lerp(startBite, settledBite, phase)!;

    // Earlier splash glow: soft gold halo, wide blur, slight spread.
    final glowPaint = Paint()
      ..color = LaunchBrand.glow.withValues(alpha: glow)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(outerCenter, outerRadius + 6, glowPaint);

    final moonPaint = Paint()..color = LaunchBrand.moon;
    final outer = Path()
      ..addOval(Rect.fromCircle(center: outerCenter, radius: outerRadius));
    if (phase <= 0.001) {
      canvas.drawPath(outer, moonPaint);
      return;
    }

    final bite = Path()
      ..addOval(Rect.fromCircle(center: biteCenter, radius: biteRadius));
    canvas.drawPath(
      Path.combine(PathOperation.difference, outer, bite),
      moonPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _LaunchMoonPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.glow != glow;
  }
}
