import 'package:flutter/material.dart';
import '../widgets/mockup_illustrations.dart';

class Screen1WelcomeView extends StatelessWidget {
  final VoidCallback? onGetStarted;

  const Screen1WelcomeView({super.key, this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFBFBFE),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Brand Logo Header
              const Center(
                child: VidyaTriBrandHeader(size: 34),
              ),

              const Spacer(flex: 1),

              // Student Desk Vector Illustration
              const Screen1StudentIllustration(height: 185),

              const Spacer(flex: 1),

              // Headline: "Welcome to VidyaTri" with sparkle strokes
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: const [
                      Text(
                        'Welcome to',
                        style: TextStyle(
                          color: VidyaTriColors.navyText,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        'VidyaTri',
                        style: TextStyle(
                          color: VidyaTriColors.navyText,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  // Yellow sparkle strokes
                  CustomPaint(
                    size: const Size(18, 24),
                    painter: _SparkleStrokePainter(),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Subtext
              const Text(
                'Learn, Grow, Achieve —\nYour complete learning companion.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VidyaTriColors.subtextGrey,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),

              const Spacer(flex: 2),

              // Yellow Pill Button: "Let's Get Started  →"
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: onGetStarted,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VidyaTriColors.yellowAccent,
                    foregroundColor: VidyaTriColors.navyText,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        "Let's Get Started",
                        style: TextStyle(
                          color: VidyaTriColors.navyText,
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: VidyaTriColors.navyText,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // 3 Pagination dots (dot 1 yellow active)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: VidyaTriColors.yellowAccent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: VidyaTriColors.borderGrey.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: VidyaTriColors.borderGrey.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _SparkleStrokePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = VidyaTriColors.yellowAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(size.width * 0.1, size.height * 0.2), Offset(size.width * 0.8, size.height * 0.1), paint);
    canvas.drawLine(Offset(size.width * 0.3, size.height * 0.5), Offset(size.width * 0.9, size.height * 0.5), paint);
    canvas.drawLine(Offset(size.width * 0.1, size.height * 0.8), Offset(size.width * 0.8, size.height * 0.9), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
