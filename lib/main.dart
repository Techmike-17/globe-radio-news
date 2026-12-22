import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';

void main() {
  runApp(const GlobeRadioNewsApp());
}

class GlobeRadioNewsApp extends StatelessWidget {
  const GlobeRadioNewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0B5D7A),
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Globe Radio News',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: colorScheme,
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          centerTitle: false,
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
        ),
        cardTheme: CardThemeData(
          elevation: 0.8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
