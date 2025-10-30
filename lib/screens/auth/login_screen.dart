import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart' show Fluttertoast, Toast, ToastGravity;
import 'package:go_router/go_router.dart';
import 'package:hire_iq/services/auth_service.dart';
import 'package:hire_iq/utils/app_theme.dart';
import 'package:hire_iq/widgets/app_footer_credit.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../services/connection_service.dart' show ConnectionService;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String logo = "assets/icons/logo.svg";
  static const String googleLogo = "assets/icons/google_logo.svg";
  final _authService = AuthService();
  final _connectionService = ConnectionService();

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;


  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleForgotPassword() {}


  void _handleGoogleSignIn() async {
    final result = await _authService.signInWithGoogle();
    if (result != null) {
      context.go("/analysis");
    }
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final hasConnection = await _connectionService.hasInternetConnection();

      if (!hasConnection) {
        Fluttertoast.showToast(
          msg: "No internet connection. Please check your network.",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final result = await _authService.signInWithEmailPassword(
          _emailController.text,
          _passwordController.text,
        );

        if (result != null && mounted) {
          context.go("/analysis");
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
        Fluttertoast.showToast(
          msg: e.toString(),
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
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
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          Text(
                            "Where resumes meet the right jobs",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              fontStyle: FontStyle.italic,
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
                              enabled: !_isLoading,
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
                              enabled: !_isLoading,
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
                            SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onDoubleTap: _handleForgotPassword,
                                child: Text(
                                  "Forgot password",
                                  style: TextStyle(
                                    fontSize: 15,
                                    decoration: TextDecoration.underline,
                                    decorationColor: Colors.black.withOpacity(
                                      0.5,
                                    ),
                                    decorationThickness: 2,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: FilledButton(
                                onPressed: _isLoading ? null : _handleLogin,
                                child: _isLoading
                                    ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                    : Text("Login"),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    spacing: 12,
                    children: [
                      Text(
                        "Or continue with",
                        style: TextStyle(
                          fontSize: 16,
                          // fontWeight: FontWeight.w500
                        ),
                      ),
                      SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : _handleGoogleSignIn,
                          style: ButtonStyle(
                            side: WidgetStatePropertyAll(
                              BorderSide(
                                color: Colors.black.withOpacity(0.2),
                                // Apply your desired color here
                              ),
                            ),
                            shape: WidgetStatePropertyAll(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          child: Row(
                            spacing: 12,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                googleLogo,
                                width: 24,
                                height: 24,
                              ),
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
                        const TextSpan(text: "Don't have an account ? "),
                        TextSpan(
                          text: 'Create one',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                            decorationColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              if (!_isLoading) {
                                context.go("/register");
                              }
                            },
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
