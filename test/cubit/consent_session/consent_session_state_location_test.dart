// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/cubit/consent_session/consent_session_state.dart';

void main() {
  group('ConsentSessionActive locationId', () {
    test('should include locationId in state', () {
      final state = ConsentSessionActive(
        sessionId: 'test_session_1',
        userId: 'user_1',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 95,
        currentScore: 95,
        sessionLow: 95,
        startTime: DateTime.now(),
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 123,
      );

      expect(state.locationId, equals(123));
    });

    test('should allow null locationId', () {
      final state = ConsentSessionActive(
        sessionId: 'test_session_1',
        userId: 'user_1',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 95,
        currentScore: 95,
        sessionLow: 95,
        startTime: DateTime.now(),
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: null,
      );

      expect(state.locationId, isNull);
    });

    test('should include locationId in props for equality', () {
      final now = DateTime.now();
      final state1 = ConsentSessionActive(
        sessionId: 'test_session_1',
        userId: 'user_1',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 95,
        currentScore: 95,
        sessionLow: 95,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 123,
      );

      final state2 = ConsentSessionActive(
        sessionId: 'test_session_1',
        userId: 'user_1',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 95,
        currentScore: 95,
        sessionLow: 95,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 123,
      );

      final state3 = ConsentSessionActive(
        sessionId: 'test_session_1',
        userId: 'user_1',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 95,
        currentScore: 95,
        sessionLow: 95,
        startTime: now,
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 456,
      );

      expect(state1, equals(state2));
      expect(state1, isNot(equals(state3)));
    });

    test('should preserve locationId in copyWith', () {
      final state = ConsentSessionActive(
        sessionId: 'test_session_1',
        userId: 'user_1',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 95,
        currentScore: 95,
        sessionLow: 95,
        startTime: DateTime.now(),
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 123,
      );

      final updatedState = state.copyWith(currentScore: 90);

      expect(updatedState.locationId, equals(123));
      expect(updatedState.currentScore, equals(90));
    });

    test('should allow updating locationId via copyWith', () {
      final state = ConsentSessionActive(
        sessionId: 'test_session_1',
        userId: 'user_1',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 95,
        currentScore: 95,
        sessionLow: 95,
        startTime: DateTime.now(),
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 123,
      );

      final updatedState = state.copyWith(locationId: 456);

      expect(updatedState.locationId, equals(456));
    });
  });

  group('ConsentSessionEnded locationId', () {
    test('should include locationId in state', () {
      final state = ConsentSessionEnded(
        sessionId: 'test_session_1',
        finalScore: 85,
        initialScore: 95,
        sessionLow: 80,
        duration: const Duration(minutes: 30),
        safewordEvents: const [],
        conflictRecordings: const [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
        locationId: 123,
      );

      expect(state.locationId, equals(123));
    });

    test('should allow null locationId', () {
      final state = ConsentSessionEnded(
        sessionId: 'test_session_1',
        finalScore: 85,
        initialScore: 95,
        sessionLow: 80,
        duration: const Duration(minutes: 30),
        safewordEvents: const [],
        conflictRecordings: const [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
        locationId: null,
      );

      expect(state.locationId, isNull);
    });

    test('should include locationId in props for equality', () {
      final state1 = ConsentSessionEnded(
        sessionId: 'test_session_1',
        finalScore: 85,
        initialScore: 95,
        sessionLow: 80,
        duration: const Duration(minutes: 30),
        safewordEvents: const [],
        conflictRecordings: const [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
        locationId: 123,
      );

      final state2 = ConsentSessionEnded(
        sessionId: 'test_session_1',
        finalScore: 85,
        initialScore: 95,
        sessionLow: 80,
        duration: const Duration(minutes: 30),
        safewordEvents: const [],
        conflictRecordings: const [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
        locationId: 123,
      );

      final state3 = ConsentSessionEnded(
        sessionId: 'test_session_1',
        finalScore: 85,
        initialScore: 95,
        sessionLow: 80,
        duration: const Duration(minutes: 30),
        safewordEvents: const [],
        conflictRecordings: const [],
        consentMode: 'Fast Bystander',
        practiceMode: false,
        locationId: 456,
      );

      expect(state1, equals(state2));
      expect(state1, isNot(equals(state3)));
    });

    test('should handle transition from active to ended with locationId', () {
      final activeState = ConsentSessionActive(
        sessionId: 'test_session_1',
        userId: 'user_1',
        consentMode: 'Fast Bystander',
        practiceMode: false,
        initialScore: 95,
        currentScore: 85,
        sessionLow: 80,
        startTime: DateTime.now().subtract(const Duration(minutes: 30)),
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 123,
      );

      final endedState = ConsentSessionEnded(
        sessionId: activeState.sessionId,
        finalScore: activeState.currentScore,
        initialScore: activeState.initialScore,
        sessionLow: activeState.sessionLow,
        duration: const Duration(minutes: 30),
        safewordEvents: activeState.safewordEvents,
        conflictRecordings: activeState.conflictRecordings,
        consentMode: activeState.consentMode,
        practiceMode: activeState.practiceMode,
        locationId: activeState.locationId,
      );

      expect(endedState.locationId, equals(activeState.locationId));
      expect(endedState.locationId, equals(123));
    });
  });

  group('ConsentSessionState locationId lifecycle', () {
    test('should maintain locationId through session lifecycle', () {
      const testLocationId = 789;

      // 1. Active state with location
      final activeState = ConsentSessionActive(
        sessionId: 'session_lifecycle_test',
        userId: 'user_1',
        consentMode: 'Healthy Consent',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: DateTime.now(),
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: testLocationId,
      );

      expect(activeState.locationId, equals(testLocationId));

      // 2. Update score, location preserved
      final updatedState = activeState.copyWith(currentScore: 95);
      expect(updatedState.locationId, equals(testLocationId));

      // 3. End session, location passed through
      final endedState = ConsentSessionEnded(
        sessionId: updatedState.sessionId,
        finalScore: updatedState.currentScore,
        initialScore: updatedState.initialScore,
        sessionLow: updatedState.sessionLow,
        duration: const Duration(minutes: 45),
        safewordEvents: updatedState.safewordEvents,
        conflictRecordings: updatedState.conflictRecordings,
        consentMode: updatedState.consentMode,
        practiceMode: updatedState.practiceMode,
        locationId: updatedState.locationId,
      );

      expect(endedState.locationId, equals(testLocationId));
    });

    test('should handle session without location', () {
      // Active state without location
      final activeState = ConsentSessionActive(
        sessionId: 'session_no_location',
        userId: 'user_1',
        consentMode: 'Fast Bystander',
        practiceMode: true,
        initialScore: 95,
        currentScore: 95,
        sessionLow: 95,
        startTime: DateTime.now(),
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: null,
      );

      expect(activeState.locationId, isNull);

      // End session without location
      final endedState = ConsentSessionEnded(
        sessionId: activeState.sessionId,
        finalScore: activeState.currentScore,
        initialScore: activeState.initialScore,
        sessionLow: activeState.sessionLow,
        duration: const Duration(minutes: 20),
        safewordEvents: activeState.safewordEvents,
        conflictRecordings: activeState.conflictRecordings,
        consentMode: activeState.consentMode,
        practiceMode: activeState.practiceMode,
        locationId: activeState.locationId,
      );

      expect(endedState.locationId, isNull);
    });

    test('should handle multiple score updates while preserving locationId', () {
      final state1 = ConsentSessionActive(
        sessionId: 'multi_update_test',
        userId: 'user_1',
        consentMode: 'Healthy Consent',
        practiceMode: false,
        initialScore: 100,
        currentScore: 100,
        sessionLow: 100,
        startTime: DateTime.now(),
        safewordEvents: const [],
        conflictRecordings: const [],
        locationId: 555,
      );

      // Multiple updates
      final state2 = state1.copyWith(currentScore: 95, sessionLow: 95);
      final state3 = state2.copyWith(currentScore: 90, sessionLow: 90);
      final state4 = state3.copyWith(currentScore: 85, sessionLow: 85);

      // LocationId should be preserved through all updates
      expect(state1.locationId, equals(555));
      expect(state2.locationId, equals(555));
      expect(state3.locationId, equals(555));
      expect(state4.locationId, equals(555));
    });
  });
}
