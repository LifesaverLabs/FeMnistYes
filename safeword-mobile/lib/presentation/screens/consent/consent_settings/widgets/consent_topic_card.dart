// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/presentation/theme/app_colors.dart';

class ConsentTopicCard extends StatelessWidget {
  const ConsentTopicCard({
    required this.topicId,
    required this.title,
    required this.icon,
    required this.onTap,
    super.key,
    this.config,
    this.needsRefresh = false,
    this.autoCompleted = false,
    this.autoCompleteCredit = 0,
    this.onMarkApplies,
  });

  final String topicId;
  final String title;
  final IconData icon;
  final ConsentTopicConfig? config;
  final VoidCallback onTap;
  final bool needsRefresh;

  /// When true, the topic auto-completed because it doesn't apply to this
  /// couple (APP-307) — the card celebrates instead of prompting setup.
  final bool autoCompleted;

  /// Points credited by the auto-complete, shown on the card.
  final int autoCompleteCredit;

  /// Lets the couple say the topic actually applies after all, overriding
  /// the inference.
  final VoidCallback? onMarkApplies;

  @override
  Widget build(final BuildContext context) {
    if (autoCompleted) {
      return _buildAutoCompletedCard(context);
    }
    final isConfigured = config != null && config!.completedAt != null;
    final scoreContribution = config?.scoreContribution ?? 0;

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildStatusIcon(context, isConfigured),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Flexible: long titles plus the refresh chip
                        // overflowed narrow phones by a hair.
                        Flexible(
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (needsRefresh) ...[
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warn.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Needs Update',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.warn,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getSummaryText(),
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getStatusText(),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (scoreContribution > 0) ...[
                    Text(
                      '+$scoreContribution pts',
                      style: TextStyle(
                        color: isConfigured ? AppColors.go : Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  TextButton(
                    onPressed: onTap,
                    child: Text(
                      isConfigured ? 'Review/Edit' : 'Configure',
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Celebratory completed card for a topic that doesn't apply to the
  /// couple (APP-307), with a quiet override path.
  Widget _buildAutoCompletedCard(final BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.go, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  const Text('Free points — not your homework ✓'),
                  if (onMarkApplies != null)
                    TextButton(
                      onPressed: onMarkApplies,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Actually, this applies to us'),
                    ),
                ],
              ),
            ),
            if (autoCompleteCredit > 0)
              Text(
                '+$autoCompleteCredit pts',
                style: const TextStyle(
                  color: AppColors.go,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(
    final BuildContext context,
    final bool isConfigured,
  ) => Container(
    width: 60,
    height: 60,
    decoration: BoxDecoration(
      color: isConfigured
          ? AppColors.go.withValues(alpha: 0.1)
          : Colors.grey.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          isConfigured ? Icons.check_circle : Icons.circle_outlined,
          color: isConfigured ? AppColors.go : Colors.grey,
          size: 24,
        ),
        const SizedBox(height: 4),
        Icon(
          icon,
          color: isConfigured ? Theme.of(context).primaryColor : Colors.grey,
          size: 20,
        ),
      ],
    ),
  );

  String _getSummaryText() {
    if (config == null || config!.summary.isEmpty) {
      switch (topicId) {
        case 'birth_control':
          return 'No birth control configured';
        case 'std_talk':
          return 'Not completed with partner';
        case 'recording_consent':
          return 'Recording permissions not set';
        case 'safeword_practice':
          return '2+ safewords needed';
        case 'partner_device_pairing':
          return "Pair with your partner's phone";
        default:
          return 'Not configured';
      }
    }

    // Special handling for birth control to show multiple methods
    if (topicId == 'birth_control' && config!.configData['methods'] != null) {
      final methods = config!.configData['methods'] as List;
      if (methods.length > 1) {
        final methodNames = methods
            .cast<Map<String, dynamic>>()
            .map((final m) => m['name'] as String)
            .toList();
        final age = config!.configData['age'] as int?;
        String summary = methodNames.join(' + ');
        if (age != null) {
          summary += ' (Age $age)';
        }
        return summary;
      }
    }

    return config!.summary;
  }

  String _getStatusText() {
    if (config == null || config!.completedAt == null) {
      switch (topicId) {
        case 'birth_control':
          return 'Needs setup';
        case 'std_talk':
          return 'Ready to discuss';
        case 'recording_consent':
          return 'Needs consent';
        case 'safeword_practice':
          return 'Needs practice';
        case 'partner_device_pairing':
          return 'Not paired';
        default:
          return 'Not configured';
      }
    }

    final daysSinceConfigured = DateTime.now()
        .difference(config!.completedAt!)
        .inDays;

    if (daysSinceConfigured == 0) {
      return 'Configured today';
    } else if (daysSinceConfigured == 1) {
      return 'Configured yesterday';
    } else if (daysSinceConfigured < 7) {
      return 'Configured $daysSinceConfigured days ago';
    } else if (daysSinceConfigured < 30) {
      final weeks = (daysSinceConfigured / 7).floor();
      return 'Configured $weeks week${weeks > 1 ? 's' : ''} ago';
    } else {
      final months = (daysSinceConfigured / 30).floor();
      return 'Configured $months month${months > 1 ? 's' : ''} ago';
    }
  }
}
