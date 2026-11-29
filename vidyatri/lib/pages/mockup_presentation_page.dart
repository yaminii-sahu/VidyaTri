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
  bool _forceMobileView = false;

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
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 920 && !_forceMobileView;

    if (isDesktop) {
      return _buildDesktopShowcase(context, size);
    } else {
      return _buildMobileExperience(context);
    }
  }

  /// 3-Phone Presentation Showcase on Deep Navy-Black with Golden Wave Contour Lines
  Widget _buildDesktopShowcase(BuildContext context, Size size) {
    final phoneHeight = (size.height * 0.76).clamp(520.0, 680.0);
    final phoneWidth = phoneHeight * 0.49;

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
            left: size.width * 0.15,
            top: size.height * 0.25,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: VidyaTriColors.yellowAccent.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            right: size.width * 0.15,
            top: size.height * 0.35,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF7C83FD).withValues(alpha: 0.08),
              ),
            ),
          ),

          // 3. Top subtle showcase banner with view toggle
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              child: Row(
                children: [
                  const VidyaTriBrandHeader(size: 28),
                  const Spacer(),
                  // View mode toggle button
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _forceMobileView = true;
                      });
                    },
                    icon: const Icon(
                      Icons.smartphone_rounded,
                      color: VidyaTriColors.yellowAccent,
                      size: 18,
                    ),
                    label: const Text(
                      'Mobile View',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Centered 3 Phones Side-by-Side
          Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
              child: Row(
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

                  SizedBox(width: (size.width * 0.035).clamp(20.0, 48.0)),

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

                  SizedBox(width: (size.width * 0.035).clamp(20.0, 48.0)),

                  // PHONE 3: Log In / Sign Up / Success
                  _buildShowcasePhone(
                    index: 2,
                    width: phoneWidth,
                    height: phoneHeight,
                    child: _buildPhone3Content(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
              ? Matrix4.diagonal3Values(1.03, 1.03, 1.0)
              : Matrix4.diagonal3Values(0.98, 0.98, 1.0),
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
          if (_forceMobileView)
            Positioned(
              top: 40,
              right: 16,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _forceMobileView = false;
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
