import 'package:flutter/material.dart';
import 'forgot_password_screen.dart';
import 'pages/otp_page.dart';
import 'services/app_data.dart';
import 'signup_screen.dart';

/// Screen 3 matching the exact high-fidelity mockup:
/// - Back arrow at top left
/// - Soft yellow organic blob shapes in top right and bottom corners
/// - Heading "Hi there! 👋" in bold navy, then larger "Log In", then subtext "Continue your learning journey with VidyaTri."
/// - Rounded pill outlined input fields: user icon with placeholder "Email or Phone", lock icon with placeholder "Password" + eye-off
/// - Blue "Forgot Password?" link right-aligned
/// - Full-width yellow pill button: "Log In →"
/// - Divider "Or continue with"
/// - White outlined pill button with Google logo: "Continue with Google"
/// - Bottom: "Don't have an account? Sign Up" in indigo/blue
class LoginScreen extends StatefulWidget {
  final bool isEmbedded;
  final VoidCallback? onBackPressed;
  final VoidCallback? onSignUpTapped;

  const LoginScreen({
    super.key,
    this.isEmbedded = false,
    this.onBackPressed,
    this.onSignUpTapped,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;

  // Exact Brand Mockup Palette
  static const Color primaryNavy = Color(0xFF12194A);
  static const Color primaryYellow = Color(0xFFFFC107);
  static const Color linkBlue = Color(0xFF3B5998);
  static const Color textSecondary = Color(0xFF6C727F);
  static const Color fieldBorder = Color(0xFFD6DAE5);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool isValidEmailOrPhone(String value) {
    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
    final phoneRegex = RegExp(r'^[0-9]{10}$');
    return emailRegex.hasMatch(value) || phoneRegex.hasMatch(value);
  }

  Future<void> login() async {
    final emailOrPhone = emailController.text.trim();
    final password = passwordController.text;

    if (emailOrPhone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email or phone number'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (!isValidEmailOrPhone(emailOrPhone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid email or 10-digit phone number'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (password.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 8 characters'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final ok = await AppData.authenticateUser(
      emailOrPhone: emailOrPhone,
      password: password,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect password. Please try again.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final otp = AppData.generateOtp();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Offline OTP generated: $otp'),
        duration: const Duration(seconds: 4),
        backgroundColor: primaryNavy,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const OtpPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Organic soft yellow background blobs (top right & bottom corners)
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDB3).withValues(alpha: 0.65),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(160),
                  topLeft: Radius.circular(100),
                  bottomRight: Radius.circular(100),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDB3).withValues(alpha: 0.45),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(140),
                  bottomRight: Radius.circular(90),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isEmbedded ? 18 : 24,
                    vertical: widget.isEmbedded ? 12 : 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Back Arrow Button at top left
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: primaryNavy,
                            size: 24,
                          ),
                          onPressed: () {
                            if (widget.onBackPressed != null) {
                              widget.onBackPressed!();
                            } else if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                          },
                        ),
                      ),
                      SizedBox(height: widget.isEmbedded ? 12 : 20),

                      // Heading "Hi there! 👋"
                      Row(
                        children: const [
                          Text(
                            'Hi there! ',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: primaryNavy,
                            ),
                          ),
                          Text(
                            '👋',
                            style: TextStyle(fontSize: 22),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // "Log In"
                      Text(
                        'Log In',
                        style: TextStyle(
                          fontSize: widget.isEmbedded ? 24 : 30,
                          fontWeight: FontWeight.w800,
                          color: primaryNavy,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Subtitle
                      Text(
                        'Continue your learning journey with VidyaTri.',
                        style: TextStyle(
                          fontSize: widget.isEmbedded ? 12.5 : 14,
                          color: textSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: widget.isEmbedded ? 16 : 32),

                      // Input 1: Email or Phone (Pill shaped)
                      Container(
                        height: widget.isEmbedded ? 46 : 54,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: fieldBorder, width: 1.2),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              color: textSecondary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: emailController,
                                style: const TextStyle(
                                  color: primaryNavy,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                  hintText: 'Email or Phone',
                                  hintStyle: TextStyle(
                                    color: Color(0xFF9AA0AC),
                                    fontSize: 14,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: widget.isEmbedded ? 10 : 16),

                      // Input 2: Password (Pill shaped)
                      Container(
                        height: widget.isEmbedded ? 46 : 54,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: fieldBorder, width: 1.2),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              color: textSecondary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: passwordController,
                                obscureText: obscurePassword,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) {
                                  if (!isLoading) login();
                                },
                                style: const TextStyle(
                                  color: primaryNavy,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Password',
                                  hintStyle: TextStyle(
                                    color: Color(0xFF9AA0AC),
                                    fontSize: 14,
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            IconButton(
                              splashRadius: 18,
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: textSecondary,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Small blue "Forgot Password?" right-aligned
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            foregroundColor: linkBlue,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ForgotPasswordScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: linkBlue,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: widget.isEmbedded ? 14 : 24),

                      // Wide yellow pill button: "Log In →"
                      SizedBox(
                        height: widget.isEmbedded ? 46 : 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryYellow,
                            disabledBackgroundColor: primaryYellow.withValues(alpha: 0.7),
                            foregroundColor: primaryNavy,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(primaryNavy),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Text(
                                      'Log In',
                                      style: TextStyle(
                                        color: primaryNavy,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      color: primaryNavy,
                                      size: 18,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      SizedBox(height: widget.isEmbedded ? 12 : 24),

                      // Divider "Or continue with"
                      Row(
                        children: [
                          Expanded(
                            child: Divider(color: fieldBorder.withValues(alpha: 0.8), thickness: 1),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'Or continue with',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary.withValues(alpha: 0.85),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Divider(color: fieldBorder.withValues(alpha: 0.8), thickness: 1),
                          ),
                        ],
                      ),
                      SizedBox(height: widget.isEmbedded ? 12 : 20),

                      // White outlined pill button with Google logo: "Continue with Google"
                      SizedBox(
                        height: widget.isEmbedded ? 44 : 52,
                        child: OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Google Sign-In is ready for authentication.'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: fieldBorder, width: 1.2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Google multi-colored icon representation
                              Image.network(
                                'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                                width: 20,
                                height: 20,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.g_mobiledata_rounded,
                                  color: Colors.redAccent,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Continue with Google',
                                style: TextStyle(
                                  color: primaryNavy,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: widget.isEmbedded ? 14 : 32),

                      // Don't have an account? Sign Up
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            "Don't have an account? ",
                            style: TextStyle(
                              fontSize: 13,
                              color: textSecondary,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              if (widget.onSignUpTapped != null) {
                                widget.onSignUpTapped!();
                              } else {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SignupScreen(),
                                  ),
                                );
                              }
                            },
                            child: const Text(
                              'Sign Up',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: linkBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
