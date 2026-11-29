import 'package:flutter/material.dart';
import 'forgot_password_screen.dart';
import 'pages/otp_page.dart';
import 'services/app_data.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool obscurePassword = true;
  bool rememberMe = true;
  bool isLoading = false;

  late final AnimationController _animController;
  late final Animation<double> _logoScale;
  late final Animation<double> _formFade;
  late final Animation<Offset> _formSlide;

  // Exact Brand Colors
  static const Color primaryNavy = Color(0xFF10213C);
  static const Color goldenYellow = Color(0xFFFFB21A);
  static const Color lightBackground = Color(0xFFF7F8FF);
  static const Color primaryText = Color(0xFF172B55);
  static const Color secondaryText = Color(0xFF777986);
  static const Color inputBorder = Color(0xFFD9DCE8);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _logoScale = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
    );

    _formFade = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
    );

    _formSlide = Tween<Offset>(
      begin: const Offset(0.0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    ));

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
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
      backgroundColor: lightBackground,
      body: Stack(
        children: [
          // Subtle educational floating geometric elements
          const Positioned.fill(
            child: _DecorativeBackground(),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 1. BRANDING SECTION
                          ScaleTransition(
                            scale: _logoScale,
                            child: Container(
                              width: 72,
                              height: 72,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: primaryNavy,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: primaryNavy.withValues(alpha: 0.18),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                'icon.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Heading & Subtitle
                          Text(
                            'Welcome to VidyaTri',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: primaryText,
                                  letterSpacing: -0.5,
                                  fontSize: 24,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 13,
                                  color: secondaryText,
                                  fontWeight: FontWeight.w500,
                                ),
                                children: [
                                  TextSpan(text: 'Continue your learning journey with '),
                                  TextSpan(
                                    text: 'VidyaTri.',
                                    style: TextStyle(
                                      color: goldenYellow,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // 2. LOGIN FORM CARD
                          SlideTransition(
                            position: _formSlide,
                            child: FadeTransition(
                              opacity: _formFade,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 24,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: inputBorder.withValues(alpha: 0.6),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryNavy.withValues(alpha: 0.06),
                                      blurRadius: 30,
                                      offset: const Offset(0, 12),
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    // Sub-heading inside card
                                    Text(
                                      'Welcome Back!',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: primaryNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Log in to continue where you left off.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: secondaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 14),

                                    // Email / Phone Field
                                    _InputField(
                                      controller: emailController,
                                      labelText: 'Email or Phone',
                                      hintText: 'student@example.com / 9876543210',
                                      prefixIcon: Icons.alternate_email_rounded,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                    ),
                                    const SizedBox(height: 12),

                                    // Password Field
                                    _InputField(
                                      controller: passwordController,
                                      labelText: 'Password',
                                      hintText: 'Enter your password (min 8 chars)',
                                      prefixIcon: Icons.lock_outline_rounded,
                                      obscureText: obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) {
                                        if (!isLoading) login();
                                      },
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          obscurePassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          color: primaryNavy.withValues(alpha: 0.65),
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            obscurePassword = !obscurePassword;
                                          });
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 12),

                                    // Remember Me & Forgot Password Row
                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      runSpacing: 4,
                                      children: [
                                        InkWell(
                                          borderRadius: BorderRadius.circular(6),
                                          onTap: () {
                                            setState(() {
                                              rememberMe = !rememberMe;
                                            });
                                          },
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              SizedBox(
                                                width: 20,
                                                height: 20,
                                                child: Checkbox(
                                                  value: rememberMe,
                                                  activeColor: primaryNavy,
                                                  checkColor: goldenYellow,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  onChanged: (v) {
                                                    setState(() {
                                                      rememberMe = v ?? true;
                                                    });
                                                  },
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'Remember Me',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: primaryText.withValues(alpha: 0.85),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 2,
                                            ),
                                            visualDensity: VisualDensity.compact,
                                            foregroundColor: primaryNavy,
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
                                            'Forgot password?',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),

                                    // 3. LOGIN BUTTON
                                    _GoldenButton(
                                      label: 'Login',
                                      isLoading: isLoading,
                                      onPressed: isLoading ? null : login,
                                    ),

                                    const SizedBox(height: 14),

                                    // Sign Up Navigation
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      crossAxisAlignment: WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          "Don't have an account?",
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: secondaryText,
                                          ),
                                        ),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.only(left: 6),
                                            visualDensity: VisualDensity.compact,
                                            foregroundColor: primaryNavy,
                                          ),
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => const SignupScreen(),
                                              ),
                                            );
                                          },
                                          child: const Text(
                                            'Sign Up',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              decoration: TextDecoration.underline,
                                              decorationColor: goldenYellow,
                                              decorationThickness: 2,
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

                          const SizedBox(height: 12),

                          // Terms and Privacy Footer
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Terms of Service',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: secondaryText.withValues(alpha: 0.8),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  '•',
                                  style: TextStyle(
                                    color: secondaryText.withValues(alpha: 0.6),
                                  ),
                                ),
                              ),
                              Text(
                                'Privacy Policy',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: secondaryText.withValues(alpha: 0.8),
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
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable Premium Golden Action Button with smooth press animation
class _GoldenButton extends StatefulWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  const _GoldenButton({
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<_GoldenButton> createState() => _GoldenButtonState();
}

class _GoldenButtonState extends State<_GoldenButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onPressed == null
          ? null
          : (_) => setState(() => _isPressed = true),
      onTapUp: widget.onPressed == null
          ? null
          : (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: SizedBox(
          height: 54,
          child: ElevatedButton(
            onPressed: widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFB21A),
              disabledBackgroundColor: const Color(0xFFFFB21A).withValues(alpha: 0.7),
              foregroundColor: const Color(0xFF10213C),
              elevation: _isPressed ? 1 : 3,
              shadowColor: const Color(0xFFFFB21A).withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: widget.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10213C)),
                    ),
                  )
                : Text(
                    widget.label,
                    style: const TextStyle(
                      color: Color(0xFF10213C),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Reusable Styled Input Field
class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final String hintText;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  const _InputField({
    required this.controller,
    required this.labelText,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF172B55),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onSubmitted: onSubmitted,
          style: const TextStyle(
            color: Color(0xFF10213C),
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: const Color(0xFF777986).withValues(alpha: 0.6),
              fontSize: 14,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            prefixIcon: Icon(
              prefixIcon,
              color: const Color(0xFF10213C).withValues(alpha: 0.7),
              size: 20,
            ),
            suffixIcon: suffixIcon,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFFD9DCE8),
                width: 1.2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: Color(0xFFFFB21A),
                width: 2.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Subtle educational background graphics painter
class _DecorativeBackground extends StatelessWidget {
  const _DecorativeBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BackgroundPainter(),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final lavenderPaint = Paint()
      ..color = const Color(0xFFB8B5FF).withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final yellowPaint = Paint()
      ..color = const Color(0xFFFFB21A).withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = const Color(0xFFB8B5FF).withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Top-left gentle gradient circle
    canvas.drawCircle(Offset(size.width * 0.1, size.height * 0.12), 110, lavenderPaint);

    // Bottom-right gentle warm circle
    canvas.drawCircle(Offset(size.width * 0.9, size.height * 0.85), 140, yellowPaint);

    // Floating subtle geometric dots & diamonds
    _drawDiamond(canvas, Offset(size.width * 0.82, size.height * 0.18), 16, outlinePaint);
    _drawDiamond(canvas, Offset(size.width * 0.15, size.height * 0.75), 20, outlinePaint);

    // Floating dot clusters
    final dotPaint = Paint()
      ..color = const Color(0xFF10213C).withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width * 0.25, size.height * 0.35), 4, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.78, size.height * 0.55), 5, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.38), 3, dotPaint);
    canvas.drawCircle(Offset(size.width * 0.12, size.height * 0.52), 4, dotPaint);
  }

  void _drawDiamond(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - size)
      ..lineTo(center.dx + size, center.dy)
      ..lineTo(center.dx, center.dy + size)
      ..lineTo(center.dx - size, center.dy)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
