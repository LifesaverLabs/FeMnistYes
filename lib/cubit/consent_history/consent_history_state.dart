// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:equatable/equatable.dart';
import 'package:steadyyes/database/drift_database.dart';

/// Statistics for consent history
class ConsentHistoryStatistics {

  const ConsentHistoryStatistics({
    this.totalSessions = 0,
    this.averageScore = 0.0,
    this.averageDuration = 0.0,
    this.positiveSafewordCount = 0,
    this.yellowSafewordCount = 0,
    this.redSafewordCount = 0,
    this.consentModeBreakdown = const {},
    this.firstSessionDate,
    this.lastSessionDate,
  });
  final int totalSessions;
  final double averageScore;
  final double averageDuration;
  final int positiveSafewordCount;
  final int yellowSafewordCount;
  final int redSafewordCount;
  final Map<String, int> consentModeBreakdown;
  final DateTime? firstSessionDate;
  final DateTime? lastSessionDate;

  ConsentHistoryStatistics copyWith({
    final int? totalSessions,
    final double? averageScore,
    final double? averageDuration,
    final int? positiveSafewordCount,
    final int? yellowSafewordCount,
    final int? redSafewordCount,
    final Map<String, int>? consentModeBreakdown,
    final DateTime? firstSessionDate,
    final DateTime? lastSessionDate,
  }) => ConsentHistoryStatistics(
      totalSessions: totalSessions ?? this.totalSessions,
      averageScore: averageScore ?? this.averageScore,
      averageDuration: averageDuration ?? this.averageDuration,
      positiveSafewordCount:
          positiveSafewordCount ?? this.positiveSafewordCount,
      yellowSafewordCount: yellowSafewordCount ?? this.yellowSafewordCount,
      redSafewordCount: redSafewordCount ?? this.redSafewordCount,
      consentModeBreakdown: consentModeBreakdown ?? this.consentModeBreakdown,
      firstSessionDate: firstSessionDate ?? this.firstSessionDate,
      lastSessionDate: lastSessionDate ?? this.lastSessionDate,
    );
}

/// Session with partner information
class SessionWithPartner {

  SessionWithPartner({required this.session, this.partner})
    : displayName = partner?.displayName ?? 'Standalone Session';
  final ConsentSession session;
  final Partner? partner;
  final String displayName;
}

/// State for consent history management
class ConsentHistoryState extends Equatable {

  const ConsentHistoryState({
    this.isLoading = true,
    this.currentUserId,
    this.sessions = const [],
    this.groupedSessions = const {},
    this.standaloneSessions = const [],
    this.selectedSession,
    this.safewordEvents = const [],
    this.conflictRecordings = const [],
    this.followupData,
    this.statistics = const ConsentHistoryStatistics(),
    this.filterStartDate,
    this.filterEndDate,
    this.filterConsentMode,
    this.filterMinScore,
    this.filterMaxScore,
    this.error,
  });
  final bool isLoading;
  final String? currentUserId;
  final List<ConsentSession> sessions;
  final Map<String, List<SessionWithPartner>> groupedSessions;
  final List<ConsentSession> standaloneSessions;
  final ConsentSession? selectedSession;
  final List<SafewordEventRecord> safewordEvents;
  final List<ConflictRecording> conflictRecordings;
  final SessionFollowupData? followupData;
  final ConsentHistoryStatistics statistics;
  final DateTime? filterStartDate;
  final DateTime? filterEndDate;
  final String? filterConsentMode;
  final int? filterMinScore;
  final int? filterMaxScore;
  final String? error;

  ConsentHistoryState copyWith({
    final bool? isLoading,
    final String? currentUserId,
    final List<ConsentSession>? sessions,
    final Map<String, List<SessionWithPartner>>? groupedSessions,
    final List<ConsentSession>? standaloneSessions,
    final ConsentSession? selectedSession,
    final List<SafewordEventRecord>? safewordEvents,
    final List<ConflictRecording>? conflictRecordings,
    final SessionFollowupData? followupData,
    final ConsentHistoryStatistics? statistics,
    final DateTime? filterStartDate,
    final DateTime? filterEndDate,
    final String? filterConsentMode,
    final int? filterMinScore,
    final int? filterMaxScore,
    final String? error,
    final bool clearSelectedSession = false,
    final bool clearFilters = false,
  }) => ConsentHistoryState(
      isLoading: isLoading ?? this.isLoading,
      currentUserId: currentUserId ?? this.currentUserId,
      sessions: sessions ?? this.sessions,
      groupedSessions: groupedSessions ?? this.groupedSessions,
      standaloneSessions: standaloneSessions ?? this.standaloneSessions,
      selectedSession: clearSelectedSession
          ? null
          : (selectedSession ?? this.selectedSession),
      safewordEvents: safewordEvents ?? this.safewordEvents,
      conflictRecordings: conflictRecordings ?? this.conflictRecordings,
      followupData: followupData ?? this.followupData,
      statistics: statistics ?? this.statistics,
      filterStartDate: clearFilters
          ? null
          : (filterStartDate ?? this.filterStartDate),
      filterEndDate: clearFilters
          ? null
          : (filterEndDate ?? this.filterEndDate),
      filterConsentMode: clearFilters
          ? null
          : (filterConsentMode ?? this.filterConsentMode),
      filterMinScore: clearFilters
          ? null
          : (filterMinScore ?? this.filterMinScore),
      filterMaxScore: clearFilters
          ? null
          : (filterMaxScore ?? this.filterMaxScore),
      error: error,
    );

  /// Get filtered sessions based on current filter criteria
  List<ConsentSession> get filteredSessions {
    var filtered = sessions;

    if (filterStartDate != null || filterEndDate != null) {
      filtered = filtered.where((final session) {
        if (filterStartDate != null &&
            session.startTime.isBefore(filterStartDate!)) {
          return false;
        }
        if (filterEndDate != null &&
            session.startTime.isAfter(filterEndDate!)) {
          return false;
        }
        return true;
      }).toList();
    }

    if (filterConsentMode != null) {
      filtered = filtered
          .where((final s) => s.consentMode == filterConsentMode)
          .toList();
    }

    if (filterMinScore != null || filterMaxScore != null) {
      filtered = filtered.where((final session) {
        if (filterMinScore != null &&
            session.sessionFinalScore < filterMinScore!) {
          return false;
        }
        if (filterMaxScore != null &&
            session.sessionFinalScore > filterMaxScore!) {
          return false;
        }
        return true;
      }).toList();
    }

    return filtered;
  }

  @override
  List<Object?> get props => [
    isLoading,
    currentUserId,
    sessions,
    groupedSessions,
    standaloneSessions,
    selectedSession,
    safewordEvents,
    conflictRecordings,
    followupData,
    statistics,
    filterStartDate,
    filterEndDate,
    filterConsentMode,
    filterMinScore,
    filterMaxScore,
    error,
  ];
}
