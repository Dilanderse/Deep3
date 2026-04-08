import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF121212);
  static const Color primary = Color(0xFFFFFFFF);
  static const Color secondary = Color(0xFF8E8E93);
  static const Color accent = Color(0xFFFFCC00); // Yellow logic
  static const Color success = Color(0xFF34C759); // Green logic
  static const Color homeBackground = Color(0xFFF7F8FC);
  static const Color homeSurface = Color(0xFFFFFFFF);
  static const Color homePrimaryText = Color(0xFF2E3342);
  static const Color homeSecondaryText = Color(0xFF8D93A6);
  static const Color homeBorder = Color(0xFFE4E8F1);
  static const Color homeAccent = Color(0xFF1E5FE0);
  static const Color homeAccentSoft = Color(0xFFEAF1FF);
  static const Color homeWaitingSoft = Color(0xFFF1F3F7);
  static const Color homeCompletedSoft = Color(0xFFF0EDFA);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      textTheme: GoogleFonts.outfitTextTheme(
        const TextTheme(
          displayLarge: TextStyle(
            color: primary,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
          bodyLarge: TextStyle(
            color: primary,
            fontSize: 18,
          ),
          bodyMedium: TextStyle(
            color: secondary,
            fontSize: 16,
          ),
        ),
      ),
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
      ),
    );
  }
}
