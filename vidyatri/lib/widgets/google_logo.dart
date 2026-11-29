import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Crisp vector-rendered official 4-color Google "G" logo.
/// Works offline and across Web, Android, iOS, and Desktop without SVG/network dependencies.
class GoogleLogoIcon extends StatelessWidget {
  final double size;

  const GoogleLogoIcon({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoogleGPainter(),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w / 2, h / 2);
    final double radius = math.min(w, h) * 0.42;
    final double strokeWidth = math.min(w, h) * 0.19;
    final Rect arcRect = Rect.fromCircle(center: center, radius: radius);

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Google Blue (#4285F4): right side & bottom-right arc
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(arcRect, -0.15, 0.98, false, paint);

    // Horizontal crossbar of the 'G' in Google Blue
    final Paint barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTRB(
        center.dx - strokeWidth * 0.1,
        center.dy - strokeWidth * 0.48,
        center.dx + radius + strokeWidth * 0.48,
        center.dy + strokeWidth * 0.48,
      ),
      barPaint,
    );

    // Google Green (#34A853): bottom arc
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(arcRect, 0.80, 1.55, false, paint);

    // Google Yellow (#FBBC05): left arc
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(arcRect, 2.33, 1.15, false, paint);

    // Google Red (#EA4335): top arc
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(arcRect, 3.46, 2.02, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
