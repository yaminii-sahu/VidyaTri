import 'dart:math' as math;
import 'package:flutter/material.dart';

/// VidyaTri official mockup color constants
class VidyaTriColors {
  static const Color darkBackground = Color(0xFF0A0B1E);
  static const Color navyText = Color(0xFF12194A);
  static const Color yellowAccent = Color(0xFFFFC107);
  static const Color yellowLight = Color(0xFFFFF3CD);
  static const Color yellowDark = Color(0xFFFFB21A);
  static const Color lavenderBlob = Color(0xFFE4E0FA);
  static const Color lavenderButton = Color(0xFFE4E0FA);
  static const Color subtextGrey = Color(0xFF6C727F);
  static const Color borderGrey = Color(0xFFD6DAE5);
  static const Color metallicBezel = Color(0xFF232530);
  static const Color metallicBezelBorder = Color(0xFF4A4D62);
}

/// Logo Header: Navy rounded-square with stylized 'V' + star, and "VidyaTri" with yellow swoosh
class VidyaTriBrandHeader extends StatelessWidget {
  final double size;
  final bool isDarkBackground;

  const VidyaTriBrandHeader({
    super.key,
    this.size = 32,
    this.isDarkBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Rounded Square Icon
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isDarkBackground ? const Color(0xFF1B2348) : VidyaTriColors.navyText,
            borderRadius: BorderRadius.circular(size * 0.28),
            border: isDarkBackground
                ? Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.2)
                : null,
            boxShadow: [
              BoxShadow(
                color: (isDarkBackground ? Colors.black : VidyaTriColors.navyText)
                    .withValues(alpha: 0.25),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Stylized 'V'
              Positioned(
                bottom: size * 0.18,
                child: Text(
                  'V',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: size * 0.55,
                    fontFamily: 'sans-serif',
                    height: 1,
                  ),
                ),
              ),
              // Golden Star
              Positioned(
                top: size * 0.16,
                child: Icon(
                  Icons.star_rounded,
                  color: VidyaTriColors.yellowAccent,
                  size: size * 0.32,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Wordmark with yellow swoosh underline
        Stack(
          clipBehavior: Clip.none,
          children: [
            Text(
              'VidyaTri',
              style: TextStyle(
                color: isDarkBackground ? Colors.white : VidyaTriColors.navyText,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.65,
                letterSpacing: -0.5,
              ),
            ),
            Positioned(
              bottom: -4,
              left: 2,
              right: 2,
              child: CustomPaint(
                size: Size(size * 2, 4),
                painter: _SwooshPainter(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = VidyaTriColors.yellowAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.7)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.5,
        size.width,
        size.height * 0.2,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Screen 1 Illustration: Student girl in yellow hoodie studying at desk with laptop, open book, books, floating graduation cap
class Screen1StudentIllustration extends StatelessWidget {
  final double height;

  const Screen1StudentIllustration({super.key, this.height = 200});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: AspectRatio(
        aspectRatio: 1.25,
        child: CustomPaint(
          painter: _StudentDeskPainter(),
        ),
      ),
    );
  }
}

class _StudentDeskPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft lavender organic blob backdrop
    final blobPaint = Paint()
      ..color = VidyaTriColors.lavenderBlob.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final blobPath = Path()
      ..moveTo(w * 0.22, h * 0.25)
      ..cubicTo(w * 0.05, h * 0.45, w * 0.1, h * 0.85, w * 0.45, h * 0.9)
      ..cubicTo(w * 0.75, h * 0.95, w * 0.95, h * 0.75, w * 0.92, h * 0.45)
      ..cubicTo(w * 0.9, h * 0.2, w * 0.7, h * 0.12, w * 0.48, h * 0.14)
      ..close();
    canvas.drawPath(blobPath, blobPaint);

    // 2. Yellow sparkle strokes & stars
    final sparklePaint = Paint()
      ..color = VidyaTriColors.yellowAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    // Sparkles left
    canvas.drawLine(Offset(w * 0.14, h * 0.32), Offset(w * 0.18, h * 0.35), sparklePaint);
    canvas.drawLine(Offset(w * 0.16, h * 0.26), Offset(w * 0.18, h * 0.31), sparklePaint);

    // Sparkles right
    canvas.drawLine(Offset(w * 0.88, h * 0.38), Offset(w * 0.93, h * 0.36), sparklePaint);
    canvas.drawLine(Offset(w * 0.87, h * 0.44), Offset(w * 0.92, h * 0.46), sparklePaint);

    // Floating graduation cap at top right
    final capNavy = Paint()..color = VidyaTriColors.navyText;
    final capPath = Path()
      ..moveTo(w * 0.78, h * 0.3)
      ..lineTo(w * 0.88, h * 0.23)
      ..lineTo(w * 0.78, h * 0.17)
      ..lineTo(w * 0.68, h * 0.23)
      ..close();
    canvas.drawPath(capPath, capNavy);

    // Cap base
    final capBasePath = Path()
      ..moveTo(w * 0.73, h * 0.25)
      ..lineTo(w * 0.83, h * 0.25)
      ..lineTo(w * 0.81, h * 0.31)
      ..lineTo(w * 0.75, h * 0.31)
      ..close();
    canvas.drawPath(capBasePath, capNavy);

    // Yellow tassel
    final tasselPaint = Paint()
      ..color = VidyaTriColors.yellowAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.78, h * 0.23), Offset(w * 0.84, h * 0.33), tasselPaint);
    canvas.drawCircle(Offset(w * 0.84, h * 0.34), 2.5, Paint()..color = VidyaTriColors.yellowAccent);

    // 3. Desk surface (white with soft edge)
    final deskPaint = Paint()..color = Colors.white;
    final deskRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.15, h * 0.74, w * 0.72, h * 0.12),
      const Radius.circular(6),
    );
    canvas.drawRRect(deskRect, deskPaint);
    canvas.drawRRect(
      deskRect,
      Paint()
        ..color = VidyaTriColors.borderGrey
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 4. Stack of books on the left
    final book1 = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.18, h * 0.7, w * 0.15, h * 0.04), const Radius.circular(2));
    final book2 = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.17, h * 0.66, w * 0.16, h * 0.04), const Radius.circular(2));
    final book3 = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.19, h * 0.62, w * 0.14, h * 0.04), const Radius.circular(2));
    canvas.drawRRect(book1, Paint()..color = VidyaTriColors.yellowAccent);
    canvas.drawRRect(book2, Paint()..color = VidyaTriColors.navyText);
    canvas.drawRRect(book3, Paint()..color = const Color(0xFF7C83FD));

    // 5. Open Book in front of student
    final openBookPath = Path()
      ..moveTo(w * 0.44, h * 0.73)
      ..quadraticBezierTo(w * 0.48, h * 0.71, w * 0.52, h * 0.73)
      ..lineTo(w * 0.52, h * 0.77)
      ..quadraticBezierTo(w * 0.48, h * 0.75, w * 0.44, h * 0.77)
      ..close();
    canvas.drawPath(openBookPath, Paint()..color = Colors.white);
    canvas.drawPath(
      openBookPath,
      Paint()
        ..color = VidyaTriColors.navyText
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // 6. Navy laptop with 'V' logo on right of desk
    final laptopBase = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, h * 0.72, w * 0.22, h * 0.03),
      const Radius.circular(2),
    );
    canvas.drawRRect(laptopBase, Paint()..color = VidyaTriColors.navyText);

    final laptopScreen = Path()
      ..moveTo(w * 0.64, h * 0.72)
      ..lineTo(w * 0.66, h * 0.52)
      ..lineTo(w * 0.84, h * 0.52)
      ..lineTo(w * 0.82, h * 0.72)
      ..close();
    canvas.drawPath(laptopScreen, Paint()..color = VidyaTriColors.navyText);

    // Laptop white 'V' logo
    final vPath = Path()
      ..moveTo(w * 0.73, h * 0.58)
      ..lineTo(w * 0.75, h * 0.64)
      ..lineTo(w * 0.77, h * 0.58);
    canvas.drawPath(
      vPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );

    // 7. Student Girl in Yellow Hoodie
    // Hair behind
    final hairPaint = Paint()..color = const Color(0xFF1B1B2F);
    canvas.drawCircle(Offset(w * 0.46, h * 0.42), w * 0.12, hairPaint);

    // Face / Skin
    final skinPaint = Paint()..color = const Color(0xFFFFD1BA);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.46, h * 0.43), width: w * 0.15, height: h * 0.17),
      skinPaint,
    );

    // Front Hair bangs
    final hairBangs = Path()
      ..moveTo(w * 0.38, h * 0.38)
      ..quadraticBezierTo(w * 0.45, h * 0.34, w * 0.53, h * 0.38)
      ..quadraticBezierTo(w * 0.47, h * 0.41, w * 0.38, h * 0.38)
      ..close();
    canvas.drawPath(hairBangs, hairPaint);

    // Smiling eyes and mouth
    final faceFeaturePaint = Paint()
      ..color = const Color(0xFF1B1B2F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    // Eyes
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.43, h * 0.43), width: 8, height: 6),
      math.pi,
      math.pi,
      false,
      faceFeaturePaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.49, h * 0.43), width: 8, height: 6),
      math.pi,
      math.pi,
      false,
      faceFeaturePaint,
    );

    // Smile
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.46, h * 0.47), width: 10, height: 7),
      0,
      math.pi,
      false,
      faceFeaturePaint,
    );

    // Yellow Hoodie / Body
    final hoodiePaint = Paint()..color = VidyaTriColors.yellowAccent;
    final bodyPath = Path()
      ..moveTo(w * 0.36, h * 0.74)
      ..quadraticBezierTo(w * 0.37, h * 0.52, w * 0.46, h * 0.52)
      ..quadraticBezierTo(w * 0.55, h * 0.52, w * 0.58, h * 0.74)
      ..close();
    canvas.drawPath(bodyPath, hoodiePaint);

    // Hoodie collar / strings
    final hoodieLines = Paint()
      ..color = const Color(0xFFDCA100)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(w * 0.44, h * 0.54), Offset(w * 0.44, h * 0.62), hoodieLines);
    canvas.drawLine(Offset(w * 0.48, h * 0.54), Offset(w * 0.48, h * 0.62), hoodieLines);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Screen 2 Illustration: Boy with backpack giving thumbs up next to teacher in lavender blazer holding tablet & glowing lightbulb
class Screen2RoleIllustration extends StatelessWidget {
  final double height;

  const Screen2RoleIllustration({super.key, this.height = 200});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: AspectRatio(
        aspectRatio: 1.25,
        child: CustomPaint(
          painter: _RoleSelectionPainter(),
        ),
      ),
    );
  }
}

class _RoleSelectionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft lavender blob backdrop
    final blobPaint = Paint()
      ..color = VidyaTriColors.lavenderBlob.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final blobPath = Path()
      ..moveTo(w * 0.25, h * 0.25)
      ..cubicTo(w * 0.08, h * 0.4, w * 0.12, h * 0.85, w * 0.5, h * 0.9)
      ..cubicTo(w * 0.85, h * 0.92, w * 0.92, h * 0.65, w * 0.88, h * 0.35)
      ..cubicTo(w * 0.82, h * 0.15, w * 0.55, h * 0.14, w * 0.25, h * 0.25)
      ..close();
    canvas.drawPath(blobPath, blobPaint);

    // 2. Glowing yellow lightbulb at top center with rays
    final bulbPaint = Paint()..color = VidyaTriColors.yellowAccent;
    canvas.drawCircle(Offset(w * 0.5, h * 0.24), 14, bulbPaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.47, h * 0.29, w * 0.06, 5), Paint()..color = const Color(0xFFB0B3C6));

    final rayPaint = Paint()
      ..color = VidyaTriColors.yellowAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    // Rays
    canvas.drawLine(Offset(w * 0.5, h * 0.12), Offset(w * 0.5, h * 0.16), rayPaint);
    canvas.drawLine(Offset(w * 0.41, h * 0.15), Offset(w * 0.44, h * 0.18), rayPaint);
    canvas.drawLine(Offset(w * 0.59, h * 0.15), Offset(w * 0.56, h * 0.18), rayPaint);
    canvas.drawLine(Offset(w * 0.36, h * 0.23), Offset(w * 0.41, h * 0.23), rayPaint);
    canvas.drawLine(Offset(w * 0.64, h * 0.23), Offset(w * 0.59, h * 0.23), rayPaint);

    // 3. Boy Student on Left
    // Backpack strap
    final backpackPaint = Paint()..color = const Color(0xFF1A3B8B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.21, h * 0.52, w * 0.08, h * 0.26), const Radius.circular(8)),
      backpackPaint,
    );

    // Curly Hair
    final boyHair = Paint()..color = const Color(0xFF2B1B17);
    canvas.drawCircle(Offset(w * 0.34, h * 0.4), w * 0.09, boyHair);
    canvas.drawCircle(Offset(w * 0.38, h * 0.38), w * 0.06, boyHair);
    canvas.drawCircle(Offset(w * 0.3, h * 0.42), w * 0.05, boyHair);

    // Face
    final skinPaint = Paint()..color = const Color(0xFFFFD1BA);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.35, h * 0.44), width: w * 0.14, height: h * 0.16),
      skinPaint,
    );

    // Face features
    final boyFacePaint = Paint()
      ..color = const Color(0xFF2B1B17)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    // Eyes
    canvas.drawCircle(Offset(w * 0.33, h * 0.43), 1.5, Paint()..color = const Color(0xFF2B1B17));
    canvas.drawCircle(Offset(w * 0.38, h * 0.43), 1.5, Paint()..color = const Color(0xFF2B1B17));
    // Smile
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.36, h * 0.47), width: 8, height: 6),
      0,
      math.pi,
      false,
      boyFacePaint,
    );

    // Yellow hoodie body
    final boyBodyPath = Path()
      ..moveTo(w * 0.26, h * 0.85)
      ..quadraticBezierTo(w * 0.28, h * 0.54, w * 0.36, h * 0.54)
      ..quadraticBezierTo(w * 0.44, h * 0.54, w * 0.46, h * 0.85)
      ..close();
    canvas.drawPath(boyBodyPath, Paint()..color = VidyaTriColors.yellowAccent);

    // Thumbs up arm
    final armPath = Path()
      ..moveTo(w * 0.42, h * 0.6)
      ..lineTo(w * 0.48, h * 0.62)
      ..lineTo(w * 0.47, h * 0.56);
    canvas.drawPath(
      armPath,
      Paint()
        ..color = VidyaTriColors.yellowAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    // Thumb hand
    canvas.drawCircle(Offset(w * 0.47, h * 0.55), 4, skinPaint);

    // 4. Female Teacher on Right
    // Long hair
    final teacherHair = Paint()..color = const Color(0xFF1B1B2F);
    canvas.drawCircle(Offset(w * 0.66, h * 0.4), w * 0.09, teacherHair);
    canvas.drawRect(Rect.fromLTWH(w * 0.6, h * 0.42, w * 0.12, h * 0.18), teacherHair);

    // Face
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.66, h * 0.43), width: w * 0.13, height: h * 0.15),
      skinPaint,
    );

    // Glasses
    final glassesPaint = Paint()
      ..color = VidyaTriColors.navyText
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(Offset(w * 0.63, h * 0.42), 4.5, glassesPaint);
    canvas.drawCircle(Offset(w * 0.69, h * 0.42), 4.5, glassesPaint);
    canvas.drawLine(Offset(w * 0.655, h * 0.42), Offset(w * 0.665, h * 0.42), glassesPaint);

    // Smile
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.66, h * 0.46), width: 8, height: 5),
      0,
      math.pi,
      false,
      boyFacePaint,
    );

    // Lavender Blazer Body
    final teacherBodyPath = Path()
      ..moveTo(w * 0.56, h * 0.85)
      ..quadraticBezierTo(w * 0.58, h * 0.54, w * 0.66, h * 0.54)
      ..quadraticBezierTo(w * 0.74, h * 0.54, w * 0.76, h * 0.85)
      ..close();
    canvas.drawPath(teacherBodyPath, Paint()..color = const Color(0xFFB8B5FF));

    // Inner yellow top collar
    final collarPath = Path()
      ..moveTo(w * 0.63, h * 0.54)
      ..lineTo(w * 0.66, h * 0.62)
      ..lineTo(w * 0.69, h * 0.54)
      ..close();
    canvas.drawPath(collarPath, Paint()..color = VidyaTriColors.yellowAccent);

    // Holding dark tablet
    final tabletRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.51, h * 0.64, w * 0.14, h * 0.14),
      const Radius.circular(4),
    );
    canvas.drawRRect(tabletRect, Paint()..color = VidyaTriColors.navyText);
    // Screen highlight
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.53, h * 0.66, w * 0.1, h * 0.1), const Radius.circular(2)),
      Paint()..color = const Color(0xFF2C3E68),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Screen: Account Created Successfully Illustration (Victory student with raised fist, books, check badge)
class AccountSuccessIllustration extends StatelessWidget {
  final double height;

  const AccountSuccessIllustration({super.key, this.height = 190});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: AspectRatio(
        aspectRatio: 1.25,
        child: CustomPaint(
          painter: _AccountSuccessPainter(),
        ),
      ),
    );
  }
}

class _AccountSuccessPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft lavender blob backdrop
    final blobPaint = Paint()
      ..color = VidyaTriColors.lavenderBlob.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final blobPath = Path()
      ..moveTo(w * 0.22, h * 0.3)
      ..cubicTo(w * 0.05, h * 0.5, w * 0.15, h * 0.88, w * 0.5, h * 0.92)
      ..cubicTo(w * 0.85, h * 0.94, w * 0.95, h * 0.7, w * 0.9, h * 0.38)
      ..cubicTo(w * 0.85, h * 0.18, w * 0.55, h * 0.12, w * 0.22, h * 0.3)
      ..close();
    canvas.drawPath(blobPath, blobPaint);

    // 2. Yellow Sparkle Strokes
    final sparklePaint = Paint()
      ..color = VidyaTriColors.yellowAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    // Sparkles left
    canvas.drawLine(Offset(w * 0.16, h * 0.32), Offset(w * 0.21, h * 0.35), sparklePaint);
    canvas.drawLine(Offset(w * 0.14, h * 0.38), Offset(w * 0.19, h * 0.39), sparklePaint);

    // Sparkles right
    canvas.drawLine(Offset(w * 0.82, h * 0.4), Offset(w * 0.87, h * 0.38), sparklePaint);
    canvas.drawLine(Offset(w * 0.83, h * 0.46), Offset(w * 0.88, h * 0.48), sparklePaint);

    // 3. Floating Golden Checkmark Badge in Top Right
    final badgeCenter = Offset(w * 0.8, h * 0.32);
    final badgeRadius = w * 0.085;
    canvas.drawCircle(badgeCenter, badgeRadius, Paint()..color = VidyaTriColors.yellowAccent);

    // Checkmark inside badge
    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final checkPath = Path()
      ..moveTo(badgeCenter.dx - badgeRadius * 0.42, badgeCenter.dy)
      ..lineTo(badgeCenter.dx - badgeRadius * 0.1, badgeCenter.dy + badgeRadius * 0.35)
      ..lineTo(badgeCenter.dx + badgeRadius * 0.45, badgeCenter.dy - badgeRadius * 0.35);
    canvas.drawPath(checkPath, checkPaint);

    // 4. Stack of books on the right
    final book1 = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.68, h * 0.68, w * 0.22, h * 0.045), const Radius.circular(2));
    final book2 = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.69, h * 0.635, w * 0.2, h * 0.045), const Radius.circular(2));
    final book3 = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.71, h * 0.59, w * 0.18, h * 0.045), const Radius.circular(2));
    canvas.drawRRect(book1, Paint()..color = VidyaTriColors.navyText);
    canvas.drawRRect(book2, Paint()..color = VidyaTriColors.yellowAccent);
    canvas.drawRRect(book3, Paint()..color = const Color(0xFF6B7FD7));

    // 5. Cheerful Boy with Backpack raising victory fist!
    // Backpack strap
    final backpackPaint = Paint()..color = const Color(0xFF1B326B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.25, h * 0.54, w * 0.1, h * 0.28), const Radius.circular(8)),
      backpackPaint,
    );

    // Curly Hair
    final hairPaint = Paint()..color = const Color(0xFF221513);
    canvas.drawCircle(Offset(w * 0.46, h * 0.38), w * 0.1, hairPaint);
    canvas.drawCircle(Offset(w * 0.52, h * 0.36), w * 0.065, hairPaint);
    canvas.drawCircle(Offset(w * 0.4, h * 0.4), w * 0.06, hairPaint);

    // Face
    final skinPaint = Paint()..color = const Color(0xFFFFD1BA);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.47, h * 0.43), width: w * 0.15, height: h * 0.17),
      skinPaint,
    );

    // Joyful features: closed happy crescent eyes and big open smile
    final facePaint = Paint()
      ..color = const Color(0xFF221513)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    // Eyes (happy upside-down arcs)
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.44, h * 0.42), width: 8, height: 6),
      math.pi,
      math.pi,
      false,
      facePaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.51, h * 0.42), width: 8, height: 6),
      math.pi,
      math.pi,
      false,
      facePaint,
    );

    // Big happy smile
    final mouthPath = Path()
      ..moveTo(w * 0.44, h * 0.46)
      ..quadraticBezierTo(w * 0.48, h * 0.52, w * 0.52, h * 0.46)
      ..close();
    canvas.drawPath(mouthPath, Paint()..color = const Color(0xFF751C2B));

    // Yellow hoodie body
    final bodyPath = Path()
      ..moveTo(w * 0.34, h * 0.88)
      ..quadraticBezierTo(w * 0.36, h * 0.55, w * 0.47, h * 0.55)
      ..quadraticBezierTo(w * 0.6, h * 0.55, w * 0.64, h * 0.88)
      ..close();
    canvas.drawPath(bodyPath, Paint()..color = VidyaTriColors.yellowAccent);

    // Left arm down resting
    canvas.drawLine(
      Offset(w * 0.37, h * 0.62),
      Offset(w * 0.33, h * 0.75),
      Paint()
        ..color = VidyaTriColors.yellowAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );

    // Right arm raised high in victory!
    final raisedArm = Path()
      ..moveTo(w * 0.58, h * 0.62)
      ..quadraticBezierTo(w * 0.64, h * 0.45, w * 0.68, h * 0.35);
    canvas.drawPath(
      raisedArm,
      Paint()
        ..color = VidyaTriColors.yellowAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round,
    );

    // Raised fist
    canvas.drawCircle(Offset(w * 0.69, h * 0.33), 7, skinPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sweeping golden-yellow contour lines on deep navy-black background
class GoldenWaveMeshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw multiple flowing parallel wave curves
    for (int i = 0; i < 9; i++) {
      final linePaint = Paint()
        ..color = VidyaTriColors.yellowAccent.withValues(alpha: 0.15 + (i * 0.05))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 + (i * 0.12)
        ..strokeCap = StrokeCap.round;

      final path = Path();
      final offset = i * 16.0;

      path.moveTo(0, h * 0.25 + offset);
      path.cubicTo(
        w * 0.22,
        h * 0.55 + offset * 0.8,
        w * 0.5,
        h * 0.85 + offset * 0.5,
        w * 0.75,
        h * 0.65 + offset * 0.6,
      );
      path.cubicTo(
        w * 0.88,
        h * 0.52 + offset * 0.5,
        w * 0.95,
        h * 0.58 + offset * 0.4,
        w,
        h * 0.62 + offset * 0.3,
      );

      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sleek modern smartphone frame with notch, metallic bezel, drop shadow, and glow
class ModernPhoneBezel extends StatelessWidget {
  final Widget child;
  final double width;
  final double height;

  const ModernPhoneBezel({
    super.key,
    required this.child,
    this.width = 320,
    this.height = 640,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: VidyaTriColors.metallicBezel,
        borderRadius: BorderRadius.circular(42),
        border: Border.all(
          color: VidyaTriColors.metallicBezelBorder,
          width: 3.5,
        ),
        boxShadow: [
          // Deep drop shadow
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.75),
            blurRadius: 36,
            spreadRadius: 6,
            offset: const Offset(0, 18),
          ),
          // Subtle golden amber glow
          BoxShadow(
            color: VidyaTriColors.yellowAccent.withValues(alpha: 0.14),
            blurRadius: 40,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(38),
        child: Stack(
          children: [
            // Screen Content
            Positioned.fill(
              child: child,
            ),

            // Top front camera notch / speaker
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: width * 0.35,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Color(0xFF14151C),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Camera lens
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF2A2D3C),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Speaker grill
                      Container(
                        width: 32,
                        height: 3,
                        decoration: BoxDecoration(
                          color: const Color(0xFF383B4E),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
