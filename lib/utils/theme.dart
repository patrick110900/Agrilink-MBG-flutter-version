import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const Color primary = Color(0xFF1A7A4A);
  static const Color primaryDark = Color(0xFF0F5C35);
  static const Color primaryLight = Color(0xFF4ADE80);
  static const Color accent = Color(0xFFF59E0B);
  static const Color dark = Color(0xFF0F1F0F);
  static const Color bgLight = Color(0xFFF0F7F0);
  static const Color bgCard = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF0F1F0F);
  static const Color textMid = Color(0xFF4B5563);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color borderColor = Color(0xFFE2F0E2);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0EA5E9);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1A7A4A), Color(0xFF0F5C35)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0F1F0F), Color(0xFF1A3A1A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Extra bottom padding to avoid overflow by navbar
  static const double bottomNavHeight = 80.0;

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: bgLight,
        textTheme: GoogleFonts.dmSansTextTheme().copyWith(
          displayLarge: GoogleFonts.syne(fontWeight: FontWeight.w800, color: textDark),
          displayMedium: GoogleFonts.syne(fontWeight: FontWeight.w800, color: textDark),
          headlineLarge: GoogleFonts.syne(fontWeight: FontWeight.w700, color: textDark),
          headlineMedium: GoogleFonts.syne(fontWeight: FontWeight.w700, color: textDark),
          titleLarge: GoogleFonts.syne(fontWeight: FontWeight.w700, color: textDark),
          titleMedium: GoogleFonts.syne(fontWeight: FontWeight.w600, color: textDark),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: dark,
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: GoogleFonts.syne(
            fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white),
        ),
        cardTheme: CardTheme(
          color: bgCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: borderColor, width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FDF8),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD1FAE5), width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD1FAE5), width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 2),
          ),
          labelStyle: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 13, color: textMid),
          hintStyle: GoogleFonts.dmSans(fontSize: 14, color: textLight),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: primary,
          unselectedItemColor: Color(0xFF9CA3AF),
          elevation: 8,
          type: BottomNavigationBarType.fixed,
        ),
      );
}
