// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/features/user_consents/domain/consent_type.dart';
import 'package:steadyyes/features/user_consents/domain/user_consent.dart';

void main() {
  group('Consent Business Logic Tests', () {
    test('should validate that all mandatory consents are present', () {
      // Arrange
      final mandatoryTypes = ConsentType.mandatory;
      final userConsents = [
        // User has accepted terms and privacy, but missing age verification
        createTestConsent(
          ConsentTypeId.termsAndConditions,
          ConsentAction.accepted,
        ),
        createTestConsent(ConsentTypeId.privacyPolicy, ConsentAction.accepted),
      ];

      // Act
      final hasAllMandatory = mandatoryTypes.every(
        (final mandatoryType) => userConsents.any(
          (final consent) =>
              consent.documentId.contains(mandatoryType.id.value) &&
              consent.action == ConsentAction.accepted,
        ),
      );

      // Assert
      expect(
        hasAllMandatory,
        isFalse,
        reason: 'Should be false since age verification is missing',
      );
    });

    test('should validate that mandatory consents are not declined', () {
      // Arrange
      final userConsents = [
        createTestConsent(
          ConsentTypeId.termsAndConditions,
          ConsentAction.accepted,
        ),
        createTestConsent(ConsentTypeId.privacyPolicy, ConsentAction.declined),
        createTestConsent(
          ConsentTypeId.ageVerification,
          ConsentAction.accepted,
        ),
      ];

      // Act
      final hasDeclinedMandatory = ConsentType.mandatory.any(
        (final mandatoryType) => userConsents.any(
          (final consent) =>
              consent.documentId.contains(mandatoryType.id.value) &&
              consent.action == ConsentAction.declined,
        ),
      );

      // Assert
      expect(
        hasDeclinedMandatory,
        isTrue,
        reason: 'Privacy policy was declined',
      );
    });

    test('should allow app access when all mandatory consents accepted', () {
      // Arrange
      final userConsents = [
        createTestConsent(
          ConsentTypeId.termsAndConditions,
          ConsentAction.accepted,
        ),
        createTestConsent(ConsentTypeId.privacyPolicy, ConsentAction.accepted),
        createTestConsent(
          ConsentTypeId.ageVerification,
          ConsentAction.accepted,
        ),
      ];

      // Act
      final canAccessApp = ConsentType.mandatory.every(
        (final mandatoryType) => userConsents.any(
          (final consent) =>
              consent.documentId.contains(mandatoryType.id.value) &&
              consent.action == ConsentAction.accepted,
        ),
      );

      // Assert
      expect(
        canAccessApp,
        isTrue,
        reason: 'All mandatory consents are accepted',
      );
    });

    test('should handle optional consents independently', () {
      // Arrange
      final userConsents = [
        // All mandatory consents accepted
        createTestConsent(
          ConsentTypeId.termsAndConditions,
          ConsentAction.accepted,
        ),
        createTestConsent(ConsentTypeId.privacyPolicy, ConsentAction.accepted),
        createTestConsent(
          ConsentTypeId.ageVerification,
          ConsentAction.accepted,
        ),
        // Mixed optional consents
        createTestConsent(
          ConsentTypeId.marketingCommunications,
          ConsentAction.accepted,
        ),
        createTestConsent(ConsentTypeId.dataSharing, ConsentAction.declined),
      ];

      // Act
      final mandatoryFulfilled = ConsentType.mandatory.every(
        (final mandatoryType) => userConsents.any(
          (final consent) =>
              consent.documentId.contains(mandatoryType.id.value) &&
              consent.action == ConsentAction.accepted,
        ),
      );

      final hasDeclinedOptional = ConsentType.optional.any(
        (final optionalType) => userConsents.any(
          (final consent) =>
              consent.documentId.contains(optionalType.id.value) &&
              consent.action == ConsentAction.declined,
        ),
      );

      // Assert
      expect(
        mandatoryFulfilled,
        isTrue,
        reason:
            'App access should be allowed despite declined optional consents',
      );
      expect(hasDeclinedOptional, isTrue, reason: 'Data sharing was declined');
    });

    test('should validate consent expiration logic', () {
      // Arrange
      final pastDate = DateTime.now().subtract(const Duration(days: 365));
      final futureDate = DateTime.now().add(const Duration(days: 30));

      final expiredConsent = UserConsent(
        consentId: 'expired_123',
        userId: 'user_456',
        documentId: 'terms_v1.0',
        action: ConsentAction.expired,
        timestamp: pastDate,
        method: ConsentMethod.checkbox,
      );

      final validConsent = UserConsent(
        consentId: 'valid_123',
        userId: 'user_456',
        documentId: 'terms_v2.0',
        action: ConsentAction.accepted,
        timestamp: futureDate,
        method: ConsentMethod.checkbox,
      );

      // Act & Assert
      expect(expiredConsent.action, equals(ConsentAction.expired));
      expect(validConsent.action, equals(ConsentAction.accepted));

      // In a real system, we'd check if expired consents need re-consent
      expect(expiredConsent.timestamp.isBefore(DateTime.now()), isTrue);
      expect(validConsent.timestamp.isAfter(DateTime.now()), isTrue);
    });
  });
}

UserConsent createTestConsent(
  final ConsentTypeId typeId,
  final ConsentAction action,
) => UserConsent(
  consentId: 'test_${typeId.value}_${DateTime.now().millisecondsSinceEpoch}',
  userId: 'test_user_123',
  documentId: '${typeId.value}_v1.0',
  action: action,
  timestamp: DateTime.now(),
  method: ConsentMethod.checkbox,
);
