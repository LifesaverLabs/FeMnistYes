// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/presentation/screens/session_summary/session_summary_screen.dart';
import 'consent_session_state.dart';

class ConsentSessionCubit extends Cubit<ConsentSessionState> {
  final SteadyYesDatabase _database;

  ConsentSessionCubit(this._database) : super(ConsentSessionInitial());

  /// Start a new consent session
  Future<void> startSession({
    required String consentMode,
    required bool practiceMode,
    required int initialScore,
    int? locationId,
  }) async {
    try {
      emit(ConsentSessionLoading());

      // Get current user ID
      final userId = await _database.getCurrentUserId();
      if (userId == null) {
        emit(ConsentSessionError('No user found. Please log in first.'));
        return;
      }

      // Generate session ID
      final sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
      final startTime = DateTime.now();

      // Create session in database
      final sessionCompanion = ConsentSessionsCompanion.insert(
        sessionId: sessionId,
        userId: userId,
        consentMode: consentMode,
        practiceMode: Value(practiceMode),
        initialScore: initialScore,
        sessionFinalScore: initialScore, // Will be updated when session ends
        sessionLow: initialScore,
        startTime: startTime,
        endTime: startTime, // Will be updated when session ends
        durationMs: 0, // Will be calculated when session ends
        locationId: Value(locationId),
      );

      await _database.insertConsentSession(sessionCompanion);

      // Load any existing conflict recordings for this session
      final existingRecordings = await _database.getConflictRecordingsBySession(
        sessionId,
      );
      final conflictRecordingData = existingRecordings
          .map(
            (r) => ConflictRecordingData(
              filePath: r.filePath,
              displayName: r.displayName,
            ),
          )
          .toList();

      emit(
        ConsentSessionActive(
          sessionId: sessionId,
          userId: userId,
          consentMode: consentMode,
          practiceMode: practiceMode,
          initialScore: initialScore,
          currentScore: initialScore,
          sessionLow: initialScore,
          startTime: startTime,
          safewordEvents: [],
          conflictRecordings: conflictRecordingData,
          locationId: locationId,
        ),
      );

      debugPrint('[ConsentSessionCubit] Session started: $sessionId');
    } catch (e) {
      debugPrint('[ConsentSessionCubit] Failed to start session: $e');

      // Check if this is a database schema issue
      if (e.toString().contains('session_final_score') &&
          e.toString().contains('no column')) {
        emit(
          ConsentSessionError(
            'Database schema needs update. Please clear app data and restart.',
          ),
        );
      } else {
        emit(ConsentSessionError('Failed to start session: $e'));
      }
    }
  }

  /// Record a safeword event during the session
  Future<void> recordSafewordEvent({
    required String safeword,
    required int scoreBefore,
    required int scoreAfter,
    required DateTime timestamp,
    required Duration timepoint,
  }) async {
    final currentState = state;
    if (currentState is! ConsentSessionActive) {
      debugPrint(
        '[ConsentSessionCubit] Cannot record safeword - no active session',
      );
      return;
    }

    try {
      // Determine safeword type based on the safeword
      String? safewordType;
      if (_isPositiveSafeword(safeword)) {
        safewordType = 'positive';
      } else if (_isYellowSafeword(safeword)) {
        safewordType = 'yellow';
      } else if (_isRedSafeword(safeword)) {
        safewordType = 'red';
      }

      // Save to database
      final eventRecord = SafewordEventsCompanion.insert(
        sessionId: currentState.sessionId,
        safeword: safeword,
        timestamp: timestamp,
        timepointMs: timepoint.inMilliseconds,
        scoreBefore: scoreBefore,
        scoreAfter: scoreAfter,
        safewordType: Value(safewordType),
      );

      await _database.insertSafewordEvent(eventRecord);

      // Create SafewordEvent for in-memory tracking
      final safewordEvent = SafewordEvent(
        safeword: safeword,
        timestamp: timestamp,
        timepoint: timepoint,
        scoreBefore: scoreBefore,
        score: scoreAfter,
        sessionId: currentState.sessionId,
      );

      // Update session low if necessary
      final newSessionLow = scoreAfter < currentState.sessionLow
          ? scoreAfter
          : currentState.sessionLow;

      // Emit updated state
      emit(
        currentState.copyWith(
          currentScore: scoreAfter,
          sessionLow: newSessionLow,
          safewordEvents: [...currentState.safewordEvents, safewordEvent],
        ),
      );

      debugPrint(
        '[ConsentSessionCubit] Safeword recorded: $safeword, score: $scoreBefore -> $scoreAfter',
      );
    } catch (e) {
      debugPrint('[ConsentSessionCubit] Failed to record safeword: $e');
    }
  }

  /// Start conflict recording
  Future<void> startConflictRecording(
    String filePath, {
    String? displayName,
  }) async {
    final currentState = state;
    if (currentState is! ConsentSessionActive) return;

    try {
      final recording = ConflictRecordingsCompanion.insert(
        sessionId: currentState.sessionId,
        filePath: filePath,
        displayName: Value(displayName ?? 'Conflict Recording'),
        recordingStart: DateTime.now(),
      );

      final recordingId = await _database.insertConflictRecording(recording);

      emit(
        currentState.copyWith(
          isConflictRecording: true,
          currentRecordingId: recordingId,
        ),
      );

      debugPrint(
        '[ConsentSessionCubit] Conflict recording started: $filePath with name: ${displayName ?? 'Conflict Recording'}',
      );
    } catch (e) {
      debugPrint(
        '[ConsentSessionCubit] Failed to start conflict recording: $e',
      );
    }
  }

  /// End conflict recording
  Future<void> endConflictRecording(int? fileSizeBytes) async {
    final currentState = state;
    if (currentState is! ConsentSessionActive ||
        currentState.currentRecordingId == null)
      return;

    try {
      await _database.updateConflictRecordingEnd(
        currentState.currentRecordingId!,
        DateTime.now(),
        fileSizeBytes,
      );

      // Get updated conflict recordings with display names
      final recordings = await _database.getConflictRecordingsBySession(
        currentState.sessionId,
      );

      emit(
        currentState.copyWith(
          isConflictRecording: false,
          currentRecordingId: null,
          conflictRecordings: recordings
              .map(
                (r) => ConflictRecordingData(
                  filePath: r.filePath,
                  displayName: r.displayName,
                ),
              )
              .toList(),
        ),
      );

      debugPrint('[ConsentSessionCubit] Conflict recording stopped');
    } catch (e) {
      debugPrint('[ConsentSessionCubit] Failed to stop conflict recording: $e');
    }
  }

  /// Update the current score and session low during the session
  void updateSessionScore(int newScore) {
    final currentState = state;
    if (currentState is! ConsentSessionActive) return;

    final oldScore = currentState.currentScore;
    final oldSessionLow = currentState.sessionLow;
    final newSessionLow = newScore < currentState.sessionLow
        ? newScore
        : currentState.sessionLow;

    debugPrint(
      '[ConsentSessionCubit] updateSessionScore: oldScore=$oldScore, newScore=$newScore, oldSessionLow=$oldSessionLow, newSessionLow=$newSessionLow',
    );

    final newState = currentState.copyWith(
      currentScore: newScore,
      sessionLow: newSessionLow,
    );

    debugPrint(
      '[ConsentSessionCubit] Emitting new state with score=${newState.currentScore}, sessionLow=${newState.sessionLow}',
    );
    emit(newState);
  }

  /// End the consent session
  Future<void> endSession() async {
    debugPrint(
      '[ConsentSessionCubit] endSession called, current state: $state',
    );
    final currentState = state;
    if (currentState is! ConsentSessionActive) {
      debugPrint(
        '[ConsentSessionCubit] Cannot end session - not in active state',
      );
      return;
    }

    try {
      final endTime = DateTime.now();
      final duration = endTime.difference(currentState.startTime);

      // Update session in database
      debugPrint(
        '[ConsentSessionCubit] Updating session end - finalScore: ${currentState.currentScore}, sessionLow: ${currentState.sessionLow}',
      );
      await _database.updateConsentSessionEnd(
        currentState.sessionId,
        endTime,
        currentState.currentScore,
        currentState.sessionLow,
        duration.inMilliseconds,
      );

      emit(
        ConsentSessionEnded(
          sessionId: currentState.sessionId,
          finalScore: currentState.currentScore,
          initialScore: currentState.initialScore,
          sessionLow: currentState.sessionLow,
          duration: duration,
          safewordEvents: currentState.safewordEvents,
          conflictRecordings: currentState.conflictRecordings,
          consentMode: currentState.consentMode,
          practiceMode: currentState.practiceMode,
        ),
      );

      debugPrint(
        '[ConsentSessionCubit] Session ended: ${currentState.sessionId}',
      );
    } catch (e) {
      emit(ConsentSessionError('Failed to end session: $e'));
    }
  }

  /// Helper methods to categorize safewords
  bool _isPositiveSafeword(String safeword) {
    const positive = [
      'Game on!',
      'Yes! Yes!!',
      'Yes! Yes! Yes!',
      'Green Light',
      'Just Testing!',
    ];
    return positive.contains(safeword);
  }

  bool _isYellowSafeword(String safeword) {
    const yellow = ['Timeout', 'Yellow Light'];
    return yellow.contains(safeword);
  }

  bool _isRedSafeword(String safeword) {
    const red = ['Stop', 'Red Light', 'Red Flag', 'Code Red', 'Drop and Roll!'];
    return red.contains(safeword);
  }

  /// Save recording consents for the current session
  Future<void> saveRecordingConsents(
    bool userConsent,
    bool partnerConsent,
  ) async {
    final currentState = state;
    debugPrint(
      '[ConsentSessionCubit] saveRecordingConsents called with state: ${currentState.runtimeType}',
    );
    if (currentState is! ConsentSessionActive) {
      debugPrint(
        '[ConsentSessionCubit] Cannot save recording consents - no active session. Current state: $currentState',
      );
      return;
    }

    try {
      final timestamp = DateTime.now();

      // Save user consent
      final userConsentRecord = UserConsentsCompanion.insert(
        consentId: 'recording_consent_user_${timestamp.millisecondsSinceEpoch}',
        userId: currentState.userId,
        documentId: 'fast_bystander_recording_consent_v1',
        action: userConsent ? 'ACCEPTED' : 'DECLINED',
        timestamp: timestamp,
        method: 'CHECKBOX',
        deviceInfo: const Value('Flutter Mobile App - Fast Bystander Mode'),
      );

      // Save partner consent (on behalf of partner for this session)
      final partnerConsentRecord = UserConsentsCompanion.insert(
        consentId:
            'recording_consent_partner_${timestamp.millisecondsSinceEpoch}',
        userId: '${currentState.userId}_partner', // Mark as partner consent
        documentId: 'fast_bystander_recording_consent_v1',
        action: partnerConsent ? 'ACCEPTED' : 'DECLINED',
        timestamp: timestamp,
        method: 'CHECKBOX',
        deviceInfo: const Value(
          'Flutter Mobile App - Fast Bystander Mode (Partner)',
        ),
      );

      // Convert companions to entities before inserting
      final userConsentEntity = UserConsent(
        consentId: userConsentRecord.consentId.value,
        userId: userConsentRecord.userId.value,
        documentId: userConsentRecord.documentId.value,
        action: userConsentRecord.action.value,
        timestamp: userConsentRecord.timestamp.value,
        ipAddress: null,
        deviceId: null,
        deviceInfo: userConsentRecord.deviceInfo.value,
        locationLat: null,
        locationLon: null,
        method: userConsentRecord.method.value,
        serverConsentId: null,
        syncStatus: 'PENDING',
        syncAttempts: 0,
        lastSyncAttempt: null,
        syncError: null,
        createdAtLocal: timestamp,
      );

      final partnerConsentEntity = UserConsent(
        consentId: partnerConsentRecord.consentId.value,
        userId: partnerConsentRecord.userId.value,
        documentId: partnerConsentRecord.documentId.value,
        action: partnerConsentRecord.action.value,
        timestamp: partnerConsentRecord.timestamp.value,
        ipAddress: null,
        deviceId: null,
        deviceInfo: partnerConsentRecord.deviceInfo.value,
        locationLat: null,
        locationLon: null,
        method: partnerConsentRecord.method.value,
        serverConsentId: null,
        syncStatus: 'PENDING',
        syncAttempts: 0,
        lastSyncAttempt: null,
        syncError: null,
        createdAtLocal: timestamp,
      );

      await _database.insertUserConsent(userConsentEntity);
      await _database.insertUserConsent(partnerConsentEntity);

      // Add session note about recording consent
      await _database.customStatement(
        'UPDATE consent_sessions SET notes = ? WHERE session_id = ?',
        [
          'Recording consent: User=${userConsent ? 'ACCEPTED' : 'DECLINED'}, Partner=${partnerConsent ? 'ACCEPTED' : 'DECLINED'}',
          currentState.sessionId,
        ],
      );

      debugPrint(
        '[ConsentSessionCubit] Recording consents saved: User=$userConsent, Partner=$partnerConsent',
      );
    } catch (e) {
      debugPrint('[ConsentSessionCubit] Failed to save recording consents: $e');
      // Don't emit error state for consent saving - just log it
    }
  }

  /// Save session summary data (user and partner ratings, condom check, time weighted score)
  Future<void> saveSessionSummaryData({
    required int? userRatedFinalScore,
    required int? partnerRatedFinalScore,
    required String? condomBreakageCheck,
    required double? timeWeightedScore,
  }) async {
    final currentState = state;
    if (currentState is! ConsentSessionActive) {
      debugPrint(
        '[ConsentSessionCubit] Cannot save session summary - no active session',
      );
      return;
    }

    // Delegate to the common method
    await saveSessionSummaryDataById(
      sessionId: currentState.sessionId,
      userRatedFinalScore: userRatedFinalScore,
      partnerRatedFinalScore: partnerRatedFinalScore,
      condomBreakageCheck: condomBreakageCheck,
      timeWeightedScore: timeWeightedScore,
    );
  }

  /// Save session summary data for a specific session ID (used when session is already ended)
  Future<void> saveSessionSummaryDataById({
    required String sessionId,
    required int? userRatedFinalScore,
    required int? partnerRatedFinalScore,
    required String? condomBreakageCheck,
    required double? timeWeightedScore,
  }) async {
    try {
      // Build the update statement dynamically to only update non-null values
      final updates = <String>[];
      final values = <dynamic>[];

      if (userRatedFinalScore != null) {
        updates.add('user_rated_final_score = ?');
        values.add(userRatedFinalScore);
      }

      if (partnerRatedFinalScore != null) {
        updates.add('partner_rated_final_score = ?');
        values.add(partnerRatedFinalScore);
      }

      if (condomBreakageCheck != null) {
        updates.add('condom_breakage_check = ?');
        values.add(condomBreakageCheck);
      }

      if (timeWeightedScore != null) {
        updates.add('time_weighted_score = ?');
        values.add(timeWeightedScore);
      }

      // Only proceed if there's something to update
      if (updates.isEmpty) {
        debugPrint(
          '[ConsentSessionCubit] No session summary data to update for session $sessionId',
        );
        return;
      }

      // Add the session ID as the last parameter for the WHERE clause
      values.add(sessionId);

      // Execute the update
      final sql =
          '''
        UPDATE consent_sessions 
        SET ${updates.join(', ')}
        WHERE session_id = ?
      ''';

      await _database.customStatement(sql, values);

      debugPrint(
        '[ConsentSessionCubit] Session summary data saved for session $sessionId: userScore=$userRatedFinalScore, partnerScore=$partnerRatedFinalScore, condomCheck=$condomBreakageCheck, timeWeighted=$timeWeightedScore',
      );
    } catch (e) {
      debugPrint(
        '[ConsentSessionCubit] Failed to save session summary data for session $sessionId: $e',
      );
    }
  }

  /// Get session history for a user
  Future<void> loadSessionHistory(String userId) async {
    try {
      emit(ConsentSessionLoading());
      final sessions = await _database.getConsentSessionsByUserId(userId);
      emit(ConsentSessionHistory(sessions));
    } catch (e) {
      emit(ConsentSessionError('Failed to load session history: $e'));
    }
  }
}
