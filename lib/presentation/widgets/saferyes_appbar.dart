import 'package:flutter/material.dart';
import 'package:saferyes/navigation_keys.dart';
import 'package:saferyes/splash_gatekeeper_screen.dart';

class SaferYesAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool canGoBack;

  /// Optional: provide a custom navigator (e.g., `consentNavigatorKey.currentState`)
  final NavigatorState? overrideNavigator;

  const SaferYesAppBar({
    super.key,
    required this.title,
    required this.canGoBack,
    this.overrideNavigator,
  });

  NavigatorState _resolveNavigator(BuildContext context) {
    // Use override if provided
    if (overrideNavigator != null) return overrideNavigator!;
    // Otherwise try the closest Navigator from context
    return Navigator.of(context);
  }

  @override
  Widget build(BuildContext context) {
    final navigator = _resolveNavigator(context);

    return AppBar(
      leading: canGoBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                if (navigator.canPop()) {
                  navigator.pop();
                }
              },
            )
          : IconButton(
            icon: const Icon(Icons.stop),
            onPressed: () {}
          ),
      title: Text(title),
      actions: [
        IconButton(
          icon: const Icon(Icons.lock_outline),
          tooltip: 'Lock App',
          onPressed: () {
            // Use the correct navigator to lock the screen
            if (navigator == consentNavigatorKey.currentState) {
              consentNavigatorKey.currentState?.pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const SplashGatekeeperScreen(), // or ConsentGatekeeperScreen
                ),
                (route) => false,
              );
            } else {
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SplashGatekeeperScreen()),
                (_) => false,
              );
            }
          },
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
