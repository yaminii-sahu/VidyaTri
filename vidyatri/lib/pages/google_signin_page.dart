import 'package:flutter/material.dart';
import '../main.dart';
import '../services/app_data.dart';
import '../widgets/google_logo.dart';

class GoogleSignInPage extends StatefulWidget {
  const GoogleSignInPage({super.key});

  @override
  State<GoogleSignInPage> createState() => _GoogleSignInPageState();
}

class _GoogleSignInPageState extends State<GoogleSignInPage> {
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  bool _showCustomAccountForm = false;
  bool _isSigningIn = false;

  static const Color _navy = Color(0xFF10213C);
  static const Color _googleBlue = Color(0xFF1A73E8);

  final List<Map<String, String>> _suggestedAccounts = [
    {
      'name': 'Aarav Sharma',
      'email': 'aarav.sharma@gmail.com',
      'initials': 'AS',
    },
    {
      'name': 'Priya Verma',
      'email': 'priya.verma@gmail.com',
      'initials': 'PV',
    },
  ];

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _completeGoogleSignIn({
    required String name,
    required String email,
  }) async {
    setState(() => _isSigningIn = true);

    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    AppData.updateStudent(
      name: name.trim(),
      email: email.trim(),
    );
    await AppData.completeOnboarding();
    await AppData.setLoggedIn(true);

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainNavigation()),
      (route) => false,
    );
  }

  void _submitCustomAccount() {
    final email = _emailController.text.trim();
    final name = _nameController.text.trim();
    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name')),
      );
      return;
    }
    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid Google email address')),
      );
      return;
    }
    _completeGoogleSignIn(name: name, email: email);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _navy),
          onPressed: _isSigningIn ? null : () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: _isSigningIn
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: _googleBlue),
                          SizedBox(height: 20),
                          Text(
                            'Signing in with Google...',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: _navy,
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Google Header
                        Row(
                          children: const [
                            GoogleLogoIcon(size: 24),
                            SizedBox(width: 10),
                            Text(
                              'Sign in with Google',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF444746),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 28),

                        Text(
                          _showCustomAccountForm
                              ? 'Sign in to VidyaTri'
                              : 'Choose an account',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F1F1F),
                          ),
                        ),
                        const SizedBox(height: 6),
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF444746),
                            ),
                            children: [
                              TextSpan(text: 'to continue to '),
                              TextSpan(
                                text: 'VidyaTri',
                                style: TextStyle(
                                  color: _googleBlue,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        if (!_showCustomAccountForm) ...[
                          ..._suggestedAccounts.map((acc) {
                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _completeGoogleSignIn(
                                name: acc['name']!,
                                email: acc['email']!,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 8,
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: _googleBlue.withValues(alpha: 0.14),
                                      child: Text(
                                        acc['initials']!,
                                        style: const TextStyle(
                                          color: _googleBlue,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            acc['name']!,
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF1F1F1F),
                                            ),
                                          ),
                                          Text(
                                            acc['email']!,
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: Color(0xFF5F6368),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right_rounded,
                                      color: Color(0xFF5F6368),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const Divider(height: 20),
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(() => _showCustomAccountForm = true),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 8,
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: Color(0xFFF1F3F4),
                                    child: Icon(
                                      Icons.person_add_alt_1_outlined,
                                      color: Color(0xFF444746),
                                      size: 20,
                                    ),
                                  ),
                                  SizedBox(width: 14),
                                  Text(
                                    'Use another account',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1F1F1F),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ] else ...[
                          TextField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Full Name',
                              hintText: 'e.g. Ananya Singh',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submitCustomAccount(),
                            decoration: InputDecoration(
                              labelText: 'Email or phone',
                              hintText: 'your.name@gmail.com',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    setState(() => _showCustomAccountForm = false),
                                child: const Text('Back'),
                              ),
                              ElevatedButton(
                                onPressed: _submitCustomAccount,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _googleBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                                child: const Text(
                                  'Next',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
