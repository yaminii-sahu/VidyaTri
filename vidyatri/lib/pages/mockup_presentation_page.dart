import 'package:flutter/material.dart';
import '../login_screen.dart';
import '../pages/otp_page.dart';
import '../services/app_data.dart';
import '../widgets/mockup_illustrations.dart';
import 'screen1_welcome.dart';
import 'screen2_role.dart';
import 'screen4_signup.dart';
import 'screen5_success.dart';

class MockupPresentationPage extends StatefulWidget {
  const MockupPresentationPage({super.key});

  @override
  State<MockupPresentationPage> createState() => _MockupPresentationPageState();
}

class _MockupPresentationPageState extends State<MockupPresentationPage> {
  final PageController _mobilePageController = PageController();
  int _activePhoneIndex = 0; // For showcase highlight
  int _phone3SubScreen = 0; // 0: Login, 1: Sign Up, 2: Success
  int _viewMode = 0; // 0: 3-Phone Onboarding, 1: 2-Phone Sign Up, 2: Mobile Flow

  @override
  void dispose() {
    _mobilePageController.dispose();
    super.dispose();
  }

  void _advanceTo(int index) {
    setState(() {
      _activePhoneIndex = index;
    });
    if (_mobilePageController.hasClients) {
      _mobilePageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 900 && _viewMode != 2;

    if (isDesktop) {
      return _buildDesktopShowcase(context, size);
    } else {
      return _buildMobileExperience(context);
    }
  }

  /// Desktop / Tablet Landscape Showcase on Deep Navy-Black with Golden Wave Lines
  Widget _buildDesktopShowcase(BuildContext context, Size size) {
    // Proportional dimensions for phone frames
    double phoneHeight = (size.height * 0.76).clamp(520.0, 670.0);
    double phoneWidth = phoneHeight * 0.49;

    return Scaffold(
      backgroundColor: VidyaTriColors.darkBackground,
      body: Stack(
        children: [
          // 1. Flowing golden wave contour mesh lines
          Positioned.fill(
            child: CustomPaint(
              painter: GoldenWaveMeshPainter(),
            ),
          ),

          // 2. Ambient golden and purple glow lights behind phones
          Positioned(
            left: size.width * 0.12,
            top: size.height * 0.22,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: VidyaTriColors.yellowAccent.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            right: size.width * 0.12,
            top: size.height * 0.3,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF7C83FD).withValues(alpha: 0.08),
              ),
            ),
          ),

          // 3. Top Navigation Bar (High contrast white brand text + View Switcher)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              child: Row(
                children: [
                  const VidyaTriBrandHeader(size: 30, isDarkBackground: true),
                  const Spacer(),

                  // Mode Selector Segmented Pill
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildModeTab(
                          label: 'Onboarding (3)',
                          icon: Icons.view_carousel_rounded,
                          isSelected: _viewMode == 0,
                          onTap: () => setState(() => _viewMode = 0),
                        ),
                        const SizedBox(width: 4),
                        _buildModeTab(
                          label: 'Sign Up Flow (2)',
                          icon: Icons.person_add_alt_1_rounded,
                          isSelected: _viewMode == 1,
                          onTap: () => setState(() => _viewMode = 1),
                        ),
                        const SizedBox(width: 4),
                        _buildModeTab(
                          label: 'Mobile View',
                          icon: Icons.smartphone_rounded,
                          isSelected: _viewMode == 2,
                          onTap: () => setState(() => _viewMode = 2),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Centered Interactive Phones (Automatically scaled to prevent clipping)
          Positioned.fill(
            top: 76,
            bottom: 20,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: _viewMode == 1
                      ? _buildSignUpTwoPhoneShowcase(phoneWidth, phoneHeight)
                      : _buildOnboardingThreePhoneShowcase(phoneWidth, phoneHeight),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? VidyaTriColors.yellowAccent
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? VidyaTriColors.navyText : Colors.white70,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? VidyaTriColors.navyText : Colors.white,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3-Phone Showcase (Welcome, Role Selection, Login)
  Widget _buildOnboardingThreePhoneShowcase(double phoneWidth, double phoneHeight) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // PHONE 1: Welcome & Onboarding
        _buildShowcasePhone(
          index: 0,
          width: phoneWidth,
          height: phoneHeight,
          child: Screen1WelcomeView(
            onGetStarted: () => _advanceTo(1),
          ),
        ),

        const SizedBox(width: 36),

        // PHONE 2: Role Selection
        _buildShowcasePhone(
          index: 1,
          width: phoneWidth,
          height: phoneHeight,
          child: Screen2RoleView(
            onRoleSelected: (role) {
              AppData.updateStudent(medium: 'English');
              _advanceTo(2);
            },
          ),
        ),

        const SizedBox(width: 36),

        // PHONE 3: Log In / Sign Up / Success
        _buildShowcasePhone(
          index: 2,
          width: phoneWidth,
          height: phoneHeight,
          child: _buildPhone3Content(),
        ),
      ],
    );
  }

  /// 2-Phone Showcase matching user's Sign Up mockup (Sign Up Form & Account Created Successfully)
  Widget _buildSignUpTwoPhoneShowcase(double phoneWidth, double phoneHeight) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left Phone: Sign Up Screen
        _buildShowcasePhone(
          index: 0,
          width: phoneWidth,
          height: phoneHeight,
          child: Screen4SignupView(
            isEmbedded: true,
            onBackPressed: () => setState(() => _viewMode = 0),
            onAccountCreated: () => setState(() => _activePhoneIndex = 1),
          ),
        ),

        const SizedBox(width: 48),

        // Right Phone: Account Created Successfully Screen
        _buildShowcasePhone(
          index: 1,
          width: phoneWidth,
          height: phoneHeight,
          child: Screen5SuccessView(
            onContinue: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const OtpPage()),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPhone3Content() {
    switch (_phone3SubScreen) {
      case 1:
        return Screen4SignupView(
          isEmbedded: true,
          onBackPressed: () {
            setState(() {
              _phone3SubScreen = 0;
            });
          },
          onAccountCreated: () {
            setState(() {
              _phone3SubScreen = 2;
            });
          },
        );
      case 2:
        return Screen5SuccessView(
          onContinue: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const OtpPage()),
            );
          },
        );
      case 0:
      default:
        return LoginScreen(
          isEmbedded: true,
          onSignUpTapped: () {
            setState(() {
              _phone3SubScreen = 1;
            });
          },
        );
    }
  }

  Widget _buildShowcasePhone({
    required int index,
    required double width,
    required double height,
    required Widget child,
  }) {
    final isSelected = _activePhoneIndex == index;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _activePhoneIndex = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          transform: isSelected
              ? Matrix4.diagonal3Values(1.025, 1.025, 1.0)
              : Matrix4.diagonal3Values(0.985, 0.985, 1.0),
          child: ModernPhoneBezel(
            width: width,
            height: height,
            child: child,
          ),
        ),
      ),
    );
  }

  /// Mobile / Tablet Single Screen View with PageView
  Widget _buildMobileExperience(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          PageView(
            controller: _mobilePageController,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (index) {
              setState(() {
                _activePhoneIndex = index;
              });
            },
            children: [
              // Screen 1: Welcome
              Screen1WelcomeView(
                onGetStarted: () => _advanceTo(1),
              ),

              // Screen 2: Role Selection
              Screen2RoleView(
                onRoleSelected: (role) {
                  AppData.updateStudent(medium: 'English');
                  _advanceTo(2);
                },
              ),

              // Screen 3: Log In
              LoginScreen(
                onBackPressed: () => _advanceTo(1),
                onSignUpTapped: () => _advanceTo(3),
              ),

              // Screen 4: Sign Up
              Screen4SignupView(
                onBackPressed: () => _advanceTo(2),
                onAccountCreated: () => _advanceTo(4),
              ),

              // Screen 5: Account Created Successfully!
              Screen5SuccessView(
                onContinue: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const OtpPage()),
                  );
                },
              ),
            ],
          ),

          // Return to Showcase button if wide screen user chose mobile view
          if (_viewMode == 2)
            Positioned(
              top: 40,
              right: 16,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _viewMode = 0;
                  });
                },
                icon: const Icon(
                  Icons.desktop_windows_rounded,
                  color: VidyaTriColors.navyText,
                  size: 16,
                ),
                label: const Text(
                  'Showcase',
                  style: TextStyle(
                    color: VidyaTriColors.navyText,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: VidyaTriColors.yellowLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
