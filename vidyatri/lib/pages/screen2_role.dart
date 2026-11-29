import 'package:flutter/material.dart';
import '../widgets/mockup_illustrations.dart';

class Screen2RoleView extends StatelessWidget {
  final ValueChanged<String>? onRoleSelected;

  const Screen2RoleView({super.key, this.onRoleSelected});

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

              // Student + Teacher Illustration with glowing lightbulb
              const Screen2RoleIllustration(height: 185),

              const Spacer(flex: 1),

              // Headline: "Are you a teacher or a student?"
              const Text(
                'Are you a teacher\nor a student?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: VidyaTriColors.navyText,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  height: 1.25,
                ),
              ),

              const Spacer(flex: 2),

              // Button 1: "I'm a Student  →" (Light yellow pill)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => onRoleSelected?.call('student'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFF1C6),
                    foregroundColor: VidyaTriColors.navyText,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.school_outlined,
                        color: VidyaTriColors.navyText,
                        size: 20,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "I'm a Student",
                          style: TextStyle(
                            color: VidyaTriColors.navyText,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: VidyaTriColors.navyText,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Button 2: "I'm a Teacher  →" (Light lavender pill)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => onRoleSelected?.call('teacher'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: VidyaTriColors.lavenderButton,
                    foregroundColor: VidyaTriColors.navyText,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: Row(
                    children: const [
                      Icon(
                        Icons.people_alt_outlined,
                        color: VidyaTriColors.navyText,
                        size: 20,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "I'm a Teacher",
                          style: TextStyle(
                            color: VidyaTriColors.navyText,
                            fontWeight: FontWeight.w700,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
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

              // 3 Pagination dots (dot 2 yellow active)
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
