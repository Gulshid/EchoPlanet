import 'package:flutter/material.dart';

const mint = Color(0xFF9CE8D3);
const ink = Color(0xFF080D19);
const panelColor = Color(0xFF141E30);
const muted = Color(0xFFA4B2C8);
const outline = Color(0xFF29384E);

ThemeData echoTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: mint,
        brightness: Brightness.dark,
        surface: panelColor,
      ).copyWith(
        primary: mint,
        onPrimary: ink,
        outline: outline,
        onSurface: const Color(0xFFEAF0FA),
        onSurfaceVariant: muted,
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: ink,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 72,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: panelColor,
      indicatorColor: mint.withOpacity(.16),
      elevation: 0,
      height: 72,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 46),
        side: const BorderSide(color: outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    sliderTheme: const SliderThemeData(
      trackHeight: 4,
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      linearTrackColor: outline,
      linearMinHeight: 7,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ink,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    chipTheme: base.chipTheme.copyWith(
      side: const BorderSide(color: outline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      selectedColor: mint.withOpacity(.18),
    ),
  );
}
