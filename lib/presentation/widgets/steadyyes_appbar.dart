// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/splash_gatekeeper_screen.dart';

class SteadyYesAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool canGoBack;

  const SteadyYesAppBar({
    super.key,
    required this.title,
    required this.canGoBack,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: canGoBack
          ? BackButton()
          : IconButton(
              icon: const Icon(Icons.stop),
              onPressed: () {},
            ),
      title: Text(title, style: TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold)),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.lock_outline),
          tooltip: 'Lock App',
          onPressed: () {
            final rootNav = Navigator.of(context, rootNavigator: true);

            rootNav.pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) => const SplashGatekeeperScreen(),
              ),
              (_) => false,
            );
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
