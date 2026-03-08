import 'package:flutter/material.dart';

class AppTheme {
  static const Color abyss = Color(0xFF08111F);
  static const Color surface = Color(0xFF122236);
  static const Color surfaceAlt = Color(0xFF18314E);
  static const Color gold = Color(0xFFF4C76A);
  static const Color cyan = Color(0xFF79E0FF);
  static const Color danger = Color(0xFFFF8D7A);

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: cyan,
      primary: cyan,
      secondary: gold,
      surface: surface,
      error: danger,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: abyss,
      cardTheme: CardThemeData(
        color: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceAlt,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: cyan, secondary: gold);
    return ThemeData(useMaterial3: true, colorScheme: scheme);
  }
}
