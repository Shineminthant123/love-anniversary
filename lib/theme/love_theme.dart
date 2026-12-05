import 'package:flutter/material.dart';

enum LovePalette {
  rose('Rose Pink', Color(0xFFFF5C8A), Color(0xFFFFE4EC), Color(0xFFFFF5F8), Color(0xFF591D35)),
  peach('Peach Blossom', Color(0xFFFF7B54), Color(0xFFFFE8DF), Color(0xFFFFF8F5), Color(0xFF5A2616)),
  lavender('Lavender Dream', Color(0xFF9B6BFF), Color(0xFFEDE4FF), Color(0xFFF9F6FF), Color(0xFF331B63));

  final String label;
  final Color primary;
  final Color softSurface;
  final Color background;
  final Color deepText;

  const LovePalette(
    this.label,
    this.primary,
    this.softSurface,
    this.background,
    this.deepText,
  );
}

class LoveTheme {
  static ThemeData buildTheme(LovePalette palette) {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.primary,
        primary: palette.primary,
        surface: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: palette.deepText,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: palette.deepText),
      ),
    );
  }
}
