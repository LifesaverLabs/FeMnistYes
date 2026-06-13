// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';

/// Education page for the experience divisions (APP-307 FR-3.5): what each
/// lane means and how a couple's two lanes combine. Copy is single-sourced
/// from [ExperienceDivision] so it can never drift from the picker.
class DivisionsExplainerScreen extends StatelessWidget {
  const DivisionsExplainerScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);
    return BaseScaffold(
      title: 'About the Lanes',
      canGoBack: true,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Pick the world that fits you',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Each lane opens a little more than the last. Choose where you '
            'feel at home — you can change it anytime.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          for (final division in ExperienceDivision.values)
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(
                  division.displayName,
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(division.definition),
              ),
            ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'When two lanes meet',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your sessions together follow the cozier of your two '
                  'lanes — always. No one can nudge the rules wider than the '
                  'more careful partner picked.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
