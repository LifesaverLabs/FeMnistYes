// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';

// Project imports:
import 'package:safeword/cubit/consent_history/consent_history_state.dart';
import 'package:safeword/database/drift_database.dart';

class ConsentHistoryCubit extends Cubit<ConsentHistoryState> {
  ConsentHistoryCubit({required this.database})
    : super(const ConsentHistoryState());
  final SafewordDatabase database;

  /// Load consent history for a user
  Future<void> loadHistoryByUser(final String userId) async {
    emit(state.copyWith(isLoading: true, currentUserId: userId));

    try {
      // Load all sessions for the user
      final sessions = await database.getConsentSessionsByUserId(userId);

      // Group sessions by partner
      final groupedSessions = <String, List<SessionWithPartner>>{};
      final standaloneSessions = <ConsentSession>[];

      // Load partner information for sessions
      for (final session in sessions) {
        if (session.currentPartnerId != null) {
          // Load partner info
          final partner =
              await (database.select(database.partners)..where(
                    (final tbl) =>
                        tbl.partnerId.equals(session.currentPartnerId!),
                  ))
                  .getSingleOrNull();

          if (partner != null) {
            final sessionWithPartner = SessionWithPartner(
              session: session,
              partner: partner,
            );

            final partnerName = partner.displayName;
            if (!groupedSessions.containsKey(partnerName)) {
              groupedSessions[partnerName] = [];
            }
            groupedSessions[partnerName]!.add(sessionWithPartner);
          } else {
            standaloneSessions.add(session);
          }
        } else {
          standaloneSessions.add(session);
        }
      }

      // Sort sessions within each group by date descending
      groupedSessions.forEach((_, final sessions) {
        sessions.sort(
          (final a, final b) =>
              b.session.startTime.compareTo(a.session.startTime),
        );
      });

      // Calculate statistics
      final statistics = await _calculateStatistics(sessions);

      emit(
        state.copyWith(
          isLoading: false,
          sessions: sessions,
          groupedSessions: groupedSessions,
          standaloneSessions: standaloneSessions,
          statistics: statistics,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to load consent history: $e',
        ),
      );
    }
  }

  /// Load detailed information for a specific session
  Future<void> loadSessionDetail(final String sessionId) async {
    emit(state.copyWith(isLoading: true));

    try {
      // Load session
      final session = await database.getConsentSession(sessionId);
      if (session == null) {
        // Clear any previously-selected session so a deleted session
        // doesn't linger in state as if still open.
        emit(
          state.copyWith(
            isLoading: false,
            error: 'Session not found',
            clearSelectedSession: true,
          ),
        );
        return;
      }

      // Load safeword events
      final safewordEvents = await database.getSafewordEventsBySession(
        sessionId,
      );

      // Load conflict recordings
      final conflictRecordings = await database.getConflictRecordingsBySession(
        sessionId,
      );

      // Load follow-up data if exists
      SessionFollowupData? followupData;
      if (session.afternoonAfterData != null || session.severityData != null) {
        // Create a temporary follow-up data object from session fields
        followupData = SessionFollowupData(
          followupId: 'temp_${session.sessionId}',
          sessionId: session.sessionId,
          afternoonAfterData: session.afternoonAfterData,
          severityData: session.severityData,
          createdAt: session.createdAt,
        );
      }

      emit(
        state.copyWith(
          isLoading: false,
          selectedSession: session,
          safewordEvents: safewordEvents,
          conflictRecordings: conflictRecordings,
          followupData: followupData,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          error: 'Failed to load session details: $e',
        ),
      );
    }
  }

  /// Filter sessions by date range
  Future<void> filterByDateRange({
    final DateTime? startDate,
    final DateTime? endDate,
  }) async {
    emit(state.copyWith(filterStartDate: startDate, filterEndDate: endDate));

    // Recalculate statistics for filtered sessions
    final statistics = await _calculateStatistics(state.filteredSessions);
    emit(state.copyWith(statistics: statistics));
  }

  /// Filter sessions by consent mode
  Future<void> filterByConsentMode(final String? consentMode) async {
    emit(state.copyWith(filterConsentMode: consentMode));

    // Recalculate statistics for filtered sessions
    final statistics = await _calculateStatistics(state.filteredSessions);
    emit(state.copyWith(statistics: statistics));
  }

  /// Filter sessions by score range
  Future<void> filterByScoreRange({
    final int? minScore,
    final int? maxScore,
  }) async {
    emit(state.copyWith(filterMinScore: minScore, filterMaxScore: maxScore));

    // Recalculate statistics for filtered sessions
    final statistics = await _calculateStatistics(state.filteredSessions);
    emit(state.copyWith(statistics: statistics));
  }

  /// Clear all filters
  Future<void> clearFilters() async {
    emit(state.copyWith(clearFilters: true));

    // Recalculate statistics for all sessions
    final statistics = await _calculateStatistics(state.sessions);
    emit(state.copyWith(statistics: statistics));
  }

  /// Clear selected session
  void clearSelectedSession() {
    emit(
      state.copyWith(
        clearSelectedSession: true,
        safewordEvents: [],
        conflictRecordings: [],
      ),
    );
  }

  /// Delete a session (with confirmation)
  Future<void> deleteSession(final String sessionId) async {
    try {
      // Delete related data first
      await (database.delete(
        database.safewordEvents,
      )..where((final tbl) => tbl.sessionId.equals(sessionId))).go();

      await (database.delete(
        database.conflictRecordings,
      )..where((final tbl) => tbl.sessionId.equals(sessionId))).go();

      // Delete the session
      await (database.delete(
        database.consentSessions,
      )..where((final tbl) => tbl.sessionId.equals(sessionId))).go();

      // Reload history
      if (state.currentUserId != null) {
        await loadHistoryByUser(state.currentUserId!);
      }
    } catch (e) {
      emit(state.copyWith(error: 'Failed to delete session: $e'));
    }
  }

  /// Export session data
  Future<String> exportSessionData(final String sessionId) async {
    try {
      final session = await database.getConsentSession(sessionId);
      if (session == null) {
        throw Exception('Session not found');
      }

      final safewordEvents = await database.getSafewordEventsBySession(
        sessionId,
      );
      final conflictRecordings = await database.getConflictRecordingsBySession(
        sessionId,
      );

      final exportData = {
        'session': {
          'sessionId': session.sessionId,
          'consentMode': session.consentMode,
          'startTime': session.startTime.toIso8601String(),
          'endTime': session.endTime.toIso8601String(),
          'duration': session.durationMs,
          'scores': {
            'initial': session.initialScore,
            'final': session.sessionFinalScore,
            'low': session.sessionLow,
            'userRated': session.userRatedFinalScore,
            'partnerRated': session.partnerRatedFinalScore,
            'timeWeighted': session.timeWeightedScore,
          },
          'notes': session.notes,
        },
        'safewordEvents': safewordEvents
            .map(
              (final e) => {
                'safeword': e.safeword,
                'timestamp': e.timestamp.toIso8601String(),
                'timepoint': e.timepointMs,
                'scoreBefore': e.scoreBefore,
                'scoreAfter': e.scoreAfter,
                'type': e.safewordType,
              },
            )
            .toList(),
        'conflictRecordings': conflictRecordings
            .map(
              (final r) => {
                'displayName': r.displayName,
                'start': r.recordingStart.toIso8601String(),
                'end': r.recordingEnd?.toIso8601String(),
              },
            )
            .toList(),
        'followupData': session.afternoonAfterData != null
            ? {
                'afternoonAfter': jsonDecode(session.afternoonAfterData!),
                'severity': session.severityData != null
                    ? jsonDecode(session.severityData!)
                    : null,
              }
            : null,
      };

      return const JsonEncoder.withIndent('  ').convert(exportData);
    } catch (e) {
      throw Exception('Failed to export session data: $e');
    }
  }

  // Private helper methods

  Future<ConsentHistoryStatistics> _calculateStatistics(
    final List<ConsentSession> sessions,
  ) async {
    if (sessions.isEmpty) {
      return const ConsentHistoryStatistics();
    }

    // Calculate basic statistics
    final totalSessions = sessions.length;
    final totalScore = sessions.fold<int>(
      0,
      (final sum, final s) => sum + s.sessionFinalScore,
    );
    final averageScore = totalScore / totalSessions;

    final totalDuration = sessions.fold<int>(
      0,
      (final sum, final s) => sum + s.durationMs,
    );
    final averageDuration =
        totalDuration / totalSessions / 60000; // Convert to minutes

    // Count consent modes
    final consentModeBreakdown = <String, int>{};
    for (final session in sessions) {
      consentModeBreakdown[session.consentMode] =
          (consentModeBreakdown[session.consentMode] ?? 0) + 1;
    }

    // Count safeword types across all sessions
    int positiveSafewords = 0;
    int yellowSafewords = 0;
    int redSafewords = 0;

    for (final session in sessions) {
      final events = await database.getSafewordEventsBySession(
        session.sessionId,
      );
      for (final event in events) {
        switch (event.safewordType) {
          case 'positive':
            positiveSafewords++;
          case 'yellow':
            yellowSafewords++;
          case 'red':
            redSafewords++;
        }
      }
    }

    // Get date range
    final sortedSessions = sessions.toList()
      ..sort((final a, final b) => a.startTime.compareTo(b.startTime));

    return ConsentHistoryStatistics(
      totalSessions: totalSessions,
      averageScore: averageScore,
      averageDuration: averageDuration,
      positiveSafewordCount: positiveSafewords,
      yellowSafewordCount: yellowSafewords,
      redSafewordCount: redSafewords,
      consentModeBreakdown: consentModeBreakdown,
      firstSessionDate: sortedSessions.first.startTime,
      lastSessionDate: sortedSessions.last.startTime,
    );
  }
}
