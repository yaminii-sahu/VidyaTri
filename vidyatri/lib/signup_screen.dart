import 'package:flutter/material.dart';
import 'pages/screen4_signup.dart';

class SignupScreen extends StatelessWidget {
  final bool isEmbedded;
  final VoidCallback? onBackPressed;
  final VoidCallback? onAccountCreated;

  const SignupScreen({
    super.key,
    this.isEmbedded = false,
    this.onBackPressed,
    this.onAccountCreated,
  });

  @override
  Widget build(BuildContext context) {
    return Screen4SignupView(
      isEmbedded: isEmbedded,
      onBackPressed: onBackPressed,
      onAccountCreated: onAccountCreated,
    );
  }
}
