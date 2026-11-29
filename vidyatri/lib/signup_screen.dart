import 'package:flutter/material.dart';
import 'pages/otp_page.dart';
import 'services/app_data.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool agreeToTerms = false;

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
    return RegExp(
      r'^[\w\.-]+@[\w\.-]+\.\w+$',
    ).hasMatch(value);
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
      _showMessage('Please enter your name');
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

    if (!agreeToTerms) {
      _showMessage(
        'Please agree to the Terms & Conditions',
      );
      return;
    }

    await AppData.registerUser(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
    final otp = AppData.generateOtp();
    if (!mounted) return;
    _showMessage('Account created! Offline OTP: $otp');
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const OtpPage(),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: const Color(0xFFF8F9FF),


      appBar: AppBar(
        backgroundColor:const Color(0xFFF8F9FF),
            
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: Colors.blueGrey,
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            28,
            5,
            28,
            28,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,
            children: [
              // Logo
              Center(
                child: Container(
                  width: 78,
                  height: 78,
                  padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                      color: const Color(0xFF0F1E35),
                      borderRadius: BorderRadius.circular(24),
                  ),
                  child: Image.asset(
                    'icon.png',
                      width: 140,
                      height: 140,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'Create your account',
              textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF0F1E35),
                  ),
                ),

              const SizedBox(height: 6),

              Text(
                'Start your learning journey with VidyaTri 🚀',
                textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xfff6ae1c),
                  ),
                ),

              const SizedBox(height: 28),

              // Name
              TextField(
                controller: nameController,
                style: const TextStyle(
                  color:Colors.black,
                ),
                textCapitalization:
                    TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  hintText: 'Enter your name',
                  prefixIcon: const Icon(
                    Icons.person_outline,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Email
              TextField(
                controller: emailController,
                style: const TextStyle(
                  color:Colors.black,
                ),
                keyboardType:
                    TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'Enter your email',
                  prefixIcon: const Icon(
                    Icons.email_outlined,
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Phone
              TextField(
                controller: phoneController,
                style: const TextStyle(
                  color:Colors.black,
                ),
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  hintText: '10-digit phone number',
                  prefixIcon: const Icon(
                    Icons.phone_outlined,
                  ),
                  counterText: '',
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Password
              TextField(
                
                controller: passwordController,
                style: const TextStyle(
                  color:Colors.black,
                ),
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Minimum 8 characters',
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        obscurePassword =
                            !obscurePassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Confirm password
              TextField(
                controller:
                    confirmPasswordController,
                    style: const TextStyle(
                  color:Colors.black,
                ),
                obscureText: obscureConfirmPassword,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  hintText: 'Re-enter your password',
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        obscureConfirmPassword =
                            !obscureConfirmPassword;
                      });
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Terms
              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: agreeToTerms,
                    onChanged: (value) {
                      setState(() {
                        agreeToTerms =
                            value ?? false;
                      });
                    },
                  ),

                  Expanded(
                    child: Text(
                      'I agree to the Terms & Conditions '
                      'and Privacy Policy.',
                      
                      style: TextStyle(
                    fontSize: 15,
                    color:  Colors.blueGrey,
                      )
                          
            
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Create account
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: createAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFFF6AE1C),
                    foregroundColor:
                        const Color(0xFF172A65),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Login
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account?',
                    style: TextStyle(
                    fontSize: 15,
                    color:  Colors.blueGrey,
                    )
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}