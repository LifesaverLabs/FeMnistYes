// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:steadyyes/splash_gatekeeper_screen.dart';

class SteadyYesAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SteadyYesAppBar({
    required this.title,
    required this.canGoBack,
    super.key,
  });
  final String title;
  final bool canGoBack;

  @override
  Widget build(final BuildContext context) => AppBar(
    leading: canGoBack
        ? const BackButton()
        : IconButton(icon: const Icon(Icons.stop), onPressed: () {}),
    title: Text(
      title,
      style: const TextStyle(
        color: Colors.black,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    ),
    centerTitle: true,
    actions: [
      IconButton(
        icon: const Icon(Icons.lock_outline),
        tooltip: 'Lock App',
        onPressed: () {
          final rootNav = Navigator.of(context, rootNavigator: true);

          rootNav.pushAndRemoveUntil(
            MaterialPageRoute<void>(
              builder: (_) => const SplashGatekeeperScreen(),
            ),
            (_) => false,
          );
        },
      ),
    ],
  );

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
