import 'package:material_ui/material_ui.dart';

ThemeData buildTheme() => ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xff0e0f12),
  colorScheme: const ColorScheme.dark(
    surface: Color(0xff1a1c22),
    primary: Color(0xff54c7c0),
    onSurface: Color(0xffe8e8ea),
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xff0e0f12),
    foregroundColor: Color(0xffe8e8ea),
    elevation: 0,
  ),
  cardTheme: const CardThemeData(color: Color(0xff1a1c22), elevation: 0),
  textTheme: const TextTheme(
    headlineLarge: TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
    headlineMedium: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    bodyMedium: TextStyle(fontSize: 15, color: Color(0xffb7b8be)),
  ),
);
