import 'package:flutter/material.dart';

/// Wide cloud banks with mist. The moon rises between them.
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
    final cloud = Paint()..color = const Color(0xCC1B334C);
    final cloudSoft = Paint()..color = const Color(0x9928445F);
    final mist = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0x0010243A),
          Color(0x661C3348),
          Color(0xCC24384C),
        ],
      ).createShader(Rect.fromLTWH(0, size.height * 0.42, size.width, size.height * 0.58));

    final lift = rise * 10;
    _bank(
      canvas,
      cloud,
      Offset(-size.width * 0.06, size.height * 0.46 + lift),
      size.width * 0.68,
      size.height * 0.24,
    );
    _bank(
      canvas,
      cloudSoft,
      Offset(size.width * 0.40, size.height * 0.48 + lift * 0.6),
      size.width * 0.70,
      size.height * 0.26,
    );
    _bank(
      canvas,
      cloud,
      Offset(-size.width * 0.08, size.height * 0.70),
      size.width * 0.70,
      size.height * 0.24,
    );
    _bank(
      canvas,
      cloudSoft,
      Offset(size.width * 0.42, size.height * 0.74),
      size.width * 0.72,
      size.height * 0.26,
    );

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.42, size.width, size.height * 0.58),
      mist,
    );
  }

  void _bank(
    Canvas canvas,
    Paint paint,
    Offset origin,
    double width,
    double height,
  ) {
    final path = Path()
      ..addOval(Rect.fromCenter(
        center: origin + Offset(width * 0.22, height * 0.58),
        width: width * 0.55,
        height: height * 0.78,
      ))
      ..addOval(Rect.fromCenter(
        center: origin + Offset(width * 0.48, height * 0.42),
        width: width * 0.62,
        height: height * 0.92,
      ))
      ..addOval(Rect.fromCenter(
        center: origin + Offset(width * 0.74, height * 0.56),
        width: width * 0.52,
        height: height * 0.74,
      ))
      ..addOval(Rect.fromLTWH(origin.dx, origin.dy + height * 0.42, width, height));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LaunchCloudPainter oldDelegate) {
    return oldDelegate.rise != rise;
  }
}
