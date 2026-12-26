import 'package:flutter/material.dart';

/// Same palette as the web POS (src/app/globals.css).
abstract final class AppColors {
  static const navy = Color(0xFF13274F);
  static const accent = Color(0xFF1C3363);
  static const background = Color(0xFFF5F7FB);
  static const foreground = Color(0xFF111827);
  static const mutedForeground = Color(0xFF5B6475);
  static const secondary = Color(0xFFE8EEF8);
  static const border = Color(0xFFD5DBE5);
  static const danger = Color(0xFFC8102E);
}

const headingFont = 'Nunito';

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.navy).copyWith(
    primary: AppColors.navy,
    onPrimary: Colors.white,
    secondaryContainer: AppColors.secondary,
    onSecondaryContainer: AppColors.navy,
    surface: Colors.white,
    onSurface: AppColors.foreground,
    onSurfaceVariant: AppColors.mutedForeground,
    outline: AppColors.border,
    error: AppColors.danger,
  );
  final radius = BorderRadius.circular(12);
  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      hintStyle: const TextStyle(color: Color(0xFF8A93A3)),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.navy, 2),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
