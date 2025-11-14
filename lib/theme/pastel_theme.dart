import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PastelAnimeTheme {
  // Pastel Colors
  static const Color lavender = Color(0xFFE6D5F5);
  static const Color skyBlue = Color(0xFF9DD9F3);
  static const Color mintGreen = Color(0xFFB4F4D1);
  static const Color peach = Color(0xFFFFC9D0);
  static const Color hotPink = Color(0xFFFF69B4);
  static const Color midnightBlue = Color(0xFF2C3E50);
  static const Color softPink = Color(0xFFFFB6D9);
  static const Color cream = Color(0xFFFFF8E7);

  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: lavender,
      primaryColor: hotPink,
      colorScheme: const ColorScheme.light(
        primary: hotPink,
        secondary: skyBlue,
        surface: lavender,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        const TextTheme(
          displayLarge: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: midnightBlue,
          ),
          bodyLarge: TextStyle(fontSize: 16, color: midnightBlue),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: hotPink,
          foregroundColor: Colors.white,
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}

final pastelAnimeTheme = PastelAnimeTheme.theme;
