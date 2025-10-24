import "package:flutter/material.dart";

ThemeData buildLightTheme() {
  final base = ThemeData.light(useMaterial3: true);
  return base.copyWith(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange, brightness: Brightness.light),
    appBarTheme: const AppBarTheme(centerTitle: true),
    cardTheme: const CardTheme(margin: EdgeInsets.all(12), elevation: 2),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  );
}

ThemeData buildDarkTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange, brightness: Brightness.dark),
    appBarTheme: const AppBarTheme(centerTitle: true),
    cardTheme: const CardTheme(margin: EdgeInsets.all(12), elevation: 2),
    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
  );
}