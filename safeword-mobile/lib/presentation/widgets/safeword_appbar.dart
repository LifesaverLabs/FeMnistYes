// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
// Project imports:
import 'package:safeword/splash_gatekeeper_screen.dart';

class SafewordAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SafewordAppBar({
    required this.title,
    required this.canGoBack,
    super.key,
  });
  final String title;
  final bool canGoBack;

  @override
  Widget build(final BuildContext context) => AppBar(
    // A decorative mark, not a control: the old IconButton had an empty
    // onPressed, announcing itself to screen readers as a button that
    // did nothing (APP-309 a11y pass).
    leading: canGoBack
        ? const BackButton()
        : const ExcludeSemantics(child: Icon(Icons.stop)),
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
