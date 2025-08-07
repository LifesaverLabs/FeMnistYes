// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:safeword/models/relationship_milestone.dart';

class MilestoneCelebrationDialog extends StatelessWidget {
  const MilestoneCelebrationDialog({
    required this.milestone,
    required this.onContinue,
    super.key,
  });

  final RelationshipMilestone milestone;
  final VoidCallback onContinue;

  @override
  Widget build(final BuildContext context) {
    final milestoneText = _getMilestoneText();
    final celebrationMessage = _getCelebrationMessage();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).primaryColor.withValues(alpha: 0.1),
              Theme.of(context).primaryColor.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎉 Milestone! 🎉',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              milestoneText,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              celebrationMessage,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Your consent journey continues to grow stronger together!',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onContinue,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  String _getMilestoneText() {
    switch (milestone.milestoneType) {
      case 'firstWeek':
        return 'First Week Together!';
      case 'oneMonth':
        return '1 Month Kissaversary!';
      case 'twoMonth':
        return '2 Month Kissaversary!';
      case 'threeMonth':
        return '3 Month Kissaversary!';
      case 'fourMonth':
        return '4 Month Kissaversary!';
      case 'fiveMonth':
        return '5 Month Kissaversary!';
      case 'sixMonth':
        return '6 Month Kissaversary!';
      case 'oneYear':
        return '1 Year Kissaversary! 🎊';
      case 'twoYear':
        return '2 Year Kissaversary! 🎊';
      case 'firstSession':
        return 'First Consent Session!';
      case 'tenthSession':
        return '10th Session Milestone!';
      case 'fiftiethSession':
        return '50th Session Milestone!';
      case 'hundredthSession':
        return '100th Session Milestone! 🏆';
      case 'perfectScore':
        return 'First Perfect Score Together!';
      case 'consistentHigh':
        return '5 Sessions with A+ Scores!';
      default:
        return 'Relationship Milestone!';
    }
  }

  String _getCelebrationMessage() {
    if (milestone.milestoneType.contains('Month') ||
        milestone.milestoneType.contains('Year')) {
      final dateFormat = DateFormat('MMMM d');
      return 'You and your partner have been together since ${dateFormat.format(milestone.milestoneDate)}.';
    }

    if (milestone.milestoneType.contains('Session')) {
      return "You've reached an important milestone in your consent journey together.";
    }

    if (milestone.milestoneType == 'perfectScore') {
      return 'Congratulations on achieving a perfect consent score together!';
    }

    if (milestone.milestoneType == 'consistentHigh') {
      return 'Your consistent high scores show dedication to healthy consent practices!';
    }

    return milestone.description ?? 'Celebrating your relationship progress!';
  }
}
