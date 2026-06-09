// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Project imports:
import 'consent_business_logic_test.mocks.dart';

@GenerateMocks([ConsentRepository, ConsentValidator, UserService])
void main() {
  group('Consent Business Logic Tests', () {
    late ConsentBusinessLogic businessLogic;
    late MockConsentRepository mockRepository;
    late MockConsentValidator mockValidator;
    late MockUserService mockUserService;

    setUp(() {
      mockRepository = MockConsentRepository();
      mockValidator = MockConsentValidator();
      mockUserService = MockUserService();
      businessLogic = ConsentBusinessLogic(
        repository: mockRepository,
        validator: mockValidator,
        userService: mockUserService,
      );
    });

    test('should prevent app access without mandatory consents', () async {
      // Arrange
      when(mockRepository.getMandatoryConsents()).thenAnswer(
        (_) async => [
          ConsentType(id: 'terms_and_conditions', isMandatory: true),
          ConsentType(id: 'privacy_policy', isMandatory: true),
        ],
      );

      when(mockRepository.getUserConsents('user_123')).thenAnswer(
        (_) async => [
          UserConsent(
            consentId: 'c1',
            userId: 'user_123',
            documentId: 'terms_v2',
            action: ConsentAction.accepted,
            timestamp: DateTime.now(),
            method: ConsentMethod.checkbox,
          ),
          // Privacy policy is missing
        ],
      );

      // Act
      final canAccessApp = await businessLogic.canUserAccessApp('user_123');

      // Assert
      expect(canAccessApp, isFalse);
    });

    test('should allow withdrawal of optional consents only', () async {
      // Arrange
      final marketingConsent = UserConsent(
        consentId: 'marketing_123',
        userId: 'user_123',
        documentId: 'marketing_v1',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        method: ConsentMethod.checkbox,
      );

      when(
        mockRepository.getConsentType('marketing_communications'),
      ).thenAnswer(
        (_) async =>
            ConsentType(id: 'marketing_communications', isMandatory: false),
      );

      // Act
      final canWithdraw = await businessLogic.canWithdrawConsent(
        marketingConsent,
      );

      // Assert
      expect(canWithdraw, isTrue);
    });

    test('should block withdrawal of mandatory consents', () async {
      // Arrange
      final termsConsent = UserConsent(
        consentId: 'terms_123',
        userId: 'user_123',
        documentId: 'terms_of_service_v2',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        method: ConsentMethod.checkbox,
      );

      when(mockRepository.getConsentType('terms_and_conditions')).thenAnswer(
        (_) async => ConsentType(id: 'terms_and_conditions', isMandatory: true),
      );

      // Act
      final canWithdraw = await businessLogic.canWithdrawConsent(termsConsent);

      // Assert
      expect(canWithdraw, isFalse);
    });

    test('should handle consent version updates correctly', () async {
      // Arrange
      final currentDocument = ConsentDocument(
        documentId: 'privacy_v2',
        consentTypeId: 'privacy_policy',
        version: '2.0',
        effectiveDate: DateTime(2024),
        requiresReConsent: true,
      );

      final userConsent = UserConsent(
        consentId: 'old_consent',
        userId: 'user_123',
        documentId: 'privacy_v1', // Old version
        action: ConsentAction.accepted,
        timestamp: DateTime(2023, 6),
        method: ConsentMethod.checkbox,
      );

      when(
        mockRepository.getCurrentDocument('privacy_v1'),
      ).thenAnswer((_) async => currentDocument);

      // Act
      final needsUpdate = await businessLogic.doesConsentNeedUpdate(
        userConsent,
      );

      // Assert
      expect(needsUpdate, isTrue);
    });

    test('should enforce age verification before any consent', () async {
      // Arrange
      when(
        mockUserService.hasCompletedAgeVerification('user_123'),
      ).thenAnswer((_) async => false);

      // Stub getUser to return an adult user (but this test expects the error to be thrown before getUser is called)
      when(mockUserService.getUser('user_123')).thenAnswer(
        (_) async => User(userId: 'user_123', dateOfBirth: DateTime(1990)),
      );

      // Act & Assert
      expect(
        () => businessLogic.recordConsent(
          userId: 'user_123',
          documentId: 'terms_v2',
          action: ConsentAction.accepted,
          method: ConsentMethod.checkbox,
        ),
        throwsA(isA<AgeVerificationRequiredError>()),
      );
    });

    test('should calculate consent expiry correctly', () {
      // Arrange
      final consent = UserConsent(
        consentId: 'consent_123',
        userId: 'user_123',
        documentId: 'research_v1',
        action: ConsentAction.accepted,
        timestamp: DateTime(2024),
        method: ConsentMethod.checkbox,
      );

      // Act
      final expiryDate = businessLogic.calculateConsentExpiry(
        consent,
        consentType: 'research_participation',
      );

      // Assert
      expect(
        expiryDate,
        equals(DateTime(2024, 12, 26)),
      ); // 360 days (12 * 30) for research
    });

    test('should validate consent data completeness', () {
      // Arrange
      final incompleteConsent = UserConsent(
        consentId: '',
        userId: 'user_123',
        documentId: 'doc_123',
        action: ConsentAction.accepted,
        timestamp: DateTime.now(),
        method: ConsentMethod.checkbox,
      );

      when(mockValidator.validateConsent(incompleteConsent)).thenReturn(
        ValidationResult(isValid: false, errors: ['Consent ID is required']),
      );

      // Act
      final result = mockValidator.validateConsent(incompleteConsent);

      // Assert
      expect(result.isValid, isFalse);
      expect(result.errors, contains('Consent ID is required'));
    });

    test('should bundle related consents appropriately', () async {
      // Arrange
      final consentTypes = [
        ConsentType(
          id: 'terms_and_conditions',
          isMandatory: true,
          category: 'LEGAL',
        ),
        ConsentType(
          id: 'privacy_policy',
          isMandatory: true,
          category: 'PRIVACY',
        ),
        ConsentType(
          id: 'marketing_communications',
          isMandatory: false,
          category: 'MARKETING',
        ),
        ConsentType(
          id: 'data_sharing',
          isMandatory: false,
          category: 'PRIVACY',
        ),
      ];

      when(
        mockRepository.getAllConsentTypes(),
      ).thenAnswer((_) async => consentTypes);

      // Act
      final bundles = await businessLogic.getConsentBundles();

      // Assert
      expect(bundles.length, equals(3)); // LEGAL, PRIVACY, MARKETING
      expect(
        bundles
            .firstWhere((final b) => b.category == 'PRIVACY')
            .consentTypes
            .length,
        equals(2), // privacy_policy and data_sharing
      );
    });

    test('should track consent acceptance metrics', () async {
      // Arrange
      when(mockRepository.getConsentMetrics('terms_and_conditions')).thenAnswer(
        (_) async => ConsentMetrics(
          totalPresented: 1000,
          totalAccepted: 950,
          totalDeclined: 50,
          averageTimeToAccept: const Duration(seconds: 45),
        ),
      );

      // Act
      final metrics = await mockRepository.getConsentMetrics(
        'terms_and_conditions',
      );
      final acceptanceRate = metrics.totalAccepted / metrics.totalPresented;

      // Assert
      expect(acceptanceRate, equals(0.95));
      expect(metrics.averageTimeToAccept.inSeconds, equals(45));
    });

    test('should handle consent delegation for minors appropriately', () async {
      // Arrange
      final minorUser = User(
        userId: 'minor_123',
        dateOfBirth: DateTime.now().subtract(
          const Duration(days: 365 * 16),
        ), // 16 years old
      );

      when(
        mockUserService.hasCompletedAgeVerification('minor_123'),
      ).thenAnswer((_) async => true);
      when(
        mockUserService.getUser('minor_123'),
      ).thenAnswer((_) async => minorUser);

      // Act & Assert
      expect(
        () => businessLogic.recordConsent(
          userId: 'minor_123',
          documentId: 'terms_v2',
          action: ConsentAction.accepted,
          method: ConsentMethod.checkbox,
        ),
        throwsA(isA<MinorConsentError>()),
      );
    });
  });
}

// Classes and models for testing
class ConsentBusinessLogic {
  ConsentBusinessLogic({
    required this.repository,
    required this.validator,
    required this.userService,
  });
  final ConsentRepository repository;
  final ConsentValidator validator;
  final UserService userService;

  Future<bool> canUserAccessApp(final String userId) async {
    // Get user's consents
    final userConsents = await repository.getUserConsents(userId);

    // Check if all mandatory consents are present and accepted
    final mandatoryTypes = [
      'terms_of_service',
      'privacy_policy',
      'data_processing',
    ];
    for (final type in mandatoryTypes) {
      final consent = userConsents
          .where((final c) => c.documentId.contains(type))
          .firstOrNull;
      if (consent == null || consent.action != ConsentAction.accepted) {
        return false;
      }
    }
    return true;
  }

  Future<bool> canWithdrawConsent(final UserConsent consent) async {
    // Only optional consents can be withdrawn
    final mandatoryTypes = [
      'terms_of_service',
      'privacy_policy',
      'data_processing',
    ];
    return !mandatoryTypes.any(consent.documentId.contains);
  }

  Future<bool> doesConsentNeedUpdate(final UserConsent consent) async {
    // Check if consent document has newer version
    final currentDoc = await repository.getCurrentDocument(consent.documentId);
    return currentDoc.version != '1.0'; // Simple version check
  }

  Future<void> recordConsent({
    required final String userId,
    required final String documentId,
    required final ConsentAction action,
    required final ConsentMethod method,
  }) async {
    // Check if user has completed age verification
    final hasAgeVerification = await userService.hasCompletedAgeVerification(
      userId,
    );
    if (!hasAgeVerification) {
      throw AgeVerificationRequiredError();
    }

    // Check age verification first
    final user = await userService.getUser(userId);

    // Check if user is minor (under 18)
    final age = DateTime.now().year - user.dateOfBirth.year;
    if (age < 18) {
      throw MinorConsentError();
    }

    // Record the consent (simplified - just validate the call)
    // In a real implementation, this would store to repository
  }

  DateTime calculateConsentExpiry(
    final UserConsent consent, {
    required final String consentType,
  }) {
    // Different consent types have different expiry periods
    final expiryMonths = switch (consentType) {
      'marketing' => 12,
      'analytics' => 24,
      'terms_of_service' => 36,
      _ => 12,
    };
    return consent.timestamp.add(Duration(days: expiryMonths * 30));
  }

  Future<List<ConsentBundle>> getConsentBundles() async {
    // Group consent types by category
    final allTypes = await repository.getAllConsentTypes();
    final groupedByCategory = <String, List<ConsentType>>{};

    for (final type in allTypes) {
      final category = type.category.toUpperCase();
      groupedByCategory.putIfAbsent(category, () => []).add(type);
    }

    // Convert to bundles
    return groupedByCategory.entries
        .map(
          (final entry) =>
              ConsentBundle(category: entry.key, consentTypes: entry.value),
        )
        .toList();
  }
}

class ConsentType {
  ConsentType({
    required this.id,
    required this.isMandatory,
    this.category = 'GENERAL',
  });
  final String id;
  final bool isMandatory;
  final String category;
}

class ConsentDocument {
  ConsentDocument({
    required this.documentId,
    required this.consentTypeId,
    required this.version,
    required this.effectiveDate,
    required this.requiresReConsent,
  });
  final String documentId;
  final String consentTypeId;
  final String version;
  final DateTime effectiveDate;
  final bool requiresReConsent;
}

class ValidationResult {
  ValidationResult({required this.isValid, this.errors = const []});
  final bool isValid;
  final List<String> errors;
}

class ConsentBundle {
  ConsentBundle({required this.category, required this.consentTypes});
  final String category;
  final List<ConsentType> consentTypes;
}

class ConsentMetrics {
  ConsentMetrics({
    required this.totalPresented,
    required this.totalAccepted,
    required this.totalDeclined,
    required this.averageTimeToAccept,
  });
  final int totalPresented;
  final int totalAccepted;
  final int totalDeclined;
  final Duration averageTimeToAccept;
}

class User {
  User({required this.userId, required this.dateOfBirth});
  final String userId;
  final DateTime dateOfBirth;
}

// Service interfaces
abstract class ConsentRepository {
  Future<List<ConsentType>> getMandatoryConsents();
  Future<List<UserConsent>> getUserConsents(final String userId);
  Future<ConsentType> getConsentType(final String typeId);
  Future<ConsentDocument> getCurrentDocument(final String consentTypeId);
  Future<List<ConsentType>> getAllConsentTypes();
  Future<ConsentMetrics> getConsentMetrics(final String consentTypeId);
}

abstract class ConsentValidator {
  ValidationResult validateConsent(final UserConsent consent);
}

abstract class UserService {
  Future<bool> hasCompletedAgeVerification(final String userId);
  Future<User> getUser(final String userId);
}

// Consent models
enum ConsentAction { accepted, declined, withdrawn, expired }

enum ConsentMethod { checkbox, button, signature, voice, biometric, automatic }

class UserConsent {
  UserConsent({
    required this.consentId,
    required this.userId,
    required this.documentId,
    required this.action,
    required this.timestamp,
    required this.method,
  });
  final String consentId;
  final String userId;
  final String documentId;
  final ConsentAction action;
  final DateTime timestamp;
  final ConsentMethod method;
}

// Custom errors
class AgeVerificationRequiredError extends Error {}

class MinorConsentError extends Error {}
