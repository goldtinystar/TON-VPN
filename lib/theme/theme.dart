// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0098EA);
  static const Color secondary = Color(0xFF000000);
  static const Color secondary1 = Color(0xFF777777);
  static const Color surface = Color(0xFF1F2937);
  static const Color error = Color(0xFFF03738);
  static const Color white = Colors.white;
}

class AppTheme {
  static ThemeData darkTheme = ThemeData(
    // useMaterial3: false,
    fontFamily: 'Sora',
    brightness: Brightness.dark,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: const Color(0xFFF5F5F5),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF5F5F5),
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.white),
      titleTextStyle: TextStyle(color: AppColors.white, fontSize: 20),
    ),

    textTheme: const TextTheme(
      displayLarge: TextStyle(color: AppColors.secondary),
      displayMedium: TextStyle(color: AppColors.secondary),
      displaySmall: TextStyle(color: AppColors.secondary),
      headlineLarge: TextStyle(color: AppColors.secondary),
      headlineMedium: TextStyle(color: AppColors.secondary),
      headlineSmall: TextStyle(color: AppColors.secondary),
      titleLarge: TextStyle(color: AppColors.secondary),
      titleMedium: TextStyle(color: AppColors.secondary),
      titleSmall: TextStyle(color: AppColors.secondary),
      bodyLarge: TextStyle(color: AppColors.secondary1),
      bodyMedium: TextStyle(color: AppColors.secondary1),
      bodySmall: TextStyle(color: AppColors.secondary1),
    ),

    cardTheme: CardThemeData(color: AppColors.surface, elevation: 0),
    iconTheme: const IconThemeData(color: AppColors.white),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
    ),

    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      tertiary: AppColors.secondary1,
      error: AppColors.error,
      surface: AppColors.surface,
    ),
  );
}
