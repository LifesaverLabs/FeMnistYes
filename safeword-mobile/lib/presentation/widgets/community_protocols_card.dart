// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

/// Shown under the Hedonist Libertine division (APP-307 §3.4): the
/// reserved space for community-designed protocols beyond what Safeword
/// ships. No protocol logic lives here — only the invitation and a pointer
/// to the contribution process in docs/experience_protocols/.
class CommunityProtocolsCard extends StatelessWidget {
  const CommunityProtocolsCard({super.key});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.explore_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Still being charted',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Some horizons aren’t built in yet — like mutually consented '
              'nonmonogamy. This lane keeps a seat warm for them. Want to '
              'help design them? Proposals are welcome.',
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'See docs/experience_protocols/ — every proposal gets design, '
                'code, and ethics review.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
