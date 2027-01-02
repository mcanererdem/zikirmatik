import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'launch_brand.dart';

/// Calligraphic launch lockup: the greeting, a reed-pen rule, and the salawat.
class LaunchGreetingLockup extends StatelessWidget {
  final String greeting;
  final String salawat;

  const LaunchGreetingLockup({
    super.key,
    this.greeting = LaunchBrand.greetingText,
    this.salawat = LaunchBrand.salawatText,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$greeting $salawat',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.fitWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                greeting,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontFamily: LaunchBrand.greetingFont,
                  fontSize: 72,
                  fontWeight: FontWeight.w400,
                  color: LaunchBrand.greeting,
                  height: 1.28,
                ),
              ),
              const SizedBox(height: 2),
              const SizedBox(
                width: 292,
                height: 18,
                child: CustomPaint(painter: _GreetingRulePainter()),
              ),
              const SizedBox(height: 2),
              Text(
                salawat,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontFamily: LaunchBrand.greetingFont,
                  fontSize: 30,
                  fontWeight: FontWeight.w400,
                  color: LaunchBrand.greeting,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GreetingRulePainter extends CustomPainter {
  const _GreetingRulePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = LaunchBrand.greeting
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = LaunchBrand.greeting
      ..style = PaintingStyle.fill;

    final cy = size.height / 2;
    final cx = size.width / 2;
    canvas.drawLine(Offset(10, cy), Offset(cx - 16, cy), stroke);
    canvas.drawLine(Offset(cx + 16, cy), Offset(size.width - 10, cy), stroke);
    canvas.drawCircle(Offset(6, cy), 2.1, stroke);
    canvas.drawCircle(Offset(size.width - 6, cy), 2.1, stroke);

    final star = Path();
    const points = 8;
    const outer = 6.4;
    const inner = 2.7;
    for (var i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / points;
      final point = Offset(
        cx + radius * math.cos(angle),
        cy + radius * math.sin(angle),
      );
      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    star.close();
    canvas.drawPath(star, fill);
  }

  @override
  bool shouldRepaint(covariant _GreetingRulePainter oldDelegate) => false;
}
