// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/consent_topic_config.dart';

/// Service for managing partner-specific consent configurations
class PartnerConsentConfigService {
  PartnerConsentConfigService({required this.database});

  final SafewordDatabase database;

  /// Load all configurations for a specific partner
  Future<Map<String, ConsentTopicConfig>> loadConfigsForPartner(
    final int partnerId,
  ) async {
    final configs = await (database.select(
      database.partnerConsentConfigs,
    )..where((final c) => c.partnerId.equals(partnerId))).get();

    final configMap = <String, ConsentTopicConfig>{};
    for (final config in configs) {
      configMap[config.topicId] = _configFromRow(config);
    }

    return configMap;
  }

  /// Load configuration for a specific topic
  Future<ConsentTopicConfig?> loadTopicConfig(
    final int partnerId,
    final String topicId,
  ) async {
    final config =
        await (database.select(database.partnerConsentConfigs)..where(
              (final c) =>
                  c.partnerId.equals(partnerId) & c.topicId.equals(topicId),
            ))
            .getSingleOrNull();

    return config != null ? _configFromRow(config) : null;
  }

  /// Save or update a topic configuration
  Future<void> saveTopicConfig(final ConsentTopicConfig config) async {
    final companion = PartnerConsentConfigsCompanion(
      userId: drift.Value(config.userId ?? 'default-user'),
      partnerId: drift.Value(config.partnerId),
      topicId: drift.Value(config.topicId),
      configData: drift.Value(jsonEncode(config.configData)),
      configSummary: drift.Value(config.summary),
      completedAt: drift.Value(config.completedAt),
      scoreContribution: drift.Value(config.scoreContribution),
      version: drift.Value(config.version),
      createdAt: drift.Value(config.createdAt),
      updatedAt: drift.Value(config.updatedAt),
    );

    await database
        .into(database.partnerConsentConfigs)
        .insertOnConflictUpdate(companion);
  }

  /// Clear all configurations for a partner
  Future<void> clearConfigsForPartner(final int partnerId) async {
    await (database.delete(
      database.partnerConsentConfigs,
    )..where((final c) => c.partnerId.equals(partnerId))).go();
  }

  /// Clear a specific topic configuration
  Future<void> clearTopicConfig(
    final int partnerId,
    final String topicId,
  ) async {
    await (database.delete(database.partnerConsentConfigs)..where(
          (final c) =>
              c.partnerId.equals(partnerId) & c.topicId.equals(topicId),
        ))
        .go();
  }

  /// Helper method to convert database row to ConsentTopicConfig
  ConsentTopicConfig _configFromRow(final PartnerConsentConfig row) =>
      ConsentTopicConfig(
        topicId: row.topicId,
        partnerId: row.partnerId,
        configData: jsonDecode(row.configData) as Map<String, dynamic>,
        summary: row.configSummary ?? '',
        completedAt: row.completedAt,
        scoreContribution: row.scoreContribution,
        version: row.version,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  /// Create a snapshot of all configurations for a session
  Future<String> createConfigSnapshot(final int partnerId) async {
    final configs = await loadConfigsForPartner(partnerId);

    final snapshot = <String, dynamic>{};
    for (final entry in configs.entries) {
      snapshot[entry.key] = entry.value.toDatabase();
    }

    return jsonEncode(snapshot);
  }

  /// Load configurations from a snapshot
  Future<Map<String, ConsentTopicConfig>> loadConfigsFromSnapshot(
    final String snapshot,
  ) async {
    final snapshotData = jsonDecode(snapshot) as Map<String, dynamic>;
    final configs = <String, ConsentTopicConfig>{};

    for (final entry in snapshotData.entries) {
      final configData = entry.value as Map<String, dynamic>;
      configs[entry.key] = ConsentTopicConfig.fromDatabase(configData);
    }

    return configs;
  }

  /// Get topics that need refresh based on their refresh interval
  Future<List<String>> getTopicsNeedingRefresh(final int partnerId) async {
    final configs = await loadConfigsForPartner(partnerId);
    final topicsNeedingRefresh = <String>[];

    for (final config in configs.values) {
      if (config.needsRefresh()) {
        topicsNeedingRefresh.add(config.topicId);
      }
    }

    return topicsNeedingRefresh;
  }

  /// Get available topics for a specific consent mode
  Future<List<String>> getAvailableTopics(final String consentMode) async {
    // Get all active topics from the registry
    final topics =
        await (database.select(database.consentTopicRegistries)
              ..where((final t) => t.isEnabled.equals(true))
              ..orderBy([
                (final t) =>
                    drift.OrderingTerm(expression: t.defaultDisplayOrder),
              ]))
            .get();

    // For now, return all topics for all modes (refactoring modes later)
    return topics.map((final t) => t.topicId).toList();
  }
}
