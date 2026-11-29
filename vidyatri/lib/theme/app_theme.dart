import 'package:flutter/material.dart';

class AppColor {
  // Light mode colors (VidyaTri EdTech Design System)
  static const Color lightBackground = Color(0xFFF7F8FF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color primaryNavy = Color(0xFF10213C);
  static const Color primaryPurple = Color(0xFF6C63FF);
  static const Color accentYellow = Color(0xFFFFB21A);
  static const Color lavender = Color(0xFFEDE5FF);
  static const Color lightPurple = Color(0xFFB8B5FF);
  static const Color mint = Color(0xFF4ECDC4);
  static const Color lightText = Color(0xFF172B55);
  static const Color secondaryText = Color(0xFF777986);
  static const Color success = Color(0xFF52B788);
  static const Color error = Color(0xFFFF6B6B);

  // Dark mode colors
  static const Color darkBackground = Color(0xFF171625);
  static const Color darkCard = Color(0xFF242238);
  static const Color darkPurple = Color(0xFF8179FF);
  static const Color darkYellow = Color(0xFFFFD166);
  static const Color darkText = Color(0xFFF5F3FF);

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,

    scaffoldBackgroundColor: lightBackground,

    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryPurple,
      brightness: Brightness.light,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: lightBackground,
      foregroundColor: lightText,
      elevation: 0,
    ),

    cardTheme: CardThemeData(
      color: lightCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: lightCard,
      indicatorColor: primaryPurple.withValues(alpha: 0.15),
    ),

    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontWeight: FontWeight.bold,
        color: lightText,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.bold,
        color: lightText,
      ),
      bodyLarge: TextStyle(
        color: lightText,
      ),
      bodyMedium: TextStyle(
        color: lightText,
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,

    scaffoldBackgroundColor: darkBackground,

    colorScheme: ColorScheme.fromSeed(
      seedColor: darkPurple,
      brightness: Brightness.dark,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor: darkBackground,
      foregroundColor: darkText,
      elevation: 0,
    ),

    cardTheme: CardThemeData(
      color: darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),

    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: darkCard,
      indicatorColor: darkPurple.withValues(alpha: 0.2),
    ),

    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontWeight: FontWeight.bold,
        color: darkText,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.bold,
        color: darkText,
      ),
      bodyLarge: TextStyle(
        color: darkText,
      ),
      bodyMedium: TextStyle(
        color: darkText,
      ),
    ),
  );
}