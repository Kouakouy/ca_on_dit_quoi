import 'package:flutter/material.dart';

abstract final class Palette {
  static const canvas = Color(0xFFF7F2E9);
  static const paper = Color(0xFFFFFEFC);
  static const ink = Color(0xFF1C2921);
  static const muted = Color(0xFF687168);
  static const line = Color(0xFFE7DFD1);
  static const forest = Color(0xFF194B37);
  static const paleGreen = Color(0xFFE0EEE3);
  static const orange = Color(0xFFFFA23F);
  static const paleOrange = Color(0xFFFFE8CE);
  static const plum = Color(0xFF623950);
  static const palePlum = Color(0xFFF2E2EC);
  static const cocoa = Color(0xFF9A4B2C);
  static const lagoon = Color(0xFF3E7281);
}

ThemeData quizTheme() {
  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: Palette.forest,
        surface: Palette.canvas,
      ).copyWith(
        primary: Palette.forest,
        onPrimary: Colors.white,
        secondary: const Color(0xFFA04418),
        onSurface: Palette.ink,
        onSurfaceVariant: Palette.muted,
        outline: Palette.line,
      );
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(15),
  );
  final base = ThemeData(colorScheme: colorScheme, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: Palette.canvas,
    textTheme: base.textTheme
        .copyWith(
          headlineLarge: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w900,
            height: 1.02,
            letterSpacing: -1.6,
          ),
          headlineMedium: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1.07,
            letterSpacing: -1,
          ),
          titleLarge: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.45,
          ),
          titleMedium: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
          bodyMedium: const TextStyle(fontSize: 15, height: 1.38),
        )
        .apply(bodyColor: Palette.ink, displayColor: Palette.ink),
    appBarTheme: const AppBarTheme(
      backgroundColor: Palette.canvas,
      foregroundColor: Palette.ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: Palette.ink,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      height: 68,
      backgroundColor: Palette.paper,
      indicatorColor: Palette.paleGreen,
      surfaceTintColor: Colors.transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: rounded,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: rounded,
        side: const BorderSide(color: Palette.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.paper,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Palette.line),
      ),
    ),
  );
}
