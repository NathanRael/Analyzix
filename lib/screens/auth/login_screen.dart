import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String logo = "assets/icons/logo.svg";
  static const String googleLogo = "assets/icons/google_logo.svg";

  void _handleForgotPassword() {}


  void _handleLogin() {
    context.go("/analysis");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
            child: Column(
              spacing: 48,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    SvgPicture.asset(logo, width: 128, height: 128),
                    Text(
                      "HireIQ",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                Column(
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
                        TextField(
                          decoration: InputDecoration(
                            hintText: "Enter your email",
                            prefixIcon: Icon(Iconsax.send_2, size: 20),
                          ),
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
                        TextField(
                          decoration: InputDecoration(
                            hintText: "Enter your password",
                            prefixIcon: Icon(Iconsax.key, size: 20),
                          ),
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
                                decorationColor: Colors.black.withOpacity(0.5),
                                decorationThickness: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  spacing: 12,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed: _handleLogin,
                        child: Text("Login"),
                      ),
                    ),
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
                        onPressed: () {},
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
                            SvgPicture.asset(googleLogo, width: 24, height: 24),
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
                    // Base style applied to the whole text block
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
                          decorationColor: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                    recognizer: TapGestureRecognizer()..onTap = () {
                      context.go("/register");
                    }
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
