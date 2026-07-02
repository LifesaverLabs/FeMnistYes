// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/relationship_milestone.dart';
import 'package:safeword/presentation/theme/app_colors.dart';

class RelationshipHeader extends StatelessWidget {
  const RelationshipHeader({
    required this.partner,
    required this.partnerNameController,
    required this.onPartnerNameSubmit,
    required this.upcomingMilestones,
    required this.currentScore,
    required this.maxScore,
    required this.scoreGrade,
    super.key,
  });

  final PartnerProfile? partner;
  final TextEditingController partnerNameController;
  final void Function(String) onPartnerNameSubmit;
  final List<RelationshipMilestone> upcomingMilestones;
  final int currentScore;
  final int maxScore;
  final String scoreGrade;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Theme.of(context).primaryColor.withValues(alpha: 0.1),
          Theme.of(context).primaryColor.withValues(alpha: 0.05),
        ],
      ),
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(24),
        bottomRight: Radius.circular(24),
      ),
    ),
    child: Column(
      children: [
        _buildPartnerNameRow(context),
        if (partner != null) ...[
          const SizedBox(height: 12),
          _buildRelationshipStats(context),
        ],
        const SizedBox(height: 16),
        _buildScoreDisplay(context),
      ],
    ),
  );

  Widget _buildPartnerNameRow(final BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text('You and ', style: Theme.of(context).textTheme.headlineSmall),
      SizedBox(
        width: 150,
        child: TextField(
          controller: partnerNameController,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            hintText: 'Enter partner name',
            hintStyle: TextStyle(
              color: Theme.of(context).hintColor.withValues(alpha: 0.5),
            ),
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.zero,
          ),
          onSubmitted: onPartnerNameSubmit,
          onEditingComplete: () {
            onPartnerNameSubmit(partnerNameController.text);
          },
        ),
      ),
      Icon(
        Icons.edit,
        size: 16,
        color: Theme.of(context).primaryColor.withValues(alpha: 0.5),
      ),
    ],
  );

  Widget _buildRelationshipStats(final BuildContext context) {
    final stats = <String>[];

    // Calculate days together
    if (partner!.relationshipStartDate != null) {
      final daysTogether = DateTime.now()
          .difference(partner!.relationshipStartDate!)
          .inDays;
      stats.add('👫 Together $daysTogether days');
    }

    // TODO(developer): Add session count when database integration is complete
    // For now, we don't have totalSessions on PartnerProfile

    // Add next milestone
    if (upcomingMilestones.isNotEmpty) {
      final nextMilestone = upcomingMilestones.first;
      final daysUntil = nextMilestone.milestoneDate
          .difference(DateTime.now())
          .inDays;

      String milestoneText;
      if (nextMilestone.milestoneType.contains('Month')) {
        final months = nextMilestone.milestoneType.replaceAll(
          RegExp('[^0-9]'),
          '',
        );
        milestoneText = 'Next: ${months}mo';
      } else if (nextMilestone.milestoneType.contains('Year')) {
        final years = nextMilestone.milestoneType.replaceAll(
          RegExp('[^0-9]'),
          '',
        );
        milestoneText = 'Next: ${years}yr';
      } else {
        milestoneText = 'Next milestone';
      }

      if (daysUntil <= 7) {
        stats.add('$milestoneText in $daysUntil days ❤️');
      } else {
        stats.add('$milestoneText ❤️');
      }
    }

    if (stats.isEmpty) {
      return const SizedBox.shrink();
    }

    return Text(
      stats.join(' • '),
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).textTheme.bodySmall?.color,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildScoreDisplay(final BuildContext context) {
    Color gradeColor;
    switch (scoreGrade) {
      case 'A+':
      case 'A':
        gradeColor = AppColors.go;
      case 'B':
        gradeColor = Colors.blue;
      case 'C':
        gradeColor = AppColors.warn;
      case 'D':
        gradeColor = AppColors.warnDeep;
      default:
        gradeColor = AppColors.stop;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradeColor.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      // scaleDown: with three-digit scores (e.g. 110/120) the pill is
      // wider than an iPhone 13; shrink slightly instead of overflowing.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: gradeColor, size: 20),
            const SizedBox(width: 8),
            Text(
              'Current Safety Score: ',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            Text(
              '$currentScore/$maxScore',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: gradeColor,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: gradeColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                scoreGrade,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
