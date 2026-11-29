import 'package:flutter/material.dart';
import '../pages/otp_page.dart';
import '../widgets/mockup_illustrations.dart';

class Screen5SuccessView extends StatelessWidget {
  final VoidCallback? onContinue;

  const Screen5SuccessView({super.key, this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFBFBFE),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Brand Logo Header
              const Center(
                child: VidyaTriBrandHeader(size: 34),
              ),

              const Spacer(flex: 1),

              // Victory Boy Illustration with checkmark badge
              const AccountSuccessIllustration(height: 185),

              const Spacer(flex: 1),

              // Headline: "Account Created Successfully!" with sparkle accents
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Account Created\nSuccessfully!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: VidyaTriColors.navyText,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Yellow sparkle strokes
                  CustomPaint(
                    size: const Size(18, 24),
                    painter: _SparkleStrokePainter(),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Subtext
              const Text(
                "You're all set!\nLet's begin your learning journey\nwith VidyaTri.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VidyaTriColors.subtextGrey,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),

              const Spacer(flex: 2),

              // Yellow Pill Button: "Continue  →"
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    if (onContinue != null) {
                      onContinue!();
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OtpPage(),
                        ),
                      );
                    }
                  },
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
                        'Continue',
                        style: TextStyle(
                          color: VidyaTriColors.navyText,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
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

              // 3 Pagination dots (dot 3 yellow active)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
                  const SizedBox(width: 6),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: VidyaTriColors.yellowAccent,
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
