import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Bright Blue Theme
  static const Color primary = Color(0xFF2196F3);
  static const Color primaryVariant = Color(0xFF1565C0);
  static const Color accent = Color(0xFF03DAC6);
  static const Color background = Color(0xFFF5FAFF);
  static const Color surface = Color(0xFFE3F2FD);
  static const Color onBackground = Color(0xFF0D47A1);
  static const Color secondaryText = Color(0xFF546E7A);
  static const Color error = Color(0xFFD32F2F);
  static const Color errorAccent = Color(0xFFFF5252);
}

final ThemeData appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: AppColors.accent,
    surface: AppColors.surface,
    error: AppColors.error,
  ),
  primaryColor: AppColors.primary,
  scaffoldBackgroundColor: AppColors.background,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
);
