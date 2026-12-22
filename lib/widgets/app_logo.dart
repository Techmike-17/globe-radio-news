import 'package:flutter/material.dart';

/// Globe Radio News logo used on the launch screen and in the app bars.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 36,
    this.rounded = true,
  });

  final double size;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: rounded ? BorderRadius.circular(size * 0.22) : BorderRadius.zero,
      child: Image.asset(
        'assets/images/app_logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}
