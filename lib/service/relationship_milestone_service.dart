// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:safeword/database/drift_database.dart'
    hide RelationshipMilestone;
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/relationship_milestone.dart';

/// Service for managing relationship milestones and celebrations
class RelationshipMilestoneService {
  RelationshipMilestoneService({required this.database});

  final SafewordDatabase database;

  /// Check for new milestones based on current date and relationship data
  Future<List<RelationshipMilestone>> checkForNewMilestones(
    final int partnerId,
  ) async {
    final newMilestones = <RelationshipMilestone>[];

    // Get partner to check relationship start date
    final partner = await (database.select(
      database.partners,
    )..where((final p) => p.partnerId.equals(partnerId))).getSingleOrNull();

    if (partner == null) {
      return newMilestones;
    }

    // Check kissaversary milestones if relationship start date exists
    if (partner.relationshipStartDate != null) {
      final kissaversaryMilestones = await _checkKissaversaryMilestones(
        partnerId,
        partner.relationshipStartDate!,
      );
      newMilestones.addAll(kissaversaryMilestones);
    }

    // Check session milestones
    final sessionMilestones = await _checkSessionMilestones(
      partnerId,
      partner.totalSessions,
    );
    newMilestones.addAll(sessionMilestones);

    return newMilestones;
  }

  /// Record milestone achievement
  Future<void> achieveMilestone(
    final int partnerId,
    final RelationshipMilestone milestone,
  ) async {
    final companion = RelationshipMilestonesCompanion(
      userId: drift.Value(milestone.userId ?? 'default-user'),
      partnerId: drift.Value(partnerId),
      milestoneType: drift.Value(milestone.milestoneType),
      milestoneDate: drift.Value(milestone.milestoneDate),
      description: drift.Value(milestone.description),
      isCelebrated: drift.Value(milestone.isCelebrated),
      celebrationData: drift.Value(
        milestone.celebrationData != null
            ? jsonEncode(milestone.celebrationData)
            : null,
      ),
      createdAt: drift.Value(DateTime.now()),
      updatedAt: drift.Value(DateTime.now()),
    );

    await database.into(database.relationshipMilestones).insert(companion);
  }

  /// Get upcoming milestones for display
  Future<List<RelationshipMilestone>> getUpcomingMilestones(
    final int partnerId,
  ) async {
    final upcomingMilestones = <RelationshipMilestone>[];

    // Get partner to check relationship start date
    final partner = await (database.select(
      database.partners,
    )..where((final p) => p.partnerId.equals(partnerId))).getSingleOrNull();

    if (partner == null) {
      return upcomingMilestones;
    }

    // Get next kissaversary if relationship start date exists
    if (partner.relationshipStartDate != null) {
      final nextKissaversary = _getNextKissaversary(
        partner.relationshipStartDate!,
      );
      if (nextKissaversary != null) {
        upcomingMilestones.add(nextKissaversary);
      }
    }

    return upcomingMilestones;
  }

  /// Calculate relationship duration
  Duration calculateRelationshipDuration(final DateTime firstKissDate) =>
      DateTime.now().difference(firstKissDate);

  /// Get kissaversary celebration dates
  List<DateTime> getKissaversaryDates(final DateTime firstKissDate) {
    final dates = <DateTime>[];
    final now = DateTime.now();

    // Monthly for first 6 months
    for (int month = 1; month <= 6; month++) {
      final date = DateTime(
        firstKissDate.year,
        firstKissDate.month + month,
        firstKissDate.day,
      );
      if (date.isAfter(firstKissDate) &&
          date.isBefore(now.add(const Duration(days: 365)))) {
        dates.add(date);
      }
    }

    // Yearly after 6 months
    for (int year = 1; year <= 10; year++) {
      final date = DateTime(
        firstKissDate.year + year,
        firstKissDate.month,
        firstKissDate.day,
      );
      if (date.isAfter(firstKissDate) &&
          date.isBefore(now.add(const Duration(days: 365)))) {
        dates.add(date);
      }
    }

    return dates;
  }

  // Private helper methods

  Future<List<RelationshipMilestone>> _checkKissaversaryMilestones(
    final int partnerId,
    final DateTime firstKissDate,
  ) async {
    final milestones = <RelationshipMilestone>[];
    final now = DateTime.now();
    final daysTogether = now.difference(firstKissDate).inDays;

    // Check for specific milestones
    final milestoneChecks = [
      {'days': 7, 'type': MilestoneType.firstWeek},
      {'days': 30, 'type': MilestoneType.oneMonth},
      {'days': 60, 'type': MilestoneType.twoMonth},
      {'days': 90, 'type': MilestoneType.threeMonth},
      {'days': 120, 'type': MilestoneType.fourMonth},
      {'days': 150, 'type': MilestoneType.fiveMonth},
      {'days': 180, 'type': MilestoneType.sixMonth},
      {'days': 365, 'type': MilestoneType.oneYear},
      {'days': 730, 'type': MilestoneType.twoYear},
    ];

    for (final check in milestoneChecks) {
      final requiredDays = check['days'] as int;
      final milestoneType = check['type'] as String;

      if (daysTogether >= requiredDays) {
        // Check if already achieved in database
        final existing =
            await (database.select(database.relationshipMilestones)..where(
                  (final m) =>
                      m.partnerId.equals(partnerId) &
                      m.milestoneType.equals(milestoneType),
                ))
                .getSingleOrNull();

        if (existing == null) {
          milestones.add(
            RelationshipMilestone(
              partnerId: partnerId,
              milestoneType: milestoneType,
              milestoneDate: firstKissDate.add(Duration(days: requiredDays)),
              description: _getMilestoneDescription(milestoneType),
            ),
          );
        }
      }
    }

    return milestones;
  }

  Future<List<RelationshipMilestone>> _checkSessionMilestones(
    final int partnerId,
    final int sessionCount,
  ) async {
    final milestones = <RelationshipMilestone>[];

    final sessionMilestones = [
      {'count': 1, 'type': MilestoneType.firstSession},
      {'count': 10, 'type': MilestoneType.tenthSession},
      {'count': 50, 'type': MilestoneType.fiftiethSession},
      {'count': 100, 'type': MilestoneType.hundredthSession},
    ];

    for (final milestone in sessionMilestones) {
      final requiredCount = milestone['count'] as int;
      final milestoneType = milestone['type'] as String;

      if (sessionCount >= requiredCount) {
        // Check if already achieved in database
        final existing =
            await (database.select(database.relationshipMilestones)..where(
                  (final m) =>
                      m.partnerId.equals(partnerId) &
                      m.milestoneType.equals(milestoneType),
                ))
                .getSingleOrNull();

        if (existing == null) {
          milestones.add(
            RelationshipMilestone(
              partnerId: partnerId,
              milestoneType: milestoneType,
              milestoneDate: DateTime.now(),
              description: _getMilestoneDescription(milestoneType),
            ),
          );
        }
      }
    }

    return milestones;
  }

  Future<int> _getSessionCount(final int partnerId) async {
    // Get the partner's total session count
    final partner = await (database.select(
      database.partners,
    )..where((final p) => p.partnerId.equals(partnerId))).getSingleOrNull();

    return partner?.totalSessions ?? 0;
  }

  RelationshipMilestone? _getNextKissaversary(final DateTime firstKissDate) {
    final now = DateTime.now();
    final daysTogether = now.difference(firstKissDate).inDays;

    // Determine next milestone
    String? nextMilestoneType;
    DateTime? nextMilestoneDate;

    if (daysTogether < 30) {
      nextMilestoneType = MilestoneType.oneMonth;
      nextMilestoneDate = firstKissDate.add(const Duration(days: 30));
    } else if (daysTogether < 60) {
      nextMilestoneType = MilestoneType.twoMonth;
      nextMilestoneDate = firstKissDate.add(const Duration(days: 60));
    } else if (daysTogether < 90) {
      nextMilestoneType = MilestoneType.threeMonth;
      nextMilestoneDate = firstKissDate.add(const Duration(days: 90));
    } else if (daysTogether < 120) {
      nextMilestoneType = MilestoneType.fourMonth;
      nextMilestoneDate = firstKissDate.add(const Duration(days: 120));
    } else if (daysTogether < 150) {
      nextMilestoneType = MilestoneType.fiveMonth;
      nextMilestoneDate = firstKissDate.add(const Duration(days: 150));
    } else if (daysTogether < 180) {
      nextMilestoneType = MilestoneType.sixMonth;
      nextMilestoneDate = firstKissDate.add(const Duration(days: 180));
    } else if (daysTogether < 365) {
      nextMilestoneType = MilestoneType.oneYear;
      nextMilestoneDate = DateTime(
        firstKissDate.year + 1,
        firstKissDate.month,
        firstKissDate.day,
      );
    } else {
      // Calculate next yearly anniversary
      final years = (daysTogether / 365).floor() + 1;
      nextMilestoneType = '${years}Year';
      nextMilestoneDate = DateTime(
        firstKissDate.year + years,
        firstKissDate.month,
        firstKissDate.day,
      );
    }

    return RelationshipMilestone(
      partnerId: 0, // Will be set when actually achieving
      milestoneType: nextMilestoneType,
      milestoneDate: nextMilestoneDate,
      description: _getMilestoneDescription(nextMilestoneType),
    );

    return null;
  }

  String _getMilestoneDescription(final String milestoneType) {
    switch (milestoneType) {
      case MilestoneType.firstWeek:
        return 'First week together';
      case MilestoneType.oneMonth:
        return '1 month kissaversary';
      case MilestoneType.twoMonth:
        return '2 month kissaversary';
      case MilestoneType.threeMonth:
        return '3 month kissaversary';
      case MilestoneType.fourMonth:
        return '4 month kissaversary';
      case MilestoneType.fiveMonth:
        return '5 month kissaversary';
      case MilestoneType.sixMonth:
        return '6 month kissaversary';
      case MilestoneType.oneYear:
        return '1 year kissaversary';
      case MilestoneType.twoYear:
        return '2 year kissaversary';
      case MilestoneType.firstSession:
        return 'First consent session together';
      case MilestoneType.tenthSession:
        return '10th consent session';
      case MilestoneType.fiftiethSession:
        return '50th consent session';
      case MilestoneType.hundredthSession:
        return '100th consent session';
      default:
        return 'Relationship milestone';
    }
  }
}
