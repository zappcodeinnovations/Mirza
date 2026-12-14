import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  /// ===================================================
  /// DEMAND AI COLOR PALETTE (WEB + MOBILE UNIFIED)
  /// ===================================================

  // Brand & Primary
  static const Color deepNavy = Color(0xFF0B1B32);
  static const Color navyEnd = Color(0xFF133A7C);
  static const Color primaryBlue = Color(0xFF1D63ED);
  static const Color primaryBlueDark = Color(0xFF154EC1);
  static const Color electricBlue = Color(0xFF2563EB);

  // Backgrounds & Surfaces
  static const Color scaffoldBg = Color(0xFFF5F7FA);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color subtleSurface = Color(0xFFF1F5F9);
  static const Color borderColor = Color(0xFFE2E8F0);

  // Typography
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  // Semantic & AI Accents
  static const Color aiPurple = Color(0xFF7C3AED);
  static const Color successGreen = Color(0xFF16A34A);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFDC2626);

  // Soft Tints (KPI cards, badges, highlights)
  static const Color softBlueBg = Color(0xFFEFF6FF);
  static const Color softPurpleBg = Color(0xFFF5F3FF);
  static const Color softGreenBg = Color(0xFFECFDF5);
  static const Color softOrangeBg = Color(0xFFFFF7ED);
  static const Color softRedBg = Color(0xFFFEF2F2);

  /// ===================================================
  /// LEGACY ALIASES (KEEPING EXISTING SCREENS COMPATIBLE)
  /// ===================================================
  static const Color darkBg = scaffoldBg;
  static const Color darkSurface = cardSurface;
  static const Color darkAccent = borderColor;
  static const Color neonPurple = aiPurple;
  static const Color neonPink = errorRed;
  static const Color neonOrange = warningOrange;
  static const Color neonBlue = primaryBlueDark;
  static const Color neonGreen = primaryBlue;

  /// ===================================================
  /// GRADIENTS
  /// ===================================================
  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFF0B4CE6), Color(0xFF1D63ED), Color(0xFF5B3CE8)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryBlue, primaryBlueDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleBlueGradient = LinearGradient(
    colors: [primaryBlue, aiPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangePinkGradient = LinearGradient(
    colors: [warningOrange, errorRed],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient authBackdropGradient = LinearGradient(
    colors: [Color(0xFFEEF4FF), Color(0xFFF6F5FF), Color(0xFFFFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.45, 1.0],
  );

  /// ===================================================
  /// ELEVATION & SURFACE HELPERS
  /// ===================================================
  static List<BoxShadow> get cardShadow => const [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  static List<BoxShadow> get elevatedShadow => const [
    BoxShadow(
      color: Color(0x120F172A),
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];

  static BoxDecoration cardDecoration({
    double radius = 20,
    Color? color,
    Color? border,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      color: color ?? cardSurface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border ?? borderColor, width: 1),
      boxShadow: boxShadow ?? cardShadow,
    );
  }

  /// ===================================================
  /// TEXT THEME
  /// ===================================================
  static TextTheme _buildTextTheme(TextTheme base) {
    return base.copyWith(
      displayLarge: GoogleFonts.inter(
        color: textPrimary,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
      ),
      headlineMedium: GoogleFonts.inter(
        color: textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: GoogleFonts.inter(
        color: textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.inter(
        color: textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.inter(
        color: textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),
      labelLarge: GoogleFonts.inter(
        color: textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  /// ===================================================
  /// DEMAND AI LIGHT THEME
  /// ===================================================
  static ThemeData get lightTheme {
    final base = ThemeData.light(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: scaffoldBg,
      cardColor: cardSurface,
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        secondary: aiPurple,
        surface: cardSurface,
        error: errorRed,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimary,
      ),
      dividerColor: borderColor,
      textTheme: _buildTextTheme(base.textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        shadowColor: const Color(0x0F0F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: borderColor, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderColor),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorRed),
        ),
        hintStyle: GoogleFonts.inter(
          color: textMuted,
          fontSize: 14,
        ),
        labelStyle: GoogleFonts.inter(
          color: textSecondary,
          fontSize: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryBlue,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }

  /// Alias so existing callers of AppTheme.darkTheme get the new light theme.
  static ThemeData get darkTheme => lightTheme;
}
