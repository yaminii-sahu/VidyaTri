import 'package:flutter/material.dart';
import '../services/app_data.dart';
import '../widgets/mockup_illustrations.dart';
import 'screen5_success.dart';

class Screen4SignupView extends StatefulWidget {
  final VoidCallback? onBackPressed;
  final VoidCallback? onAccountCreated;
  final bool isEmbedded;

  const Screen4SignupView({
    super.key,
    this.onBackPressed,
    this.onAccountCreated,
    this.isEmbedded = false,
  });

  @override
  State<Screen4SignupView> createState() => _Screen4SignupViewState();
}

class _Screen4SignupViewState extends State<Screen4SignupView> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  bool isValidEmail(String value) {
    return RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(value);
  }

  bool isValidPhone(String value) {
    return RegExp(r'^[0-9]{10}$').hasMatch(value);
  }

  Future<void> createAccount() async {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (name.isEmpty) {
      _showMessage('Please enter your full name');
      return;
    }

    if (email.isEmpty || !isValidEmail(email)) {
      _showMessage('Please enter a valid email address');
      return;
    }

    if (phone.isEmpty || !isValidPhone(phone)) {
      _showMessage('Please enter a valid 10-digit phone number');
      return;
    }

    if (password.length < 8) {
      _showMessage('Password must be at least 8 characters');
      return;
    }

    if (password != confirmPassword) {
      _showMessage('Passwords do not match');
      return;
    }

    setState(() {
      isLoading = true;
    });

    await AppData.registerUser(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (widget.onAccountCreated != null) {
      widget.onAccountCreated!();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const Screen5SuccessView(),
        ),
      );
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Organic soft yellow background blobs (top right & bottom)
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDB3).withValues(alpha: 0.65),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(150),
                  topLeft: Radius.circular(80),
                  bottomRight: Radius.circular(80),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEDB3).withValues(alpha: 0.45),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(130),
                  bottomRight: Radius.circular(80),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.isEmbedded ? 18 : 24,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Top Bar: Back arrow on left, Centered Brand Header
                      Row(
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: VidyaTriColors.navyText,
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
                          const Expanded(
                            child: Center(
                              child: VidyaTriBrandHeader(size: 30),
                            ),
                          ),
                          const SizedBox(width: 24), // Balance spacing
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Heading: "Sign Up" with yellow sparkle strokes
                      Row(
                        children: [
                          const Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: VidyaTriColors.navyText,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(width: 6),
                          CustomPaint(
                            size: const Size(16, 20),
                            painter: _SparkleStrokePainter(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Subtitle
                      const Text(
                        'Create your account to get started with VidyaTri.',
                        style: TextStyle(
                          fontSize: 13,
                          color: VidyaTriColors.subtextGrey,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 1. Full Name
                      _buildPillField(
                        controller: nameController,
                        hint: 'Full Name',
                        icon: Icons.person_outline_rounded,
                        keyboardType: TextInputType.name,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),

                      // 2. Email
                      _buildPillField(
                        controller: emailController,
                        hint: 'Email',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),

                      // 3. Phone Number
                      _buildPillField(
                        controller: phoneController,
                        hint: 'Phone Number',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),

                      // 4. Password
                      _buildPillField(
                        controller: passwordController,
                        hint: 'Password',
                        icon: Icons.lock_outline_rounded,
                        obscureText: obscurePassword,
                        textInputAction: TextInputAction.next,
                        suffixIcon: IconButton(
                          splashRadius: 18,
                          icon: Icon(
                            obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: VidyaTriColors.subtextGrey,
                            size: 19,
                          ),
                          onPressed: () {
                            setState(() {
                              obscurePassword = !obscurePassword;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 5. Confirm Password
                      _buildPillField(
                        controller: confirmPasswordController,
                        hint: 'Confirm Password',
                        icon: Icons.lock_outline_rounded,
                        obscureText: obscureConfirmPassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          if (!isLoading) createAccount();
                        },
                        suffixIcon: IconButton(
                          splashRadius: 18,
                          icon: Icon(
                            obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: VidyaTriColors.subtextGrey,
                            size: 19,
                          ),
                          onPressed: () {
                            setState(() {
                              obscureConfirmPassword = !obscureConfirmPassword;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Yellow Pill Button: "Create Account  →"
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : createAccount,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: VidyaTriColors.yellowAccent,
                            disabledBackgroundColor:
                                VidyaTriColors.yellowAccent.withValues(alpha: 0.7),
                            foregroundColor: VidyaTriColors.navyText,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        VidyaTriColors.navyText),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Text(
                                      'Create Account',
                                      style: TextStyle(
                                        color: VidyaTriColors.navyText,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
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
                      const SizedBox(height: 18),

                      // Divider "Or continue with"
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 1,
                              color: VidyaTriColors.borderGrey.withValues(alpha: 0.8),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'Or continue with',
                              style: TextStyle(
                                color: VidyaTriColors.subtextGrey.withValues(alpha: 0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: 1,
                              color: VidyaTriColors.borderGrey.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // White pill button: "Continue with Google"
                      SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Google Authentication configured for VidyaTri.'),
                                backgroundColor: VidyaTriColors.navyText,
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(
                                color: VidyaTriColors.borderGrey, width: 1.2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.g_mobiledata_rounded,
                                color: Colors.redAccent,
                                size: 26,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Continue with Google',
                                style: TextStyle(
                                  color: VidyaTriColors.navyText,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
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

  Widget _buildPillField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    ValueChanged<String>? onSubmitted,
    Widget? suffixIcon,
  }) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: VidyaTriColors.borderGrey, width: 1.2),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(
            icon,
            color: VidyaTriColors.subtextGrey,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              onSubmitted: onSubmitted,
              style: const TextStyle(
                color: VidyaTriColors.navyText,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: Color(0xFF9AA0AC),
                  fontSize: 13.5,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          ?suffixIcon,
        ],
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

    canvas.drawLine(Offset(size.width * 0.1, size.height * 0.2),
        Offset(size.width * 0.8, size.height * 0.1), paint);
    canvas.drawLine(Offset(size.width * 0.3, size.height * 0.5),
        Offset(size.width * 0.9, size.height * 0.5), paint);
    canvas.drawLine(Offset(size.width * 0.1, size.height * 0.8),
        Offset(size.width * 0.8, size.height * 0.9), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
