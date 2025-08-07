// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';

/// Represents a relationship milestone achievement
class RelationshipMilestone {
  RelationshipMilestone({
    required this.partnerId,
    required this.milestoneType,
    required this.milestoneDate,
    this.milestoneId,
    this.description,
    this.achievedAt,
    this.celebrated = false,
    this.celebrationData,
    this.userId,
    this.isCelebrated = false,
  });

  factory RelationshipMilestone.fromDatabase(final Map<String, dynamic> data) =>
      RelationshipMilestone(
        milestoneId: data['milestone_id'] as int?,
        partnerId: data['partner_id'] as int,
        milestoneType: data['milestone_type'] as String,
        milestoneDate: DateTime.parse(data['milestone_date'] as String),
        description: data['description'] as String?,
        achievedAt: data['achieved_at'] != null
            ? DateTime.parse(data['achieved_at'] as String)
            : null,
        celebrated: data['celebrated'] == 1,
        celebrationData: data['celebration_data'] != null
            ? jsonDecode(data['celebration_data'] as String)
                  as Map<String, dynamic>
            : null,
        userId: data['user_id'] as String?,
        isCelebrated: data['is_celebrated'] == 1,
      );

  final int? milestoneId;
  final int partnerId;
  final String milestoneType;
  final DateTime milestoneDate;
  final String? description;
  final DateTime? achievedAt;
  final bool celebrated;
  final Map<String, dynamic>? celebrationData;
  final String? userId;
  final bool isCelebrated;

  Map<String, dynamic> toDatabase() => {
    'milestone_id': milestoneId,
    'partner_id': partnerId,
    'milestone_type': milestoneType,
    'milestone_date': milestoneDate.toIso8601String(),
    'description': description,
    'achieved_at': achievedAt?.toIso8601String(),
    'celebrated': celebrated ? 1 : 0,
    'celebration_data': celebrationData != null
        ? jsonEncode(celebrationData)
        : null,
    'user_id': userId,
    'is_celebrated': isCelebrated ? 1 : 0,
  };

  RelationshipMilestone copyWith({
    final int? milestoneId,
    final int? partnerId,
    final String? milestoneType,
    final DateTime? milestoneDate,
    final String? description,
    final DateTime? achievedAt,
    final bool? celebrated,
    final Map<String, dynamic>? celebrationData,
    final String? userId,
    final bool? isCelebrated,
  }) => RelationshipMilestone(
    milestoneId: milestoneId ?? this.milestoneId,
    partnerId: partnerId ?? this.partnerId,
    milestoneType: milestoneType ?? this.milestoneType,
    milestoneDate: milestoneDate ?? this.milestoneDate,
    description: description ?? this.description,
    achievedAt: achievedAt ?? this.achievedAt,
    celebrated: celebrated ?? this.celebrated,
    celebrationData: celebrationData ?? this.celebrationData,
    userId: userId ?? this.userId,
    isCelebrated: isCelebrated ?? this.isCelebrated,
  );

  /// Check if milestone is upcoming (not yet achieved)
  bool get isUpcoming =>
      achievedAt == null && milestoneDate.isAfter(DateTime.now());

  /// Check if milestone is due (date has passed but not achieved)
  bool get isDue =>
      achievedAt == null && milestoneDate.isBefore(DateTime.now());

  /// Get days until milestone (negative if past)
  int get daysUntil => milestoneDate.difference(DateTime.now()).inDays;
}

/// Enum-like class for milestone types
class MilestoneType {
  static const String firstWeek = 'firstWeek';
  static const String oneMonth = 'oneMonth';
  static const String twoMonth = 'twoMonth';
  static const String threeMonth = 'threeMonth';
  static const String fourMonth = 'fourMonth';
  static const String fiveMonth = 'fiveMonth';
  static const String sixMonth = 'sixMonth';
  static const String oneYear = 'oneYear';
  static const String twoYear = 'twoYear';
  static const String threeYear = 'threeYear';
  static const String fiveYear = 'fiveYear';
  static const String tenYear = 'tenYear';
  static const String firstSession = 'firstSession';
  static const String tenthSession = 'tenthSession';
  static const String fiftiethSession = 'fiftiethSession';
  static const String hundredthSession = 'hundredthSession';
  static const String perfectScore = 'perfectScore';
  static const String consistentHigh = 'consistentHigh';
}
