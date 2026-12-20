import 'package:flutter/material.dart';

class AppColors {
  // Pista green theme
  static const Color blue = Color(0xFF689653); // Primary sage green
  static const Color teal = Color(0xFF426D3B); // Deep green accent
  static const Color bg = Color(0xFFEFF7E8); // Soft mint background
  static const Color text = Color(0xFF284735); // Dark green text
  static const Color muted = Color(0xFF526A55); // Secondary text
  static const Color border = Color(0xFFD5E4CE); // Soft green border

  static const Color pista = Color(0xFFD9EDC8);
  static const Color white = Color(0xFFFFFFFF);

  // Semantic color aliases
  static const Color primaryGreen = blue;
  static const Color deepGreen = teal;
}

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.blue,
    primary: AppColors.blue,
    secondary: AppColors.teal,
    surface: AppColors.white,
  ),
  scaffoldBackgroundColor: AppColors.bg,
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.bg,
    foregroundColor: AppColors.text,
    elevation: 0,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.blue,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(56),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.white,
    labelStyle: const TextStyle(color: AppColors.muted),
    hintStyle: const TextStyle(color: AppColors.muted),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.blue, width: 2),
    ),
  ),
);
