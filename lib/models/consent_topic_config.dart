// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';

/// Configuration for a specific consent topic
class ConsentTopicConfig {
  ConsentTopicConfig({
    required this.topicId,
    required this.partnerId,
    required this.configData,
    required this.summary,
    required this.scoreContribution,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.refreshIntervalDays,
    this.isRequired = false,
    this.displayOrder = 100,
    this.userId,
  });

  factory ConsentTopicConfig.fromDatabase(final Map<String, dynamic> data) =>
      ConsentTopicConfig(
        topicId: data['topic_id'] as String,
        partnerId: data['partner_id'] as int,
        configData:
            jsonDecode(data['config_data'] as String) as Map<String, dynamic>,
        summary: data['config_summary'] as String? ?? '',
        completedAt: data['completed_at'] != null
            ? DateTime.parse(data['completed_at'] as String)
            : null,
        scoreContribution: data['score_contribution'] as int? ?? 0,
        version: data['version'] as int? ?? 1,
        createdAt: DateTime.parse(data['created_at'] as String),
        updatedAt: DateTime.parse(data['updated_at'] as String),
        refreshIntervalDays: data['refresh_interval_days'] as int?,
        isRequired: data['is_required'] == 1,
        displayOrder: data['display_order'] as int? ?? 100,
        userId: data['user_id'] as String?,
      );

  final String topicId;
  final int partnerId;
  final Map<String, dynamic> configData;
  final String summary;
  final DateTime? completedAt;
  final int scoreContribution;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? refreshIntervalDays;
  final bool isRequired;
  final int displayOrder;
  final String? userId;

  Map<String, dynamic> toDatabase() => {
    'topic_id': topicId,
    'partner_id': partnerId,
    'config_data': jsonEncode(configData),
    'config_summary': summary,
    'completed_at': completedAt?.toIso8601String(),
    'score_contribution': scoreContribution,
    'version': version,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'refresh_interval_days': refreshIntervalDays,
    'is_required': isRequired ? 1 : 0,
    'display_order': displayOrder,
    'user_id': userId,
  };

  ConsentTopicConfig copyWith({
    final String? topicId,
    final int? partnerId,
    final Map<String, dynamic>? configData,
    final String? summary,
    final DateTime? completedAt,
    final int? scoreContribution,
    final int? version,
    final DateTime? createdAt,
    final DateTime? updatedAt,
    final int? refreshIntervalDays,
    final bool? isRequired,
    final int? displayOrder,
    final String? userId,
  }) => ConsentTopicConfig(
    topicId: topicId ?? this.topicId,
    partnerId: partnerId ?? this.partnerId,
    configData: configData ?? this.configData,
    summary: summary ?? this.summary,
    completedAt: completedAt ?? this.completedAt,
    scoreContribution: scoreContribution ?? this.scoreContribution,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    refreshIntervalDays: refreshIntervalDays ?? this.refreshIntervalDays,
    isRequired: isRequired ?? this.isRequired,
    displayOrder: displayOrder ?? this.displayOrder,
    userId: userId ?? this.userId,
  );

  bool isValid() {
    // Override in specific implementations
    return configData.isNotEmpty;
  }

  bool needsRefresh() {
    if (refreshIntervalDays == null || completedAt == null) {
      return false;
    }

    final daysSinceCompleted = DateTime.now().difference(completedAt!).inDays;
    return daysSinceCompleted >= refreshIntervalDays!;
  }
}
