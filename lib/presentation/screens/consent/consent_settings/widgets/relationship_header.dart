// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:steadyyes/models/partner_profile.dart';
import 'package:steadyyes/models/relationship_milestone.dart';

class RelationshipHeader extends StatelessWidget {
  const RelationshipHeader({
    super.key,
    required this.partner,
    required this.partnerNameController,
    required this.onPartnerNameSubmit,
    required this.upcomingMilestones,
    required this.currentScore,
    required this.maxScore,
    required this.scoreGrade,
  });

  final PartnerProfile? partner;
  final TextEditingController partnerNameController;
  final Function(String) onPartnerNameSubmit;
  final List<RelationshipMilestone> upcomingMilestones;
  final int currentScore;
  final int maxScore;
  final String scoreGrade;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).primaryColor.withOpacity(0.1),
            Theme.of(context).primaryColor.withOpacity(0.05),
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
  }

  Widget _buildPartnerNameRow(BuildContext context) {
    return Row(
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
                color: Theme.of(context).hintColor.withOpacity(0.5),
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
          color: Theme.of(context).primaryColor.withOpacity(0.5),
        ),
      ],
    );
  }

  Widget _buildRelationshipStats(BuildContext context) {
    final stats = <String>[];

    // Calculate days together
    if (partner!.relationshipStartDate != null) {
      final daysTogether = DateTime.now()
          .difference(partner!.relationshipStartDate!)
          .inDays;
      stats.add('👫 Together $daysTogether days');
    }

    // TODO: Add session count when database integration is complete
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
          RegExp(r'[^0-9]'),
          '',
        );
        milestoneText = 'Next: ${months}mo';
      } else if (nextMilestone.milestoneType.contains('Year')) {
        final years = nextMilestone.milestoneType.replaceAll(
          RegExp(r'[^0-9]'),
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

  Widget _buildScoreDisplay(BuildContext context) {
    Color gradeColor;
    switch (scoreGrade) {
      case 'A+':
      case 'A':
        gradeColor = Colors.green;
        break;
      case 'B':
        gradeColor = Colors.blue;
        break;
      case 'C':
        gradeColor = Colors.orange;
        break;
      case 'D':
        gradeColor = Colors.deepOrange;
        break;
      default:
        gradeColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: gradeColor.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, color: gradeColor, size: 20),
          const SizedBox(width: 8),
          Text(
            'Current Consent Score: ',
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
    );
  }
}
