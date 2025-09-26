import 'package:flutter/material.dart';

ThemeData appLightTheme() {
  const kpiBlue = Color(0xFF0F4C81);
  const kpiAccent = Color(0xFF21C2FF);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kpiBlue,
      primary: kpiBlue,
      secondary: kpiAccent,
      brightness: Brightness.light,
    ),
    cardTheme: const CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
  );
}

ThemeData appDarkTheme() {
  const kpiBlueDark = Color.fromARGB(255, 147, 13, 201);
  const kpiAccent = Color(0xFF21C2FF);

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: kpiBlueDark,
      primary: kpiBlueDark,
      secondary: kpiAccent,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF121212),
    cardTheme: const CardThemeData(
      color: Color(0xFF1E1E1E),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kpiBlueDark,
      foregroundColor: Colors.white,
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
    ),
  );
}
