import 'package:flutter/material.dart';

import 'sela_mascot.dart';

/// Shown for a moment while settings load (decides onboarding vs Today).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: SelaMascot(size: SelaMascotSize.onboarding, animate: false),
      ),
    );
  }
}
