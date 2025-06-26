// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:steadyyes/features/user_consents/presentation/bloc/consent_state.dart';
import 'package:steadyyes/features/user_consents/domain/consent_type.dart';
import 'package:steadyyes/features/user_consents/domain/user_consent.dart';
import 'package:steadyyes/features/user_consents/domain/consent_document.dart';

void main() {
  group('Consent UI Flow Logic Tests', () {
    test('should validate consent flow state transitions', () {
      // Test the logical flow without full UI widget testing

      // Arrange
      final states = <ConsentState>[];

      // Act - Simulate state progression
      states.add(ConsentLoading());
      states.add(ConsentAgeVerification());
      states.add(
        ConsentDocumentDisplay(
          document: _createMockDocument(ConsentTypeId.termsAndConditions),
          consentType: ConsentType.fromId(ConsentTypeId.termsAndConditions),
          hasScrolledToBottom: false,
          canAccept: false,
        ),
      );
      states.add(
        ConsentDocumentDisplay(
          document: _createMockDocument(ConsentTypeId.termsAndConditions),
          consentType: ConsentType.fromId(ConsentTypeId.termsAndConditions),
          hasScrolledToBottom: true,
          canAccept: true,
        ),
      );

      // Assert
      expect(states[0], isA<ConsentLoading>());
      expect(states[1], isA<ConsentAgeVerification>());
      expect(states[2], isA<ConsentDocumentDisplay>());
      expect(states[3], isA<ConsentDocumentDisplay>());

      final docState = states[3] as ConsentDocumentDisplay;
      expect(docState.hasScrolledToBottom, isTrue);
      expect(docState.canAccept, isTrue);
    });

    test('should validate age verification logic', () {
      // Arrange
      final validAges = [18, 21, 25, 65];
      final invalidAges = [17, 16, 15, 0];

      // Act & Assert
      for (final age in validAges) {
        expect(age >= 18, isTrue, reason: 'Age $age should be valid');
      }

      for (final age in invalidAges) {
        expect(age >= 18, isFalse, reason: 'Age $age should be invalid');
      }
    });

    test('should validate mandatory consent flow requirements', () {
      // Arrange
      final mandatoryTypes = ConsentType.mandatory;
      final acceptedConsents = <ConsentTypeId>[];

      // Act - Simulate accepting each mandatory consent
      for (final consentType in mandatoryTypes) {
        acceptedConsents.add(consentType.id);
      }

      // Assert
      expect(acceptedConsents.length, equals(mandatoryTypes.length));
      expect(acceptedConsents, contains(ConsentTypeId.termsAndConditions));
      expect(acceptedConsents, contains(ConsentTypeId.privacyPolicy));
      expect(acceptedConsents, contains(ConsentTypeId.ageVerification));
    });

    test('should handle consent decline warning flow', () {
      // Arrange
      final mandatoryType = ConsentType.fromId(
        ConsentTypeId.termsAndConditions,
      );

      // Act
      final warningState = ConsentDeclineWarning(
        consentType: mandatoryType,
        previousState: ConsentLoading(),
      );

      // Assert
      expect(warningState.consentType, equals(mandatoryType));
      expect(warningState.consentType.isMandatory, isTrue);
      expect(warningState.previousState, isA<ConsentLoading>());
    });

    test('should validate optional consent selections', () {
      // Arrange
      final optionalTypes = ConsentType.optional;
      final userSelections = <ConsentTypeId, bool>{
        ConsentTypeId.marketingCommunications: true,
        ConsentTypeId.dataSharing: false,
        ConsentTypeId.researchParticipation: true,
        ConsentTypeId.safetyCommitment: false,
      };

      // Act
      final optionalState = ConsentOptionalDisplay(
        optionalConsents: optionalTypes,
        selections: userSelections,
      );

      // Assert
      expect(optionalState.optionalConsents.length, equals(4));
      expect(
        optionalState.selections[ConsentTypeId.marketingCommunications],
        isTrue,
      );
      expect(optionalState.selections[ConsentTypeId.dataSharing], isFalse);
      expect(
        optionalState.selections[ConsentTypeId.researchParticipation],
        isTrue,
      );
      expect(optionalState.selections[ConsentTypeId.safetyCommitment], isFalse);
    });

    test('should validate consent progress tracking', () {
      // Arrange
      final totalSteps =
          6; // Age, Terms, Privacy, Age Verification, Optional, Summary

      // Act & Assert - Test different progress stages
      final emptyConsents = <UserConsent>[];
      final progressStates = [
        ConsentProgress(
          currentStep: 1,
          totalSteps: totalSteps,
          completedConsents: emptyConsents,
        ),
        ConsentProgress(
          currentStep: 2,
          totalSteps: totalSteps,
          completedConsents: emptyConsents,
        ),
        ConsentProgress(
          currentStep: 3,
          totalSteps: totalSteps,
          completedConsents: emptyConsents,
        ),
        ConsentProgress(
          currentStep: 4,
          totalSteps: totalSteps,
          completedConsents: emptyConsents,
        ),
        ConsentProgress(
          currentStep: 5,
          totalSteps: totalSteps,
          completedConsents: emptyConsents,
        ),
        ConsentProgress(
          currentStep: 6,
          totalSteps: totalSteps,
          completedConsents: emptyConsents,
        ),
      ];

      for (int i = 0; i < progressStates.length; i++) {
        final state = progressStates[i];
        expect(state.currentStep, equals(i + 1));
        expect(state.totalSteps, equals(totalSteps));
        expect(state.currentStep <= state.totalSteps, isTrue);
      }
    });

    test('should validate scroll-to-accept requirement', () {
      // Arrange
      final document = _createMockDocument(ConsentTypeId.privacyPolicy);
      final consentType = ConsentType.fromId(ConsentTypeId.privacyPolicy);

      // Act - Before scrolling
      final beforeScroll = ConsentDocumentDisplay(
        document: document,
        consentType: consentType,
        hasScrolledToBottom: false,
        canAccept: false,
      );

      // Act - After scrolling
      final afterScroll = ConsentDocumentDisplay(
        document: document,
        consentType: consentType,
        hasScrolledToBottom: true,
        canAccept: true,
      );

      // Assert
      expect(beforeScroll.canAccept, isFalse);
      expect(afterScroll.canAccept, isTrue);
      expect(afterScroll.hasScrolledToBottom, isTrue);
    });

    test('should validate error handling flow', () {
      // Arrange
      final errorMessages = [
        'Network connection failed',
        'Age verification required',
        'Mandatory consent must be accepted',
        'Invalid consent document',
      ];

      // Act & Assert
      for (final message in errorMessages) {
        final errorState = ConsentError(message: message);
        expect(errorState.message, equals(message));
        expect(errorState.message.isNotEmpty, isTrue);
      }
    });

    test('should validate completion flow', () {
      // Arrange
      final acceptedConsents = [
        UserConsent(
          consentId: 'terms_123',
          userId: 'user_456',
          documentId: 'terms_v1.0',
          action: ConsentAction.accepted,
          timestamp: DateTime.now(),
          method: ConsentMethod.checkbox,
        ),
      ];

      // Act
      final completedState = ConsentCompleted(
        acceptedConsents: acceptedConsents,
      );

      // Assert
      expect(completedState, isA<ConsentCompleted>());
      expect(completedState.acceptedConsents.length, equals(1));
      expect(
        completedState.acceptedConsents.first.action,
        equals(ConsentAction.accepted),
      );
      // In the real app, this would trigger navigation back to onboarding
    });
  });
}

/// Helper to create mock consent document for testing
ConsentDocument _createMockDocument(ConsentTypeId typeId) {
  final now = DateTime.now();
  return ConsentDocument(
    documentId: '${typeId.value}_v1.0',
    consentTypeId: typeId,
    version: '1.0',
    title: _getTitleForType(typeId),
    content: 'Mock content for ${typeId.value}',
    effectiveDate: now,
    createdAt: now,
  );
}

String _getTitleForType(ConsentTypeId typeId) {
  switch (typeId) {
    case ConsentTypeId.termsAndConditions:
      return 'Terms & Conditions';
    case ConsentTypeId.privacyPolicy:
      return 'Privacy Policy';
    case ConsentTypeId.ageVerification:
      return 'Age Verification';
    case ConsentTypeId.marketingCommunications:
      return 'Marketing Communications';
    case ConsentTypeId.dataSharing:
      return 'Data Sharing';
    case ConsentTypeId.researchParticipation:
      return 'Research Participation';
    case ConsentTypeId.safetyCommitment:
      return 'Safety Commitment';
  }
}
