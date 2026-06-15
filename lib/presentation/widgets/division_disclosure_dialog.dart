// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/models/division_disclosure.dart';

/// The disclosure moment (PRD FR-2.2): shown right after pairing when the
/// two divisions become known. Differing lanes get the cozier-wins
/// explanation and a nudge to talk; matching lanes get a quick high-five.
class DivisionDisclosureDialog extends StatelessWidget {
  const DivisionDisclosureDialog({required this.disclosure, super.key});

  final DivisionDisclosure disclosure;

  static Future<void> show(
    final BuildContext context,
    final DivisionDisclosure disclosure,
  ) => showDialog<void>(
    context: context,
    builder: (_) => DivisionDisclosureDialog(disclosure: disclosure),
  );

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            disclosure.matches ? Icons.favorite : Icons.handshake,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(disclosure.headline)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(disclosure.body),
          if (!disclosure.matches) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your rules: ${disclosure.effective.displayName}.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Got it'),
        ),
      ],
    );
  }
}
