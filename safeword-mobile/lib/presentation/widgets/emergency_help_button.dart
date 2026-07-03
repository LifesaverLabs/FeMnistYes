// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

/// One-tap emergency access, visible on every tab (APP-309).
///
/// Before this button existed, the emergency screen was only reachable
/// from inside an active listening session (score drop) or a paired Flic
/// button — a person in distress had no path to help from the app's home
/// surfaces. This keeps that path one tap away, everywhere, without being
/// alarming: small, tucked in the corner, unmistakably labeled.
///
/// It PUSHES (never replaces) so backing out returns the user exactly
/// where they were.
class EmergencyHelpButton extends StatelessWidget {
  const EmergencyHelpButton({super.key});

  @override
  Widget build(final BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Emergency help',
      child: FloatingActionButton.small(
        heroTag: 'emergencyHelpButton',
        tooltip: 'Emergency help',
        backgroundColor: scheme.errorContainer,
        foregroundColor: scheme.onErrorContainer,
        onPressed: () => Navigator.of(context).pushNamed('/emergency'),
        child: const Icon(Icons.sos),
      ),
    );
  }
}
