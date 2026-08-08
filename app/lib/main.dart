import 'package:flutter/material.dart';
import 'layout.dart';

void main() {
  runApp(const RugCNCApp());
}

class RugCNCApp extends StatelessWidget {
  const RugCNCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Rug CNC Studio',
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xff0B1120),

        colorScheme: const ColorScheme.dark(
          primary: Color(0xff2563EB),
          secondary: Color(0xff06B6D4),
          surface: Color(0xff111827),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xff111827),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),

        dividerColor: const Color(0xff374151),

        cardTheme: CardThemeData(
          color: const Color(0xff1F2937),
          elevation: 0,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xff2563EB),
            foregroundColor: Colors.white,
          ),
        ),
      ),
      home: const AppLayout(),
    );
  }
}