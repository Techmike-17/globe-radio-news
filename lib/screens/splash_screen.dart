import 'package:flutter/material.dart';

import '../widgets/app_logo.dart';
import 'home_screen.dart';

/// Shows the app logo and credit for 2.5 seconds before opening the home screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const Duration _splashDuration = Duration(milliseconds: 2500);

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(_splashDuration, () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0D1323),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(size: 180, rounded: false),
            SizedBox(height: 28),
            Text(
              'created by DAMIORA',
              style: TextStyle(
                color: Color(0xFFE2E8F0),
                fontSize: 16,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
