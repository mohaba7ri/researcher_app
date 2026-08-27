import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const background = Color(0xFFF7F7F5);
  static const ink = Color(0xFF111111);
  static const muted = Color(0xFF6E6E73);
  static const line = Color(0xFFD9D9D6);
  static const accent = Color(0xFF155EEF);

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.light,
      surface: background,
    ),
    scaffoldBackgroundColor: background,
    fontFamily: 'Arial',
    dividerColor: line,
    splashFactory: NoSplash.splashFactory,
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        color: ink,
        fontSize: 34,
        height: 1.2,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: TextStyle(
        color: ink,
        fontSize: 22,
        height: 1.35,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: ink,
        fontSize: 17,
        height: 1.45,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(color: ink, fontSize: 16, height: 1.6),
      bodyMedium: TextStyle(color: muted, fontSize: 14, height: 1.55),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.transparent,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Color(0xFFD92D20)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: Color(0xFFD92D20), width: 1.5),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: background,
      elevation: 0,
      height: 72,
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
