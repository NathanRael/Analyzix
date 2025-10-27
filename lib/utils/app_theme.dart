import 'dart:ui';

import 'package:flutter/material.dart'
    show ThemeData, ColorScheme, InputDecorationTheme, Colors, EdgeInsets, BorderRadius, BorderSide, OutlineInputBorder, ButtonStyle, WidgetStatePropertyAll, RoundedRectangleBorder, FilledButtonThemeData, PageTransitionsTheme, TargetPlatform;
import 'package:flutter/src/painting/text_style.dart';
import 'package:go_transitions/go_transitions.dart';

class AppTheme {
  final ThemeData themeData = ThemeData(
    // 1. Use the color to create a ColorScheme from a seed color.
    // This is the recommended way for Material 3.
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      secondary: AppColors.secondary,
      primary: AppColors.primary
    ),

    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: GoTransitions.fadeUpwards,
        TargetPlatform.iOS: GoTransitions.cupertino,
        TargetPlatform.macOS: GoTransitions.cupertino,
      },
    ),

    // 2. You can still set individual properties if needed:
    // This ensures your primary color is used for the AppBar background
    // and other primary widgets when not using Material 3 defaults.
    primaryColor: AppColors.primary,

    // Optional: Set text and font styles
    fontFamily: "PlusJakartaSans",
    useMaterial3: true,
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        foregroundColor: WidgetStatePropertyAll(Colors.white),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        backgroundColor: WidgetStatePropertyAll(AppColors.primary)
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.2),
      contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: Colors.black45.withOpacity(0.1),
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}

class AppColors {
  static const Color primary = Color.fromRGBO(31, 197, 182, 1);
  static const Color secondary = Color.fromRGBO(122, 94, 185, 1);
}
