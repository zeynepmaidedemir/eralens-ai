import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';

void main() {
  runApp(const EraLensApp());
}

class EraLensApp extends StatelessWidget {
  const EraLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EraLens AI',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5C63FF)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const SplashScreen(),
    );
  }
}
