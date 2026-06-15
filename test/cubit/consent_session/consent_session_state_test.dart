// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/cubit/consent_session/consent_session_state.dart';
import 'package:safeword/presentation/screens/session_summary/session_summary_screen.dart';

void main() {
  final now = DateTime.now();

  SafewordEvent createTestEvent({
    final String sessionId = 'session-123',
    final String safeword = 'green',
    final int scoreBefore = 100,
    final int score = 90,
  }) => SafewordEvent(
    sessionId: sessionId,
    safeword: safeword,
    timestamp: now,
    timepoint: const Duration(minutes: 5),
    scoreBefore: scoreBefore,
    score: score,
  );

  group('ConflictRecordingData', () {
    test('creates with required fields', () {
      const recording = ConflictRecordingData(
        filePath: '/path/to/recording.wav',
        displayName: 'Recording 1',
      );

      expect(recording.filePath, '/path/to/recording.wav');
      expect(recording.displayName, 'Recording 1');
    });

    test('equality works correctly', () {
      const recording1 = ConflictRecordingData(
        filePath: '/path/a.wav',
        displayName: 'A',
      );
      const recording2 = ConflictRecordingData(
        filePath: '/path/a.wav',
        displayName: 'A',
      );
      const recording3 = ConflictRecordingData(
        filePath: '/path/b.wav',
        displayName: 'B',
      );

      expect(recording1, recording2);
      expect(recording1, isNot(recording3));
    });

    test('hash codes are equal for equal objects', () {
      const recording1 = ConflictRecordingData(
        filePath: '/path/a.wav',
        displayName: 'A',
      );
      const recording2 = ConflictRecordingData(
        filePath: '/path/a.wav',
        displayName: 'A',
      );

      expect(recording1.hashCode, recording2.hashCode);
    });

    test('hash codes differ for different objects', () {
      const recording1 = ConflictRecordingData(
        filePath: '/path/a.wav',
        displayName: 'A',
      );
      const recording2 = ConflictRecordingData(
        filePath: '/path/b.wav',
        displayName: 'B',
      );

      expect(recording1.hashCode, isNot(recording2.hashCode));
    });

    test('handles empty file path', () {
      const recording = ConflictRecordingData(
        filePath: '',
        displayName: 'Empty',
      );
      expect(recording.filePath, isEmpty);
    });

    test('handles empty display name', () {
      const recording = ConflictRecordingData(
        filePath: '/path/to/file.wav',
        displayName: '',
      );
      expect(recording.displayName, isEmpty);
    });
  });

  group('ConsentSessionInitial', () {
    test('can be instantiated', () {
      final state = ConsentSessionInitial();
      expect(state, isA<ConsentSessionState>());
    });

    test('props is empty', () {
      final state = ConsentSessionInitial();
      expect(state.props, isEmpty);
    });

    test('two instances are equal', () {
      final state1 = ConsentSessionInitial();
      final state2 = ConsentSessionInitial();
      expect(state1, state2);
    });
  });

  group('ConsentSessionLoading', () {
    test('can be instantiated', () {
      final state = ConsentSessionLoading();
      expect(state, isA<ConsentSessionState>());
    });

    test('props is empty', () {
      final state = ConsentSessionLoading();
      expect(state.props, isEmpty);
    });

    test('two instances are equal', () {
      final state1 = ConsentSessionLoading();
      final state2 = ConsentSessionLoading();
      expect(state1, state2);
    });
  });

  group('ConsentSessionActive', () {
    test('creates with required fields', () {
      final state = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 90,
        sessionLow: 85,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      expect(state.sessionId, 'session-123');
      expect(state.userId, 'user-456');
      expect(state.consentMode, 'Fast Bystander');
      expect(state.practiceMode, false);
      expect(state.initialScore, 100);
      expect(state.currentScore, 90);
      expect(state.sessionLow, 85);
      expect(state.startTime, now);
      expect(state.safewordEvents, isEmpty);
      expect(state.conflictRecordings, isEmpty);
    });

    test('default values for optional fields', () {
      final state = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      expect(state.locationId, null);
      expect(state.isConflictRecording, false);
      expect(state.currentRecordingId, null);
    });

    test('creates with all optional fields', () {
      final state = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Complete Consent',
        practiceMode: true,
        initialScore: 100,
        currentScore: 80,
        sessionLow: 75,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 42,
        isConflictRecording: true,
        currentRecordingId: 5,
      );

      expect(state.locationId, 42);
      expect(state.isConflictRecording, true);
      expect(state.currentRecordingId, 5);
    });

    test('is a ConsentSessionState', () {
      final state = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      expect(state, isA<ConsentSessionState>());
    });

    test('props contains 13 fields', () {
      final state = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      expect(state.props.length, 13);
    });

    test('copyWith updates sessionId', () {
      final original = ConsentSessionActive(
        sessionId: 'session-1',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      final copy = original.copyWith(sessionId: 'session-2');

      expect(copy.sessionId, 'session-2');
      expect(original.sessionId, 'session-1');
    });

    test('copyWith updates currentScore', () {
      final original = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      final copy = original.copyWith(currentScore: 75);

      expect(copy.currentScore, 75);
      expect(original.currentScore, 100);
    });

    test('copyWith updates sessionLow', () {
      final original = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      final copy = original.copyWith(sessionLow: 50);

      expect(copy.sessionLow, 50);
      expect(original.sessionLow, 100);
    });

    test('copyWith updates safewordEvents', () {
      final original = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      final events = [createTestEvent()];
      final copy = original.copyWith(safewordEvents: events);

      expect(copy.safewordEvents.length, 1);
      expect(original.safewordEvents, isEmpty);
    });

    test('copyWith updates conflictRecordings', () {
      final original = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      const recordings = [
        ConflictRecordingData(
          filePath: '/path/recording.wav',
          displayName: 'Recording',
        ),
      ];
      final copy = original.copyWith(conflictRecordings: recordings);

      expect(copy.conflictRecordings.length, 1);
      expect(original.conflictRecordings, isEmpty);
    });

    test('copyWith updates isConflictRecording', () {
      final original = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      final copy = original.copyWith(isConflictRecording: true);

      expect(copy.isConflictRecording, true);
      expect(original.isConflictRecording, false);
    });

    test('copyWith preserves other fields', () {
      final original = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Complete Consent',
        practiceMode: true,
        initialScore: 200,
        currentScore: 180,
        sessionLow: 150,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 99,
      );

      final copy = original.copyWith(currentScore: 170);

      expect(copy.currentScore, 170);
      expect(copy.sessionId, 'session-123');
      expect(copy.consentMode, 'Complete Consent');
      expect(copy.practiceMode, true);
      expect(copy.initialScore, 200);
      expect(copy.sessionLow, 150);
      expect(copy.locationId, 99);
    });

    test('two states with same values are equal', () {
      final state1 = ConsentSessionActive(
        sessionId: 'same',
        userId: 'user',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );
      final state2 = ConsentSessionActive(
        sessionId: 'same',
        userId: 'user',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      expect(state1, state2);
    });
  });

  group('ConsentSessionEnded', () {
    test('creates with required fields', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 85,
        initialScore: 100,
        sessionLow: 75,
        duration: Duration(minutes: 30),
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Healthy Consent',
        practiceMode: false,
      );

      expect(state.sessionId, 'session-123');
      expect(state.finalScore, 85);
      expect(state.initialScore, 100);
      expect(state.sessionLow, 75);
      expect(state.duration, const Duration(minutes: 30));
      expect(state.consentMode, 'Healthy Consent');
      expect(state.practiceMode, false);
    });

    test('locationId defaults to null', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration(minutes: 10),
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
      );

      expect(state.locationId, null);
    });

    test('creates with locationId', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration(minutes: 10),
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
        locationId: 42,
      );

      expect(state.locationId, 42);
    });

    test('is a ConsentSessionState', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration.zero,
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
      );

      expect(state, isA<ConsentSessionState>());
    });

    test('props contains 10 fields', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration.zero,
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
      );

      expect(state.props.length, 10);
    });

    test('two states with same values are equal', () {
      const duration = Duration(minutes: 15);

      const state1 = ConsentSessionEnded(
        sessionId: 'same',
        finalScore: 90,
        initialScore: 100,
        sessionLow: 80,
        duration: duration,
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Complete Consent',
        practiceMode: true,
      );
      const state2 = ConsentSessionEnded(
        sessionId: 'same',
        finalScore: 90,
        initialScore: 100,
        sessionLow: 80,
        duration: duration,
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Complete Consent',
        practiceMode: true,
      );

      expect(state1, state2);
    });

    test('states with different sessionIds are not equal', () {
      const state1 = ConsentSessionEnded(
        sessionId: 'session-1',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration.zero,
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
      );
      const state2 = ConsentSessionEnded(
        sessionId: 'session-2',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration.zero,
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
      );

      expect(state1, isNot(state2));
    });
  });

  group('ConsentSessionHistory', () {
    test('creates with empty sessions', () {
      const state = ConsentSessionHistory([]);
      expect(state.sessions, isEmpty);
    });

    test('is a ConsentSessionState', () {
      const state = ConsentSessionHistory([]);
      expect(state, isA<ConsentSessionState>());
    });

    test('props contains sessions', () {
      const state = ConsentSessionHistory([]);
      expect(state.props.length, 1);
      expect(state.props.first, isEmpty);
    });

    test('two states with same sessions are equal', () {
      const state1 = ConsentSessionHistory([]);
      const state2 = ConsentSessionHistory([]);

      expect(state1, state2);
    });
  });

  group('ConsentSessionError', () {
    test('creates with error message', () {
      const state = ConsentSessionError('Something went wrong');
      expect(state.message, 'Something went wrong');
    });

    test('is a ConsentSessionState', () {
      const state = ConsentSessionError('Error');
      expect(state, isA<ConsentSessionState>());
    });

    test('props contains message', () {
      const state = ConsentSessionError('Test error');
      expect(state.props.length, 1);
      expect(state.props.first, 'Test error');
    });

    test('two states with same message are equal', () {
      const state1 = ConsentSessionError('Same error');
      const state2 = ConsentSessionError('Same error');

      expect(state1, state2);
    });

    test('two states with different messages are not equal', () {
      const state1 = ConsentSessionError('Error 1');
      const state2 = ConsentSessionError('Error 2');

      expect(state1, isNot(state2));
    });

    test('handles empty error message', () {
      const state = ConsentSessionError('');
      expect(state.message, isEmpty);
    });

    test('common error messages', () {
      const dbError = ConsentSessionError('Database error');
      const networkError = ConsentSessionError('Network connection failed');
      const authError = ConsentSessionError('Authentication required');

      expect(dbError.message, contains('Database'));
      expect(networkError.message, contains('Network'));
      expect(authError.message, contains('Authentication'));
    });
  });

  group('Consent Mode Values', () {
    test('Fast Bystander mode', () {
      final state = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      expect(state.consentMode, 'Fast Bystander');
    });

    test('Complete Consent mode', () {
      final state = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Complete Consent',
        practiceMode: false,
        initialScore: 200,
        currentScore: 200,
        sessionLow: 200,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      expect(state.consentMode, 'Complete Consent');
    });

    test('Healthy Consent mode', () {
      final state = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Healthy Consent',
        practiceMode: false,
        initialScore: 200,
        currentScore: 200,
        sessionLow: 200,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      expect(state.consentMode, 'Healthy Consent');
    });
  });

  group('Session Scoring Scenarios', () {
    test('perfect session keeps score at initial', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration(minutes: 30),
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
      );

      expect(state.finalScore, state.initialScore);
      expect(state.sessionLow, state.initialScore);
    });

    test('session with score decrease', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 70,
        initialScore: 100,
        sessionLow: 60,
        duration: Duration(minutes: 45),
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Complete Consent',
        practiceMode: false,
      );

      expect(state.finalScore, lessThan(state.initialScore));
      expect(state.sessionLow, lessThan(state.finalScore));
    });

    test('practice mode session', () {
      final state = ConsentSessionActive(
        sessionId: 'session-123',
        userId: 'user-456',
        consentMode: 'Fast Bystander',
        practiceMode: true,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
      );

      expect(state.practiceMode, true);
    });
  });

  group('Duration Handling', () {
    test('zero duration session', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration.zero,
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
      );

      expect(state.duration, Duration.zero);
      expect(state.duration.inSeconds, 0);
    });

    test('short duration session', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration(minutes: 5),
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
      );

      expect(state.duration.inMinutes, 5);
    });

    test('long duration session', () {
      const state = ConsentSessionEnded(
        sessionId: 'session-123',
        finalScore: 100,
        initialScore: 100,
        sessionLow: 100,
        duration: Duration(hours: 2, minutes: 30),
        safewordEvents: [],
        conflictRecordings: [],
        consentMode: 'Complete Consent',
        practiceMode: false,
      );

      expect(state.duration.inMinutes, 150);
      expect(state.duration.inHours, 2);
    });
  });
}
