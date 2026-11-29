import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'pages/otp_page.dart';
import 'pages/screen1_welcome.dart';
import 'pages/screen2_role.dart';
import 'pages/screen4_signup.dart';
import 'pages/screen5_success.dart';
import 'services/app_data.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _advanceTo(int index) {
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentPage == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentPage > 0) {
          _advanceTo(_currentPage - 1);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: PageView(
          controller: _pageController,
          physics: const BouncingScrollPhysics(),
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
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
                AppData.completeOnboarding();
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
      ),
    );
  }
}
