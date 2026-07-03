// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

/// The screens a consent set-up journey can pass through.
enum ConsentFlowStep {
  intro,
  birthControl,
  genetics,
  sobriety,
  stdTalk,
  groundRules,
}

/// "Step X of N" header for the multi-step consent flows (APP-309).
///
/// Before this, only Ground Rules showed any progress — the Healthy
/// Consent journey ran six screens with no sense of place, exactly when
/// cognitive load is highest. Each flow screen drops this widget at the
/// top with its own [step]; the flow shape lives in one map here.
///
/// Renders nothing when [consentMode] doesn't include [step] — a screen
/// reached outside a known flow (practice, deep link, settings refresh)
/// quietly shows no counter rather than a wrong one.
class ConsentFlowProgress extends StatelessWidget {
  const ConsentFlowProgress({
    required this.consentMode,
    required this.step,
    super.key,
  });

  /// The journey the user chose on the consent home screen.
  final String consentMode;

  /// The screen this widget sits on.
  final ConsentFlowStep step;

  /// Screen order per consent mode. One place to update when a flow
  /// gains or loses a step.
  static const Map<String, List<ConsentFlowStep>> flows = {
    'Healthy Consent': [
      ConsentFlowStep.intro,
      ConsentFlowStep.birthControl,
      ConsentFlowStep.genetics,
      ConsentFlowStep.sobriety,
      ConsentFlowStep.stdTalk,
      ConsentFlowStep.groundRules,
    ],
    'Complete Consent': [
      ConsentFlowStep.sobriety,
      ConsentFlowStep.stdTalk,
      ConsentFlowStep.groundRules,
    ],
    'Fast Bystander': [ConsentFlowStep.intro, ConsentFlowStep.groundRules],
  };

  @override
  Widget build(final BuildContext context) {
    final flow = flows[consentMode];
    final position = flow?.indexOf(step) ?? -1;
    if (flow == null || position < 0) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Step ${position + 1} of ${flow.length}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (position + 1) / flow.length,
              minHeight: 6,
              backgroundColor: theme.colorScheme.primary.withValues(
                alpha: 0.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
