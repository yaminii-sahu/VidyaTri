import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../services/app_data.dart';
import '../widgets/google_logo.dart';

/// Production Google OAuth 2.0 Sign-In Page using official google_sign_in plugin
/// and FastAPI backend ID token verification (/api/v1/auth/google).
class GoogleSignInPage extends StatefulWidget {
  const GoogleSignInPage({super.key});

  @override
  State<GoogleSignInPage> createState() => _GoogleSignInPageState();
}

class _GoogleSignInPageState extends State<GoogleSignInPage> {
  static const String _webClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );
  static const String _serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  static const Color _navy = Color(0xFF10213C);
  static const Color _googleBlue = Color(0xFF1A73E8);
  static const Color _yellow = Color(0xFFFFB21A);

  bool _isSigningIn = false;
  String? _errorMessage;
  GoogleSignInAccount? _currentGoogleUser;

  late final GoogleSignIn _googleSignIn;

  @override
  void initState() {
    super.initState();
    _googleSignIn = GoogleSignIn(
      scopes: const ['email', 'profile', 'openid'],
      clientId: kIsWeb && _webClientId.isNotEmpty ? _webClientId : null,
      serverClientId:
          !kIsWeb && _serverClientId.isNotEmpty ? _serverClientId : null,
    );
    _currentGoogleUser = _googleSignIn.currentUser;
  }

  Future<void> _signInWithGoogle({bool switchAccount = false}) async {
    setState(() {
      _isSigningIn = true;
      _errorMessage = null;
    });

    try {
      if (switchAccount) {
        await _googleSignIn.signOut();
      }

      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) {
        // User cancelled the Google sign-in dialog
        if (!mounted) return;
        setState(() {
          _isSigningIn = false;
          _errorMessage = 'Google sign-in was cancelled.';
        });
        return;
      }

      setState(() {
        _currentGoogleUser = account;
      });

      final GoogleSignInAuthentication auth = await account.authentication;
      final String? idToken = auth.idToken;

      if (idToken == null || idToken.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isSigningIn = false;
          _errorMessage =
              'Google did not return an ID token. Ensure GOOGLE_WEB_CLIENT_ID / GOOGLE_SERVER_CLIENT_ID and OAuth consent screen are configured.';
        });
        return;
      }

      // Verify Google ID token on VidyaTri FastAPI backend
      final result = await ApiService.googleLogin(
        idToken: idToken,
        studentClass: AppData.student.studentClass,
        medium: AppData.student.medium,
      );

      if (!mounted) return;

      if (result['success'] != true) {
        setState(() {
          _isSigningIn = false;
          _errorMessage =
              result['error'] as String? ?? 'Backend Google verification failed.';
        });
        return;
      }

      final data = result['data'] as Map<String, dynamic>;
      AppData.updateStudent(
        name: (data['full_name'] as String?) ?? account.displayName ?? 'Student',
        email: account.email,
        studentClass: data['student_class'] as int?,
        medium: data['medium'] as String?,
      );
      await AppData.completeOnboarding();
      await AppData.setLoggedIn(true);

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainNavigation()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSigningIn = false;
        _errorMessage =
            'Google Sign-In error: $e\n\nVerify Google Cloud OAuth Client IDs are configured for this platform.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FF),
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
                border: Border.all(color: const Color(0xFFD9DCE8)),
                boxShadow: [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      GoogleLogoIcon(size: 24),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Google OAuth 2.0 Sign-In',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF172B55),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  const Text(
                    'Sign in to VidyaTri',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Authenticate securely with your Google account. Your ID token is verified by the VidyaTri backend.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Color(0xFF777986),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 22),

                  if (_currentGoogleUser != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F8FF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFD9DCE8)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: _googleBlue.withValues(alpha: 0.14),
                            child: Text(
                              (_currentGoogleUser!.displayName ??
                                      _currentGoogleUser!.email)[0]
                                  .toUpperCase(),
                              style: const TextStyle(
                                color: _googleBlue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _currentGoogleUser!.displayName ?? 'Google User',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: _navy,
                                  ),
                                ),
                                Text(
                                  _currentGoogleUser!.email,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF777986),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (_errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.redAccent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  if (_isSigningIn)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(color: _yellow),
                            SizedBox(height: 12),
                            Text(
                              'Verifying Google account...',
                              style: TextStyle(
                                color: _navy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => _signInWithGoogle(switchAccount: false),
                        icon: const GoogleLogoIcon(size: 20),
                        label: const Text(
                          'Continue with Google',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _navy,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _yellow,
                          foregroundColor: _navy,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => _signInWithGoogle(switchAccount: true),
                      icon: const Icon(Icons.switch_account_outlined, size: 18),
                      label: const Text('Switch Google Account'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _navy,
                        side: const BorderSide(color: Color(0xFFD9DCE8)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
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
