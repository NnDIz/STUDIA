import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

class StudiaApp extends StatelessWidget {
  const StudiaApp({super.key});

  static const Color ink = Color(0xFF090B14);
  static const Color panel = Color(0xFF121629);
  static const Color violet = Color(0xFF9275FF);
  static const Color cyan = Color(0xFF5AD9E8);

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: violet,
      brightness: Brightness.dark,
      surface: panel,
    );
    return MaterialApp(
      title: 'STUDIA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: scheme,
        scaffoldBackgroundColor: ink,
        fontFamily: 'Inter',
        cardTheme: CardThemeData(
          color: panel,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF252B45)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF171D33),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
