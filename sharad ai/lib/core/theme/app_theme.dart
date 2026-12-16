import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class AppTheme {
  static ThemeData darkTheme() {
    const colorScheme = ColorScheme.dark(
      primary: AppConstants.geminiBlue,
      onPrimary: Color(0xFF062E6F),
      secondary: AppConstants.saffronGold,
      onSecondary: Color(0xFF2B1700),
      tertiary: AppConstants.geminiPurple,
      surface: AppConstants.geminiDarkSurface,
      onSurface: Color(0xFFE3E3E3),
      surfaceContainerHighest: AppConstants.geminiDarkCard,
      outline: Color(0xFF444746),
      error: Color(0xFFF2B8B5),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppConstants.geminiDarkBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppConstants.geminiDarkBg,
        foregroundColor: Color(0xFFE3E3E3),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppConstants.geminiDarkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF2D2F31)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppConstants.geminiDarkSurface,
        indicatorColor: AppConstants.geminiBlue.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppConstants.geminiBlue : const Color(0xFF9AA0A6),
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppConstants.geminiDarkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Color(0xFF3C4043)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Color(0xFF3C4043)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppConstants.geminiBlue, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData lightTheme() {
    const colorScheme = ColorScheme.light(
      primary: Color(0xFF1A73E8),
      onPrimary: Colors.white,
      secondary: AppConstants.deepSaffron,
      onSecondary: Colors.white,
      tertiary: Color(0xFF7B1FA2),
      surface: Colors.white,
      onSurface: Color(0xFF1F1F1F),
      surfaceContainerHighest: Color(0xFFF0F4F9),
      outline: Color(0xFFDADCE0),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF8F9FA),
        foregroundColor: Color(0xFF1F1F1F),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE3E7ED)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF1A73E8).withValues(alpha: 0.14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: Color(0xFFDADCE0)),
        ),
      ),
    );
  }
}
