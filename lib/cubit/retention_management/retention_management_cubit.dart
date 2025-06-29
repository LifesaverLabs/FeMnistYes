// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:drift/drift.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:steadyyes/cubit/retention_management/retention_management_state.dart';
import 'package:steadyyes/database/drift_database.dart';

class RetentionManagementCubit extends Cubit<RetentionManagementState> {
  RetentionManagementCubit({required this.database})
    : super(const RetentionManagementState());
  final SteadyYesDatabase database;

  /// Load retention preferences for a user
  Future<void> loadRetentionPreferences(final String userId) async {
    emit(state.copyWith(isLoading: true, currentUserId: userId));

    try {
      // Check if user has retention preferences
      final result = await (database.select(
        database.userRetentionPreferences,
      )..where((final tbl) => tbl.userId.equals(userId))).getSingleOrNull();

      if (result != null) {
        // Load existing preferences
        final acknowledgedWarnings = result.privacyAcknowledgments != null
            ? (jsonDecode(result.privacyAcknowledgments!) as List<dynamic>)
                  .map((final e) => e.toString())
                  .toList()
            : <String>[];

        emit(
          state.copyWith(
            isLoading: false,
            globalRetentionPolicy: RetentionPeriod.fromString(
              result.globalRetentionPolicy,
            ),
            sessionMetadataRetention: DataTypeRetention.fromString(
              result.sessionMetadataRetention,
            ),
            safewordEventsRetention: DataTypeRetention.fromString(
              result.safewordEventsRetention,
            ),
            audioRecordingsRetention: DataTypeRetention.fromString(
              result.audioRecordingsRetention,
            ),
            followupDataRetention: DataTypeRetention.fromString(
              result.followupDataRetention,
            ),
            analyticsDataRetention: DataTypeRetention.fromString(
              result.analyticsDataRetention,
            ),
            acknowledgedWarnings: acknowledgedWarnings,
            lastUpdated: result.lastUpdated,
          ),
        );
      } else {
        // Create default preferences
        await _createDefaultPreferences(userId);
      }

      // Load partner overrides
      await _loadPartnerOverrides(userId);
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to load retention preferences: $e',
        ),
      );
    }
  }

  /// Create default preferences for new user
  Future<void> _createDefaultPreferences(final String userId) async {
    await database
        .into(database.userRetentionPreferences)
        .insert(UserRetentionPreferencesCompanion.insert(userId: userId));

    emit(
      state.copyWith(
        isLoading: false,
        globalRetentionPolicy: RetentionPeriod.sixMonths,
        sessionMetadataRetention: DataTypeRetention.sameAsGlobal,
        safewordEventsRetention: DataTypeRetention.sameAsGlobal,
        audioRecordingsRetention: DataTypeRetention.oneMonth,
        followupDataRetention: DataTypeRetention.sameAsGlobal,
        analyticsDataRetention: DataTypeRetention.twelveMonths,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  /// Load partner-specific retention overrides
  Future<void> _loadPartnerOverrides(final String userId) async {
    final relationships =
        await (database.select(database.partnerRelationships)..where(
              (final tbl) =>
                  tbl.userId.equals(userId) & tbl.retentionOverride.isNotNull(),
            ))
            .get();

    final overrides = <String, RetentionPeriod>{};
    for (final rel in relationships) {
      if (rel.retentionOverride != null) {
        overrides[rel.partnerIdentifier] = RetentionPeriod.fromString(
          rel.retentionOverride!,
        );
      }
    }

    emit(state.copyWith(partnerOverrides: overrides));
  }

  /// Update global retention policy
  Future<void> updateGlobalRetentionPolicy(final RetentionPeriod period) async {
    if (state.currentUserId == null) {
      return;
    }

    try {
      // Update in database
      await (database.update(
        database.userRetentionPreferences,
      )..where((final tbl) => tbl.userId.equals(state.currentUserId!))).write(
        UserRetentionPreferencesCompanion(
          globalRetentionPolicy: Value(period.value),
          lastUpdated: Value(DateTime.now()),
        ),
      );

      // Generate privacy warnings
      final warnings = _generatePrivacyWarnings(period);

      emit(
        state.copyWith(
          globalRetentionPolicy: period,
          privacyWarnings: warnings,
          lastUpdated: DateTime.now(),
        ),
      );

      // Recalculate purge dates for all sessions
      await _recalculatePurgeDates();
    } catch (e) {
      emit(state.copyWith(error: 'Failed to update retention policy: $e'));
    }
  }

  /// Update retention for specific data type
  Future<void> updateDataTypeRetention(
    final DataType dataType,
    final DataTypeRetention retention,
  ) async {
    if (state.currentUserId == null) {
      return;
    }

    try {
      UserRetentionPreferencesCompanion update;

      switch (dataType) {
        case DataType.sessionMetadata:
          update = UserRetentionPreferencesCompanion(
            sessionMetadataRetention: Value(retention.value),
            lastUpdated: Value(DateTime.now()),
          );
          emit(state.copyWith(sessionMetadataRetention: retention));
        case DataType.safewordEvents:
          update = UserRetentionPreferencesCompanion(
            safewordEventsRetention: Value(retention.value),
            lastUpdated: Value(DateTime.now()),
          );
          emit(state.copyWith(safewordEventsRetention: retention));
        case DataType.audioRecordings:
          update = UserRetentionPreferencesCompanion(
            audioRecordingsRetention: Value(retention.value),
            lastUpdated: Value(DateTime.now()),
          );
          emit(state.copyWith(audioRecordingsRetention: retention));
        case DataType.followupData:
          update = UserRetentionPreferencesCompanion(
            followupDataRetention: Value(retention.value),
            lastUpdated: Value(DateTime.now()),
          );
          emit(state.copyWith(followupDataRetention: retention));
        case DataType.analyticsData:
          update = UserRetentionPreferencesCompanion(
            analyticsDataRetention: Value(retention.value),
            lastUpdated: Value(DateTime.now()),
          );
          emit(state.copyWith(analyticsDataRetention: retention));
      }

      await (database.update(database.userRetentionPreferences)
            ..where((final tbl) => tbl.userId.equals(state.currentUserId!)))
          .write(update);
    } catch (e) {
      emit(state.copyWith(error: 'Failed to update data type retention: $e'));
    }
  }

  /// Update partner-specific retention override
  Future<void> updatePartnerRetentionOverride(
    final String partnerId,
    final RetentionPeriod? period,
  ) async {
    if (state.currentUserId == null) {
      return;
    }

    try {
      // Update in database
      await (database.update(database.partnerRelationships)..where(
            (final tbl) =>
                tbl.userId.equals(state.currentUserId!) &
                tbl.partnerIdentifier.equals(partnerId),
          ))
          .write(
            PartnerRelationshipsCompanion(
              retentionOverride: Value(period?.value),
            ),
          );

      // Update state
      final newOverrides = Map<String, RetentionPeriod>.from(
        state.partnerOverrides,
      );
      if (period != null) {
        newOverrides[partnerId] = period;
      } else {
        newOverrides.remove(partnerId);
      }

      emit(state.copyWith(partnerOverrides: newOverrides));
    } catch (e) {
      emit(
        state.copyWith(
          error: 'Failed to update partner retention override: $e',
        ),
      );
    }
  }

  /// Calculate purge date based on retention period
  DateTime? calculatePurgeDate(
    final DateTime sessionDate,
    final RetentionPeriod period,
  ) {
    switch (period) {
      case RetentionPeriod.afterReading:
        return sessionDate; // Immediate deletion after viewing
      case RetentionPeriod.twentyFourHours:
        return sessionDate.add(const Duration(days: 1));
      case RetentionPeriod.oneWeek:
        return sessionDate.add(const Duration(days: 7));
      case RetentionPeriod.oneMonth:
        return sessionDate.add(const Duration(days: 30));
      case RetentionPeriod.threeMonths:
        return sessionDate.add(const Duration(days: 90));
      case RetentionPeriod.sixMonths:
        return sessionDate.add(const Duration(days: 180));
      case RetentionPeriod.twelveMonths:
        return sessionDate.add(const Duration(days: 365));
      case RetentionPeriod.indefinite:
        return null; // No purge date
    }
  }

  /// Get effective retention policy considering overrides
  RetentionPeriod getEffectiveRetentionPolicy({
    required final RetentionPeriod globalPolicy,
    final RetentionPeriod? partnerOverride,
    final RetentionPeriod? sessionOverride,
  }) {
    // Session override takes highest precedence
    if (sessionOverride != null) {
      return sessionOverride;
    }
    // Then partner override
    if (partnerOverride != null) {
      return partnerOverride;
    }
    // Finally global policy
    return globalPolicy;
  }

  /// Resolve "same as global" to actual retention period
  RetentionPeriod resolveDataTypeRetention(final DataTypeRetention retention) {
    if (retention == DataTypeRetention.sameAsGlobal) {
      return state.globalRetentionPolicy;
    }
    // Convert data type retention to retention period
    return RetentionPeriod.fromString(retention.value);
  }

  /// Check if retention period requires privacy acknowledgment
  bool requiresPrivacyAcknowledgment(final RetentionPeriod period) =>
      period == RetentionPeriod.afterReading ||
      period == RetentionPeriod.twentyFourHours ||
      period == RetentionPeriod.indefinite;

  /// Acknowledge privacy warnings
  Future<void> acknowledgePrivacyWarnings(final List<String> warnings) async {
    if (state.currentUserId == null) {
      return;
    }

    try {
      final allWarnings = {...state.acknowledgedWarnings, ...warnings}.toList();

      await (database.update(
        database.userRetentionPreferences,
      )..where((final tbl) => tbl.userId.equals(state.currentUserId!))).write(
        UserRetentionPreferencesCompanion(
          privacyAcknowledgments: Value(jsonEncode(allWarnings)),
          lastUpdated: Value(DateTime.now()),
        ),
      );

      emit(
        state.copyWith(
          acknowledgedWarnings: allWarnings,
          privacyWarnings: [], // Clear warnings after acknowledgment
        ),
      );
    } catch (e) {
      emit(state.copyWith(error: 'Failed to acknowledge privacy warnings: $e'));
    }
  }

  /// Mark a session as viewed (for retention tracking)
  Future<void> markSessionViewed(final String sessionId) async {
    try {
      final session = await database.getConsentSession(sessionId);
      if (session == null) {
        return;
      }

      // Update viewed timestamp
      await (database.update(database.consentSessions)
            ..where((final tbl) => tbl.sessionId.equals(sessionId)))
          .write(ConsentSessionsCompanion(viewedAt: Value(DateTime.now())));

      // If retention is "afterReading", schedule immediate purge
      final effectiveRetention = await getSessionRetention(sessionId);
      if (effectiveRetention == RetentionPeriod.afterReading) {
        await (database.update(
          database.consentSessions,
        )..where((final tbl) => tbl.sessionId.equals(sessionId))).write(
          ConsentSessionsCompanion(scheduledPurgeDate: Value(DateTime.now())),
        );
      }
    } catch (e) {
      debugPrint('Failed to mark session as viewed: $e');
    }
  }

  /// Get available insights based on retention period
  List<String> getAvailableInsights(final RetentionPeriod period) {
    final insights = <String>[];

    // Always available
    insights.add('Basic session review');
    insights.add('Individual session scores');

    if (period.index >= RetentionPeriod.oneWeek.index) {
      insights.add('Weekly patterns');
      insights.add('Short-term trends');
    }

    if (period.index >= RetentionPeriod.oneMonth.index) {
      insights.add('Monthly trends');
      insights.add('Consent improvement tracking');
    }

    if (period.index >= RetentionPeriod.threeMonths.index) {
      insights.add('Quarterly analysis');
      insights.add('Relationship patterns');
      insights.add('Seasonal variations');
    }

    if (period.index >= RetentionPeriod.sixMonths.index) {
      insights.add('Semi-annual reports');
      insights.add('Long-term relationship health');
    }

    if (period.index >= RetentionPeriod.twelveMonths.index) {
      insights.add('Annual analysis');
      insights.add('Year-over-year comparisons');
      insights.add('Long-term growth tracking');
    }

    return insights;
  }

  /// Suggest retention period based on usage patterns
  RetentionSuggestion suggestRetentionPeriod(
    final List<ConsentSession> sessions,
  ) {
    if (sessions.isEmpty) {
      return RetentionSuggestion(
        period: RetentionPeriod.sixMonths,
        reason: 'Default recommendation for new users',
        confidenceScore: 0.5,
      );
    }

    // Analyze score trends
    final scores = sessions.map((final s) => s.sessionFinalScore).toList();
    final isImproving = _isImprovingTrend(scores);

    // Check session frequency
    final frequency = _calculateSessionFrequency(sessions);

    if (isImproving && frequency > 2) {
      return RetentionSuggestion(
        period: RetentionPeriod.sixMonths,
        reason:
            'Your consent scores show improvement. Longer retention helps track progress.',
        confidenceScore: 0.8,
      );
    } else if (frequency > 4) {
      return RetentionSuggestion(
        period: RetentionPeriod.threeMonths,
        reason: 'Frequent sessions benefit from quarterly pattern analysis.',
        confidenceScore: 0.7,
      );
    } else {
      return RetentionSuggestion(
        period: RetentionPeriod.oneMonth,
        reason:
            'Monthly retention provides basic insights for your usage pattern.',
        confidenceScore: 0.6,
      );
    }
  }

  /// Get retention warnings for short periods
  List<String> getRetentionWarnings(final RetentionPeriod period) {
    final warnings = <String>[];

    if (period == RetentionPeriod.afterReading) {
      warnings.add(
        'Data deleted immediately after viewing limits all pattern analysis',
      );
      warnings.add('No historical tracking or improvement metrics available');
    } else if (period == RetentionPeriod.twentyFourHours) {
      warnings.add('24-hour retention prevents weekly pattern analysis');
      warnings.add(
        'Limited ability to track consent communication improvement',
      );
    }

    return warnings;
  }

  // Private helper methods

  List<String> _generatePrivacyWarnings(final RetentionPeriod period) {
    final warnings = <String>[];

    if (period == RetentionPeriod.afterReading ||
        period == RetentionPeriod.twentyFourHours) {
      warnings.add(
        'Very short retention (${period.value}) limits pattern analysis and learning opportunities.',
      );
    } else if (period == RetentionPeriod.indefinite) {
      warnings.add(
        'Indefinite retention increases privacy risks. Consider periodic data review.',
      );
    }

    return warnings;
  }

  Future<void> _recalculatePurgeDates() async {
    if (state.currentUserId == null) {
      return;
    }

    // Get all sessions for the user
    final sessions = await database.getConsentSessionsByUserId(
      state.currentUserId!,
    );

    for (final session in sessions) {
      // Determine effective retention
      final partnerOverride = session.currentPartnerId != null
          ? state.partnerOverrides[session.currentPartnerId.toString()]
          : null;
      final sessionOverride = session.retentionOverride != null
          ? RetentionPeriod.fromString(session.retentionOverride!)
          : null;

      final effectivePolicy = getEffectiveRetentionPolicy(
        globalPolicy: state.globalRetentionPolicy,
        partnerOverride: partnerOverride,
        sessionOverride: sessionOverride,
      );

      final purgeDate = calculatePurgeDate(session.endTime, effectivePolicy);

      // Update session with new purge date
      await (database.update(
        database.consentSessions,
      )..where((final tbl) => tbl.sessionId.equals(session.sessionId))).write(
        ConsentSessionsCompanion(scheduledPurgeDate: Value(purgeDate)),
      );
    }
  }

  bool _isImprovingTrend(final List<int> scores) {
    if (scores.length < 3) {
      return false;
    }

    // Simple linear regression
    double sumX = 0, sumY = 0, sumXY = 0, sumX2 = 0;
    for (int i = 0; i < scores.length; i++) {
      sumX += i;
      sumY += scores[i];
      sumXY += i * scores[i];
      sumX2 += i * i;
    }

    final n = scores.length;
    final slope = (n * sumXY - sumX * sumY) / (n * sumX2 - sumX * sumX);

    return slope > 0;
  }

  double _calculateSessionFrequency(final List<ConsentSession> sessions) {
    if (sessions.length < 2) {
      return 0;
    }

    final sortedSessions = sessions.toList()
      ..sort((final a, final b) => a.startTime.compareTo(b.startTime));

    final firstSession = sortedSessions.first.startTime;
    final lastSession = sortedSessions.last.startTime;
    final daysBetween = lastSession.difference(firstSession).inDays;

    if (daysBetween == 0) {
      return sessions.length.toDouble();
    }

    return sessions.length / (daysBetween / 30); // Sessions per month
  }

  /// Load user preferences (alias for loadRetentionPreferences)
  Future<void> loadUserPreferences(final String userId) async {
    await loadRetentionPreferences(userId);
  }

  /// Update global retention policy
  Future<void> updateGlobalRetention(final RetentionPeriod period) async {
    if (state.currentUserId == null) {
      return;
    }

    emit(state.copyWith(isLoading: true));

    try {
      await updateRetentionPolicy(
        globalRetentionPolicy: period,
        sessionMetadataRetention: state.sessionMetadataRetention,
        safewordEventsRetention: state.safewordEventsRetention,
        audioRecordingsRetention: state.audioRecordingsRetention,
        followupDataRetention: state.followupDataRetention,
        analyticsDataRetention: state.analyticsDataRetention,
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  /// Update retention for a specific session
  Future<void> updateSessionRetention(
    final String sessionId,
    final RetentionPeriod period,
  ) async {
    if (state.currentUserId == null) {
      return;
    }

    try {
      // Update session-specific retention
      final newOverrides = Map<String, RetentionPeriod>.from(
        state.sessionOverrides,
      );
      newOverrides[sessionId] = period;

      emit(state.copyWith(sessionOverrides: newOverrides));

      // Recalculate purge date for the session
      await _recalculateSessionPurgeDate(sessionId);
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  /// Get effective retention period for a session
  Future<RetentionPeriod> getSessionRetention(final String sessionId) async {
    try {
      final session = await database.getConsentSession(sessionId);
      if (session == null) {
        return state.globalRetentionPolicy;
      }

      // Check for session-specific override
      if (state.sessionOverrides.containsKey(sessionId)) {
        return state.sessionOverrides[sessionId]!;
      }

      // Check for partner-specific override
      if (session.currentPartnerId != null &&
          state.partnerOverrides.containsKey(
            session.currentPartnerId.toString(),
          )) {
        return state.partnerOverrides[session.currentPartnerId.toString()]!;
      }

      // Return global policy
      return state.globalRetentionPolicy;
    } catch (e) {
      debugPrint('Error getting session retention: $e');
      return state.globalRetentionPolicy;
    }
  }

  /// Recalculate session purge date
  Future<void> _recalculateSessionPurgeDate(final String sessionId) async {
    final session = await database.getConsentSession(sessionId);
    if (session == null) {
      return;
    }

    final effectiveRetention = await getSessionRetention(sessionId);
    final purgeDate = calculatePurgeDate(session.endTime, effectiveRetention);

    await (database.update(database.consentSessions)
          ..where((final tbl) => tbl.sessionId.equals(sessionId)))
        .write(ConsentSessionsCompanion(scheduledPurgeDate: Value(purgeDate)));
  }

  /// Update all retention policies at once
  Future<void> updateRetentionPolicy({
    required final RetentionPeriod globalRetentionPolicy,
    required final DataTypeRetention sessionMetadataRetention,
    required final DataTypeRetention safewordEventsRetention,
    required final DataTypeRetention audioRecordingsRetention,
    required final DataTypeRetention followupDataRetention,
    required final DataTypeRetention analyticsDataRetention,
  }) async {
    if (state.currentUserId == null) {
      return;
    }

    try {
      // Update in database
      await (database.update(
        database.userRetentionPreferences,
      )..where((final tbl) => tbl.userId.equals(state.currentUserId!))).write(
        UserRetentionPreferencesCompanion(
          globalRetentionPolicy: Value(globalRetentionPolicy.value),
          sessionMetadataRetention: Value(sessionMetadataRetention.value),
          safewordEventsRetention: Value(safewordEventsRetention.value),
          audioRecordingsRetention: Value(audioRecordingsRetention.value),
          followupDataRetention: Value(followupDataRetention.value),
          analyticsDataRetention: Value(analyticsDataRetention.value),
          lastUpdated: Value(DateTime.now()),
        ),
      );

      // Generate privacy warnings
      final warnings = _generatePrivacyWarnings(globalRetentionPolicy);

      emit(
        state.copyWith(
          globalRetentionPolicy: globalRetentionPolicy,
          sessionMetadataRetention: sessionMetadataRetention,
          safewordEventsRetention: safewordEventsRetention,
          audioRecordingsRetention: audioRecordingsRetention,
          followupDataRetention: followupDataRetention,
          analyticsDataRetention: analyticsDataRetention,
          privacyWarnings: warnings,
          lastUpdated: DateTime.now(),
        ),
      );

      // Recalculate purge dates for all sessions
      await _recalculatePurgeDates();
    } catch (e) {
      emit(state.copyWith(error: 'Failed to update retention policy: $e'));
    }
  }
}
