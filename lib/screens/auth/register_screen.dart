import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hire_iq/services/auth_service.dart';
import 'package:hire_iq/widgets/app_footer_credit.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const String logo = "assets/icons/logo.svg";
  static const String googleLogo = "assets/icons/google_logo.svg";
  final _authService = AuthService();
  bool _isLoading = false;
  bool _isGoogleLoading = false; // Added for Google sign-in loading state

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleGoogleSignIn() async {
    setState(() {
      _isGoogleLoading = true;
    });
    final result = await _authService.signInWithGoogle();
    if (result != null) {
      context.go("/analysis");
    }
    setState(() {
      _isGoogleLoading = false;
    });
  }

  void _handleRegister() async {
    // Made async to await the service call
    setState(() {
      _isLoading = true;
    });
    if (_formKey.currentState!.validate()) {
      await _authService.registerWithEmailPassword(
        // Await the service call
        _emailController.text,
        _passwordController.text,
        _nameController.text,
      );
      context.go("/login");
    }
    setState(() {
      _isLoading = false;
    });
  }

  void _handleBackToLogin() {
    context.go("/login");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(
              child: Column(
                spacing: 24,
                children: [
                  SizedBox(height: 32),
                  Column(
                    children: [
                      SvgPicture.asset(logo, width: 128, height: 128),
                      Column(
                        children: [
                          Text(
                            "Analyzix",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          Text(
                            "Create your account, and start analyzing your resume",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              // fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Form(
                    key: _formKey,
                    child: Column(
                      spacing: 24,
                      children: [
                        // Name Input
                        Column(
                          spacing: 2,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Name",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextFormField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                hintText: "Enter your full name",
                                prefixIcon: Icon(Iconsax.user, size: 20),
                              ),
                              validator: (value) =>
                                  (value == null || value.isEmpty)
                                  ? "Name cannot be empty"
                                  : null,
                            ),
                          ],
                        ),

                        // Email Input
                        Column(
                          spacing: 2,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Email",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextFormField(
                              controller: _emailController,
                              decoration: InputDecoration(
                                hintText: "Enter your email",
                                prefixIcon: Icon(Iconsax.send_2, size: 20),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty)
                                  return "Email cannot be empty";
                                final emailRegex = RegExp(
                                  r'^.+@[a-zA-Z_]+?\.[a-zA-Z]{2,3}$',
                                );
                                return emailRegex.hasMatch(value)
                                    ? null
                                    : 'Invalid email format';
                              },
                            ),
                          ],
                        ),

                        // Password Input
                        Column(
                          spacing: 2,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Password",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: InputDecoration(
                                hintText: "Enter your password",
                                prefixIcon: Icon(Iconsax.key, size: 20),
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? "Password cannot be empty"
                                  : null,
                            ),
                          ],
                        ),

                        // Confirm Password Input
                        Column(
                          spacing: 2,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Confirm Password",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: true,
                              decoration: InputDecoration(
                                hintText: "Re-enter your password",
                                prefixIcon: Icon(Iconsax.key, size: 20),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return "Confirm password cannot be empty";
                                }
                                if (value != _passwordController.text) {
                                  return "Passwords do not match";
                                }
                                return null;
                              },
                            ),
                          ],
                        ),

                        SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton(
                            onPressed: _isLoading ? null : _handleRegister,
                            // Disable when loading
                            child:
                                _isLoading // Show loading indicator when loading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text("Register"),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    spacing: 12,
                    children: [
                      Text("Or continue with", style: TextStyle(fontSize: 16)),
                      SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _isGoogleLoading
                              ? null
                              : _handleGoogleSignIn,
                          style: ButtonStyle(
                            side: MaterialStatePropertyAll(
                              BorderSide(color: Colors.black.withOpacity(0.2)),
                            ),
                            shape: MaterialStatePropertyAll(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          child: _isGoogleLoading
                              ? const CircularProgressIndicator()
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(
                                      googleLogo,
                                      width: 24,
                                      height: 24,
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      "Google",
                                      style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black.withOpacity(0.6),
                      ),
                      children: <TextSpan>[
                        const TextSpan(text: "Already have an account? "),
                        TextSpan(
                          text: 'Login',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            decorationColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = _handleBackToLogin,
                        ),
                      ],
                    ),
                  ),
                  AppFooterCredit(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
