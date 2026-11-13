import 'package:flutter/material.dart';

class WaterFlowTheme {
  static const Color primarySky = Color(0xFF0EA5E9);
  static const Color primarySkyLight = Color(0xFFE0F2FE);
  static const Color charcoalDark = Color(0xFF0F172A);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySky,
        brightness: Brightness.light,
        primary: primarySky,
        background: const Color(0xFFF4F7F9),
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF4F7F9),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: charcoalDark),
        titleTextStyle: TextStyle(
          color: charcoalDark,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySky,
        brightness: Brightness.dark,
        primary: primarySky,
        background: const Color(0xFF0B0F19),
        surface: const Color(0xFF151D30),
      ),
      scaffoldBackgroundColor: const Color(0xFF0B0F19),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF151D30),
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
