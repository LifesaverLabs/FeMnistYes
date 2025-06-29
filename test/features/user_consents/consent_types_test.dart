// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/features/user_consents/domain/consent_type.dart';

void main() {
  group('Consent Types Tests', () {
    test('should correctly identify mandatory consent types', () {
      // Arrange
      final mandatoryTypes = [
        'terms_and_conditions',
        'privacy_policy',
        'age_verification',
      ];

      // Act & Assert
      for (final type in mandatoryTypes) {
        expect(
          ConsentType.fromString(type).isMandatory,
          isTrue,
          reason: '$type should be mandatory',
        );
      }
    });

    test('should correctly identify optional consent types', () {
      // Arrange
      final optionalTypes = [
        'marketing_communications',
        'data_sharing',
        'research_participation',
        'safety_commitment',
      ];

      // Act & Assert
      for (final type in optionalTypes) {
        expect(
          ConsentType.fromString(type).isMandatory,
          isFalse,
          reason: '$type should be optional',
        );
      }
    });

    test('should validate consent type categories', () {
      // Arrange
      final categoryMap = {
        'terms_and_conditions': 'LEGAL',
        'privacy_policy': 'PRIVACY',
        'safety_commitment': 'SAFETY',
        'marketing_communications': 'MARKETING',
        'research_participation': 'RESEARCH',
      };

      // Act & Assert
      categoryMap.forEach((final type, final expectedCategory) {
        final consentType = ConsentType.fromString(type);
        expect(consentType.category.value, equals(expectedCategory));
      });
    });

    test('should throw exception for invalid consent type', () {
      // Act & Assert
      expect(
        () => ConsentType.fromString('invalid_type'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
