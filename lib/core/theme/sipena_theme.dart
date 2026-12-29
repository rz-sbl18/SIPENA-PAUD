import 'package:flutter/material.dart';

class SipenaColors {
  static const Color bg = Color(0xFFFAF7F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceFrosted = Color(0xF2FDFBF7);
  static const Color primary = Color(0xFF2F6F62);
  static const Color primaryDark = Color(0xFF1F4F46);
  static const Color primaryActive = Color(0xFF2B6A5E);
  static const Color primaryLight = Color(0xFFE8F3F0);
  static const Color accent = Color(0xFFD97742);
  static const Color accentLight = Color(0xFFFDF0E7);
  static const Color border = Color(0xFFE6E0D4);
  static const Color text = Color(0xFF1C2522);
  static const Color textSecondary = Color(0xFF4A5853);
  static const Color muted = Color(0xFF6B7873);
  static const Color success = Color(0xFF166534);
  static const Color successBg = Color(0xFFE4F5EC);
  static const Color warning = Color(0xFF854D0E);
  static const Color warningBg = Color(0xFFFEF6DC);
  static const Color error = Color(0xFFB42318);
  static const Color errorBg = Color(0xFFFDECE8);

  static const LinearGradient botanicalGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primaryActive],
  );

  static const List<BoxShadow> softShadow = [
    BoxShadow(
      color: Color(0x0D1C2522),
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
  ];
}

class SipenaTheme {
  static TextStyle headingStyle(
    double size, {
    Color color = SipenaColors.text,
    FontWeight weight = FontWeight.w700,
  }) {
    return TextStyle(
      fontFamily: 'Nunito Sans',
      fontFamilyFallback: const ['Inter', 'Segoe UI', 'sans-serif'],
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
          borderRadius: BorderRadius.circular(20),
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
        fillColor: SipenaColors.bg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SipenaColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SipenaColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: SipenaColors.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SipenaColors.primary,
          foregroundColor: SipenaColors.surface,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SipenaColors.text,
          side: const BorderSide(color: SipenaColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
