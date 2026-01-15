// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/features/user_consents/domain/consent_document.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';

void main() {
  final effectiveDate = DateTime(2025, 1, 1);
  final createdAt = DateTime(2024, 12, 15);

  group('ConsentDocument', () {
    group('constructor', () {
      test('creates with required fields', () {
        final document = ConsentDocument(
          documentId: 'doc-123',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Terms and Conditions',
          content: 'These are the terms...',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.documentId, 'doc-123');
        expect(document.consentTypeId, ConsentTypeId.termsAndConditions);
        expect(document.version, '1.0.0');
        expect(document.title, 'Terms and Conditions');
        expect(document.content, 'These are the terms...');
        expect(document.effectiveDate, effectiveDate);
        expect(document.createdAt, createdAt);
      });

      test('defaults isActive to true', () {
        final document = ConsentDocument(
          documentId: 'doc-123',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Terms',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.isActive, true);
      });

      test('defaults requiresReConsent to false', () {
        final document = ConsentDocument(
          documentId: 'doc-123',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Terms',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.requiresReConsent, false);
      });

      test('stores optional summary', () {
        final document = ConsentDocument(
          documentId: 'doc-123',
          consentTypeId: ConsentTypeId.privacyPolicy,
          version: '1.0.0',
          title: 'Privacy Policy',
          content: 'Full privacy policy content...',
          summary: 'We protect your data.',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.summary, 'We protect your data.');
      });

      test('handles null summary', () {
        final document = ConsentDocument(
          documentId: 'doc-123',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Terms',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.summary, isNull);
      });

      test('can set isActive to false', () {
        final document = ConsentDocument(
          documentId: 'doc-123',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Terms',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
          isActive: false,
        );

        expect(document.isActive, false);
      });

      test('can set requiresReConsent to true', () {
        final document = ConsentDocument(
          documentId: 'doc-123',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '2.0.0',
          title: 'Updated Terms',
          content: 'Major changes...',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
          requiresReConsent: true,
        );

        expect(document.requiresReConsent, true);
      });
    });

    group('fromMap factory', () {
      test('creates document from map with all fields', () {
        final map = {
          'document_id': 'doc-456',
          'consent_type_id': 'privacy_policy',
          'version': '2.0.0',
          'title': 'Privacy Policy',
          'content': 'Privacy content here...',
          'summary': 'Summary text',
          'effective_date': '2025-01-01T00:00:00.000',
          'created_at': '2024-12-15T00:00:00.000',
          'is_active': 1,
          'requires_re_consent': 0,
        };

        final document = ConsentDocument.fromMap(map);

        expect(document.documentId, 'doc-456');
        expect(document.consentTypeId, ConsentTypeId.privacyPolicy);
        expect(document.version, '2.0.0');
        expect(document.title, 'Privacy Policy');
        expect(document.content, 'Privacy content here...');
        expect(document.summary, 'Summary text');
        expect(document.isActive, true);
        expect(document.requiresReConsent, false);
      });

      test('creates document with isActive false', () {
        final map = {
          'document_id': 'doc-old',
          'consent_type_id': 'terms_and_conditions',
          'version': '1.0.0',
          'title': 'Old Terms',
          'content': 'Old content',
          'summary': null,
          'effective_date': '2024-01-01T00:00:00.000',
          'created_at': '2023-12-15T00:00:00.000',
          'is_active': 0,
          'requires_re_consent': 0,
        };

        final document = ConsentDocument.fromMap(map);

        expect(document.isActive, false);
      });

      test('creates document with requiresReConsent true', () {
        final map = {
          'document_id': 'doc-major',
          'consent_type_id': 'terms_and_conditions',
          'version': '3.0.0',
          'title': 'Major Update',
          'content': 'Significant changes',
          'summary': null,
          'effective_date': '2025-06-01T00:00:00.000',
          'created_at': '2025-05-15T00:00:00.000',
          'is_active': 1,
          'requires_re_consent': 1,
        };

        final document = ConsentDocument.fromMap(map);

        expect(document.requiresReConsent, true);
      });

      test('parses all consent type ids', () {
        for (final typeId in ConsentTypeId.values) {
          final map = {
            'document_id': 'doc-${typeId.name}',
            'consent_type_id': typeId.value,
            'version': '1.0.0',
            'title': 'Test',
            'content': 'Content',
            'summary': null,
            'effective_date': '2025-01-01T00:00:00.000',
            'created_at': '2024-12-15T00:00:00.000',
            'is_active': 1,
            'requires_re_consent': 0,
          };

          final document = ConsentDocument.fromMap(map);
          expect(document.consentTypeId, typeId);
        }
      });

      test('handles null summary in map', () {
        final map = {
          'document_id': 'doc-no-summary',
          'consent_type_id': 'terms_and_conditions',
          'version': '1.0.0',
          'title': 'Terms',
          'content': 'Content',
          'summary': null,
          'effective_date': '2025-01-01T00:00:00.000',
          'created_at': '2024-12-15T00:00:00.000',
          'is_active': 1,
          'requires_re_consent': 0,
        };

        final document = ConsentDocument.fromMap(map);
        expect(document.summary, isNull);
      });
    });

    group('toMap method', () {
      test('converts document to map with all fields', () {
        final document = ConsentDocument(
          documentId: 'doc-789',
          consentTypeId: ConsentTypeId.ageVerification,
          version: '1.0.0',
          title: 'Age Verification',
          content: 'You must be 18+',
          summary: 'Confirm your age',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
          isActive: true,
          requiresReConsent: false,
        );

        final map = document.toMap();

        expect(map['document_id'], 'doc-789');
        expect(map['consent_type_id'], 'age_verification');
        expect(map['version'], '1.0.0');
        expect(map['title'], 'Age Verification');
        expect(map['content'], 'You must be 18+');
        expect(map['summary'], 'Confirm your age');
        expect(map['is_active'], 1);
        expect(map['requires_re_consent'], 0);
      });

      test('converts isActive false to 0', () {
        final document = ConsentDocument(
          documentId: 'doc-inactive',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Inactive',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
          isActive: false,
        );

        final map = document.toMap();
        expect(map['is_active'], 0);
      });

      test('converts requiresReConsent true to 1', () {
        final document = ConsentDocument(
          documentId: 'doc-reconsent',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '2.0.0',
          title: 'Updated',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
          requiresReConsent: true,
        );

        final map = document.toMap();
        expect(map['requires_re_consent'], 1);
      });

      test('converts null summary to null', () {
        final document = ConsentDocument(
          documentId: 'doc-no-summary',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Terms',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        final map = document.toMap();
        expect(map['summary'], isNull);
      });

      test('converts dates to ISO8601 strings', () {
        final document = ConsentDocument(
          documentId: 'doc-dates',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Terms',
          content: 'Content',
          effectiveDate: DateTime(2025, 6, 15, 10, 30, 0),
          createdAt: DateTime(2025, 5, 1, 8, 0, 0),
        );

        final map = document.toMap();

        expect(map['effective_date'], contains('2025-06-15'));
        expect(map['created_at'], contains('2025-05-01'));
      });
    });

    group('round-trip serialization', () {
      test('fromMap toMap round-trip preserves all data', () {
        final originalMap = {
          'document_id': 'doc-roundtrip',
          'consent_type_id': 'marketing_communications',
          'version': '1.2.3',
          'title': 'Marketing Preferences',
          'content': 'Opt-in to receive updates...',
          'summary': 'Receive promotional emails',
          'effective_date': '2025-03-01T00:00:00.000',
          'created_at': '2025-02-15T12:00:00.000',
          'is_active': 1,
          'requires_re_consent': 0,
        };

        final document = ConsentDocument.fromMap(originalMap);
        final resultMap = document.toMap();

        expect(resultMap['document_id'], originalMap['document_id']);
        expect(resultMap['consent_type_id'], originalMap['consent_type_id']);
        expect(resultMap['version'], originalMap['version']);
        expect(resultMap['title'], originalMap['title']);
        expect(resultMap['content'], originalMap['content']);
        expect(resultMap['summary'], originalMap['summary']);
        expect(resultMap['is_active'], originalMap['is_active']);
        expect(resultMap['requires_re_consent'], originalMap['requires_re_consent']);
      });

      test('constructor toMap round-trip preserves all data', () {
        final document = ConsentDocument(
          documentId: 'doc-constructor',
          consentTypeId: ConsentTypeId.dataSharing,
          version: '2.0.0',
          title: 'Data Sharing Agreement',
          content: 'We may share anonymized data...',
          summary: 'Share data with partners',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
          isActive: true,
          requiresReConsent: true,
        );

        final map = document.toMap();
        final recreated = ConsentDocument.fromMap(map);

        expect(recreated.documentId, document.documentId);
        expect(recreated.consentTypeId, document.consentTypeId);
        expect(recreated.version, document.version);
        expect(recreated.title, document.title);
        expect(recreated.content, document.content);
        expect(recreated.summary, document.summary);
        expect(recreated.isActive, document.isActive);
        expect(recreated.requiresReConsent, document.requiresReConsent);
      });
    });

    group('consent type scenarios', () {
      test('terms and conditions document', () {
        final document = ConsentDocument(
          documentId: 'terms-v1',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Safeword Terms & Conditions',
          content: 'By using Safeword, you agree to...',
          summary: 'Core service agreement',
          effectiveDate: DateTime(2025, 1, 1),
          createdAt: DateTime(2024, 12, 1),
        );

        expect(document.consentTypeId, ConsentTypeId.termsAndConditions);
        expect(document.title, contains('Terms'));
      });

      test('privacy policy document', () {
        final document = ConsentDocument(
          documentId: 'privacy-v1',
          consentTypeId: ConsentTypeId.privacyPolicy,
          version: '1.0.0',
          title: 'Privacy Policy',
          content: 'Your privacy is important to us...',
          effectiveDate: DateTime(2025, 1, 1),
          createdAt: DateTime(2024, 12, 1),
        );

        expect(document.consentTypeId, ConsentTypeId.privacyPolicy);
      });

      test('age verification document', () {
        final document = ConsentDocument(
          documentId: 'age-v1',
          consentTypeId: ConsentTypeId.ageVerification,
          version: '1.0.0',
          title: 'Age Verification',
          content: 'You confirm that you are 18 years or older...',
          effectiveDate: DateTime(2025, 1, 1),
          createdAt: DateTime(2024, 12, 1),
        );

        expect(document.consentTypeId, ConsentTypeId.ageVerification);
      });

      test('research participation document', () {
        final document = ConsentDocument(
          documentId: 'research-v1',
          consentTypeId: ConsentTypeId.researchParticipation,
          version: '1.0.0',
          title: 'Research Participation',
          content: 'Help us improve consent education...',
          effectiveDate: DateTime(2025, 1, 1),
          createdAt: DateTime(2024, 12, 1),
        );

        expect(document.consentTypeId, ConsentTypeId.researchParticipation);
      });
    });

    group('version scenarios', () {
      test('semantic versioning format', () {
        final document = ConsentDocument(
          documentId: 'doc-semver',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '2.1.3',
          title: 'Terms',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.version, '2.1.3');
      });

      test('major version update', () {
        final document = ConsentDocument(
          documentId: 'doc-major',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '3.0.0',
          title: 'Major Update',
          content: 'Significant changes',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
          requiresReConsent: true,
        );

        expect(document.version.startsWith('3'), true);
        expect(document.requiresReConsent, true);
      });

      test('date-based versioning', () {
        final document = ConsentDocument(
          documentId: 'doc-date-version',
          consentTypeId: ConsentTypeId.privacyPolicy,
          version: '2025.01.15',
          title: 'Privacy Policy',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.version, '2025.01.15');
      });
    });

    group('active/inactive scenarios', () {
      test('new document is active by default', () {
        final document = ConsentDocument(
          documentId: 'doc-new',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'New Terms',
          content: 'Content',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.isActive, true);
      });

      test('archived document is inactive', () {
        final document = ConsentDocument(
          documentId: 'doc-archived',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Archived Terms',
          content: 'Content',
          effectiveDate: DateTime(2020, 1, 1),
          createdAt: DateTime(2019, 12, 1),
          isActive: false,
        );

        expect(document.isActive, false);
      });
    });

    group('re-consent scenarios', () {
      test('minor update does not require re-consent', () {
        final document = ConsentDocument(
          documentId: 'doc-minor',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.1',
          title: 'Minor Update',
          content: 'Small clarifications',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
          requiresReConsent: false,
        );

        expect(document.requiresReConsent, false);
      });

      test('major legal change requires re-consent', () {
        final document = ConsentDocument(
          documentId: 'doc-legal',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '2.0.0',
          title: 'Updated Terms - Legal Changes',
          content: 'Significant legal updates...',
          effectiveDate: effectiveDate,
          createdAt: createdAt,
          requiresReConsent: true,
        );

        expect(document.requiresReConsent, true);
      });
    });

    group('content scenarios', () {
      test('stores long content', () {
        final longContent = 'Lorem ipsum ' * 1000;
        final document = ConsentDocument(
          documentId: 'doc-long',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Long Terms',
          content: longContent,
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.content.length, greaterThan(10000));
      });

      test('stores markdown content', () {
        final markdownContent = '''
# Terms and Conditions

## Section 1: Introduction
Welcome to Safeword...

## Section 2: Definitions
- **User**: Any person using the app
- **Service**: The Safeword application

## Section 3: Usage
1. You must be 18 or older
2. You agree to follow community guidelines
        ''';

        final document = ConsentDocument(
          documentId: 'doc-markdown',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Markdown Terms',
          content: markdownContent,
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.content, contains('# Terms and Conditions'));
        expect(document.content, contains('## Section 1'));
      });

      test('stores HTML content', () {
        final htmlContent = '<h1>Terms</h1><p>Welcome to <strong>Safeword</strong>.</p>';
        final document = ConsentDocument(
          documentId: 'doc-html',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'HTML Terms',
          content: htmlContent,
          effectiveDate: effectiveDate,
          createdAt: createdAt,
        );

        expect(document.content, contains('<h1>'));
        expect(document.content, contains('<strong>'));
      });
    });

    group('date scenarios', () {
      test('effective date in the future', () {
        final futureDate = DateTime(2030, 1, 1);
        final document = ConsentDocument(
          documentId: 'doc-future',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '3.0.0',
          title: 'Future Terms',
          content: 'Content',
          effectiveDate: futureDate,
          createdAt: DateTime.now(),
        );

        expect(document.effectiveDate.isAfter(DateTime.now()), true);
      });

      test('effective date equals created date', () {
        final sameDate = DateTime(2025, 1, 1);
        final document = ConsentDocument(
          documentId: 'doc-same-dates',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Terms',
          content: 'Content',
          effectiveDate: sameDate,
          createdAt: sameDate,
        );

        expect(document.effectiveDate, document.createdAt);
      });

      test('created date before effective date', () {
        final document = ConsentDocument(
          documentId: 'doc-dates-order',
          consentTypeId: ConsentTypeId.termsAndConditions,
          version: '1.0.0',
          title: 'Terms',
          content: 'Content',
          effectiveDate: DateTime(2025, 2, 1),
          createdAt: DateTime(2025, 1, 15),
        );

        expect(document.createdAt.isBefore(document.effectiveDate), true);
      });
    });
  });
}
