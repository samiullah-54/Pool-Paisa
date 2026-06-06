import 'package:flutter/material.dart';

class AppTheme {
  static const Color _lightPrimary = Color(0xFF004532);
  static const Color _lightOnPrimary = Color(0xFFffffff);
  static const Color _lightPrimaryContainer = Color(0xFF065f46);
  static const Color _lightOnPrimaryContainer = Color(0xFF8bd6b7);
  static const Color _lightSurface = Color(0xFFf7faf6);
  static const Color _lightOnSurface = Color(0xFF181c1a);
  static const Color _lightSurfaceVariant = Color(0xFFe0e3df);
  static const Color _lightOnSurfaceVariant = Color(0xFF3f4944);
  static const Color _lightOutline = Color(0xFF6f7973);
  static const Color _lightError = Color(0xFFba1a1a);

  static const Color _darkPrimary = Color(0xFFa6f2d1);
  static const Color _darkOnPrimary = Color(0xFF002116);
  static const Color _darkPrimaryContainer = Color(0xFF004532);
  static const Color _darkOnPrimaryContainer = Color(0xFF8bd6b7);
  static const Color _darkSurface = Color(0xFF181c1a);
  static const Color _darkOnSurface = Color(0xFFe0e3df);
  static const Color _darkSurfaceVariant = Color(0xFF3f4944);
  static const Color _darkOnSurfaceVariant = Color(0xFFbec9c2);
  static const Color _darkOutline = Color(0xFF8a938c);
  static const Color _darkError = Color(0xFFffb4ab);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: _lightPrimary,
        onPrimary: _lightOnPrimary,
        primaryContainer: _lightPrimaryContainer,
        onPrimaryContainer: _lightOnPrimaryContainer,
        surface: _lightSurface,
        onSurface: _lightOnSurface,
        surfaceContainerHighest: _lightSurfaceVariant,
        onSurfaceVariant: _lightOnSurfaceVariant,
        outline: _lightOutline,
        error: _lightError,
      ),
      scaffoldBackgroundColor: _lightSurface,
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: _lightSurface,
        foregroundColor: _lightOnSurface,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: _lightSurface,
        selectedItemColor: _lightPrimary,
        unselectedItemColor: _lightOnSurfaceVariant,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: _darkPrimary,
        onPrimary: _darkOnPrimary,
        primaryContainer: _darkPrimaryContainer,
        onPrimaryContainer: _darkOnPrimaryContainer,
        surface: _darkSurface,
        onSurface: _darkOnSurface,
        surfaceContainerHighest: _darkSurfaceVariant,
        onSurfaceVariant: _darkOnSurfaceVariant,
        outline: _darkOutline,
        error: _darkError,
      ),
      scaffoldBackgroundColor: _darkSurface,
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: _darkSurface,
        foregroundColor: _darkOnSurface,
        elevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: _darkSurface,
        selectedItemColor: _darkPrimary,
        unselectedItemColor: _darkOnSurfaceVariant,
      ),
    );
  }
}
