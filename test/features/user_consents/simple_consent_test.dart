// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/features/user_consents/domain/consent_document.dart';
import 'package:steadyyes/features/user_consents/domain/consent_type.dart';
import 'package:steadyyes/features/user_consents/domain/user_consent.dart';

void main() {
  group('Consent Domain Tests', () {
    test('should create user consent with all required fields', () {
      // Arrange
      final timestamp = DateTime.now();

      // Act
      final consent = UserConsent(
        consentId: 'test_123',
        userId: 'user_456',
        documentId: 'doc_789',
        action: ConsentAction.accepted,
        timestamp: timestamp,
        method: ConsentMethod.checkbox,
      );

      // Assert
      expect(consent.consentId, equals('test_123'));
      expect(consent.userId, equals('user_456'));
      expect(consent.documentId, equals('doc_789'));
      expect(consent.action, equals(ConsentAction.accepted));
      expect(consent.timestamp, equals(timestamp));
      expect(consent.method, equals(ConsentMethod.checkbox));
    });

    test('should create consent document with version info', () {
      // Arrange & Act
      final now = DateTime.now();
      final document = ConsentDocument(
        documentId: 'doc_123',
        consentTypeId: ConsentTypeId.termsAndConditions,
        version: '1.0',
        title: 'Terms & Conditions',
        content: 'Test content',
        effectiveDate: now,
        createdAt: now,
      );

      // Assert
      expect(document.documentId, equals('doc_123'));
      expect(document.consentTypeId, equals(ConsentTypeId.termsAndConditions));
      expect(document.version, equals('1.0'));
      expect(document.title, equals('Terms & Conditions'));
      expect(document.content, equals('Test content'));
    });

    test('should validate consent type properties', () {
      // Act
      final termsType = ConsentType.fromId(ConsentTypeId.termsAndConditions);
      final marketingType = ConsentType.fromId(
        ConsentTypeId.marketingCommunications,
      );

      // Assert
      expect(termsType.isMandatory, isTrue);
      expect(termsType.category, equals(ConsentCategory.legal));
      expect(termsType.name, equals('Terms & Conditions'));

      expect(marketingType.isMandatory, isFalse);
      expect(marketingType.category, equals(ConsentCategory.marketing));
      expect(marketingType.name, equals('Marketing Communications'));
    });

    test('should get all mandatory consent types', () {
      // Act
      final mandatory = ConsentType.mandatory;

      // Assert
      expect(mandatory.length, equals(3)); // terms, privacy, age_verification
      expect(mandatory.every((final type) => type.isMandatory), isTrue);

      final typeIds = mandatory.map((final type) => type.id).toList();
      expect(typeIds, contains(ConsentTypeId.termsAndConditions));
      expect(typeIds, contains(ConsentTypeId.privacyPolicy));
      expect(typeIds, contains(ConsentTypeId.ageVerification));
    });

    test('should get all optional consent types', () {
      // Act
      final optional = ConsentType.optional;

      // Assert
      expect(
        optional.length,
        equals(4),
      ); // marketing, data_sharing, research, safety
      expect(optional.every((final type) => !type.isMandatory), isTrue);

      final typeIds = optional.map((final type) => type.id).toList();
      expect(typeIds, contains(ConsentTypeId.marketingCommunications));
      expect(typeIds, contains(ConsentTypeId.dataSharing));
      expect(typeIds, contains(ConsentTypeId.researchParticipation));
      expect(typeIds, contains(ConsentTypeId.safetyCommitment));
    });
  });
}
