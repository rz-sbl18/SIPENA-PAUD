import 'package:flutter/material.dart';

class SipenaColors {
  static const Color bg = Color(0xFFF2EFE9);
  static const Color surface = Color(0xFFFCFBF8);
  static const Color primary = Color(0xFF183A2F);
  static const Color primaryDark = Color(0xFF102820);
  static const Color primaryActive = Color(0xFF215242);
  static const Color primaryLight = Color(0xFFEAEFE9);
  static const Color accent = Color(0xFFB85D19);
  static const Color accentLight = Color(0xFFF7EFE6);
  static const Color border = Color(0xFFDCD8CE);
  static const Color text = Color(0xFF161C18);
  static const Color textSecondary = Color(0xFF4E5851);
  static const Color muted = Color(0xFF69736C);
  static const Color success = Color(0xFF166534);
  static const Color successBg = Color(0xFFEAF3EC);
  static const Color error = Color(0xFFB42318);
  static const Color errorBg = Color(0xFFFBECEB);
}

class SipenaTheme {
  static TextStyle headingStyle(
    double size, {
    Color color = SipenaColors.text,
    FontWeight weight = FontWeight.w700,
  }) {
    return TextStyle(
      fontFamily: 'Merriweather',
      fontFamilyFallback: const ['Georgia', 'serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  static TextStyle tabularStyle({
    double size = 13,
    Color color = SipenaColors.text,
    FontWeight weight = FontWeight.w600,
  }) {
    return TextStyle(
      fontFamily: 'Inter',
      fontFamilyFallback: const ['Segoe UI', 'Roboto', 'sans-serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: SipenaColors.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: SipenaColors.primary,
        primary: SipenaColors.primary,
        secondary: SipenaColors.accent,
        surface: SipenaColors.surface,
        error: SipenaColors.error,
      ),
      fontFamily: 'Inter',
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: SipenaColors.surface,
        foregroundColor: SipenaColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: SipenaColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: SipenaColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SipenaColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: SipenaColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: SipenaColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: SipenaColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: SipenaColors.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SipenaColors.primary,
          foregroundColor: SipenaColors.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SipenaColors.text,
          side: const BorderSide(color: SipenaColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
