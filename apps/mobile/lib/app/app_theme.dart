import 'package:flutter/material.dart';

abstract final class CovenantColors {
  static const ivory = Color(0xFFFFF9F0);
  static const surface = Color(0xFFFFFDF9);
  static const burgundy = Color(0xFF790D2B);
  static const burgundyDark = Color(0xFF57091F);
  static const gold = Color(0xFFC99A45);
  static const ink = Color(0xFF30252A);
  static const muted = Color(0xFF806F70);
  static const border = Color(0xFFE9DCCB);
  static const blush = Color(0xFFF7E9E5);
}

abstract final class CovenantTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: CovenantColors.burgundy,
      brightness: Brightness.light,
      primary: CovenantColors.burgundy,
      secondary: CovenantColors.gold,
      surface: CovenantColors.surface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: CovenantColors.ivory,
      fontFamily: 'Georgia',
      appBarTheme: const AppBarTheme(
        backgroundColor: CovenantColors.ivory,
        foregroundColor: CovenantColors.ink,
        centerTitle: true,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CovenantColors.surface,
        hintStyle: const TextStyle(color: CovenantColors.muted, fontFamily: 'Arial'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: CovenantColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: CovenantColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: CovenantColors.burgundy, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CovenantColors.burgundy,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
          textStyle: const TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.w700),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: CovenantColors.burgundyDark, fontSize: 32, fontWeight: FontWeight.w700),
        headlineMedium: TextStyle(color: CovenantColors.burgundyDark, fontSize: 26, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(color: CovenantColors.burgundyDark, fontSize: 20, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: CovenantColors.ink, fontSize: 16, fontFamily: 'Arial'),
        bodyMedium: TextStyle(color: CovenantColors.muted, fontSize: 14, fontFamily: 'Arial'),
      ),
    );
  }
}
