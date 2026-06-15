// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/features/user_consents/domain/consent_type.dart';

void main() {
  group('ConsentTypeId', () {
    group('values', () {
      test('has 7 consent types', () {
        expect(ConsentTypeId.values.length, 7);
      });

      test('contains termsAndConditions', () {
        expect(
          ConsentTypeId.values,
          contains(ConsentTypeId.termsAndConditions),
        );
      });

      test('contains privacyPolicy', () {
        expect(ConsentTypeId.values, contains(ConsentTypeId.privacyPolicy));
      });

      test('contains ageVerification', () {
        expect(ConsentTypeId.values, contains(ConsentTypeId.ageVerification));
      });

      test('contains marketingCommunications', () {
        expect(
          ConsentTypeId.values,
          contains(ConsentTypeId.marketingCommunications),
        );
      });

      test('contains dataSharing', () {
        expect(ConsentTypeId.values, contains(ConsentTypeId.dataSharing));
      });

      test('contains researchParticipation', () {
        expect(
          ConsentTypeId.values,
          contains(ConsentTypeId.researchParticipation),
        );
      });

      test('contains safetyCommitment', () {
        expect(ConsentTypeId.values, contains(ConsentTypeId.safetyCommitment));
      });
    });

    group('value property', () {
      test('termsAndConditions has correct value', () {
        expect(ConsentTypeId.termsAndConditions.value, 'terms_and_conditions');
      });

      test('privacyPolicy has correct value', () {
        expect(ConsentTypeId.privacyPolicy.value, 'privacy_policy');
      });

      test('ageVerification has correct value', () {
        expect(ConsentTypeId.ageVerification.value, 'age_verification');
      });

      test('marketingCommunications has correct value', () {
        expect(
          ConsentTypeId.marketingCommunications.value,
          'marketing_communications',
        );
      });

      test('dataSharing has correct value', () {
        expect(ConsentTypeId.dataSharing.value, 'data_sharing');
      });

      test('researchParticipation has correct value', () {
        expect(
          ConsentTypeId.researchParticipation.value,
          'research_participation',
        );
      });

      test('safetyCommitment has correct value', () {
        expect(ConsentTypeId.safetyCommitment.value, 'safety_commitment');
      });
    });

    group('fromString', () {
      test('parses terms_and_conditions', () {
        expect(
          ConsentTypeId.fromString('terms_and_conditions'),
          ConsentTypeId.termsAndConditions,
        );
      });

      test('parses privacy_policy', () {
        expect(
          ConsentTypeId.fromString('privacy_policy'),
          ConsentTypeId.privacyPolicy,
        );
      });

      test('parses age_verification', () {
        expect(
          ConsentTypeId.fromString('age_verification'),
          ConsentTypeId.ageVerification,
        );
      });

      test('parses marketing_communications', () {
        expect(
          ConsentTypeId.fromString('marketing_communications'),
          ConsentTypeId.marketingCommunications,
        );
      });

      test('parses data_sharing', () {
        expect(
          ConsentTypeId.fromString('data_sharing'),
          ConsentTypeId.dataSharing,
        );
      });

      test('parses research_participation', () {
        expect(
          ConsentTypeId.fromString('research_participation'),
          ConsentTypeId.researchParticipation,
        );
      });

      test('parses safety_commitment', () {
        expect(
          ConsentTypeId.fromString('safety_commitment'),
          ConsentTypeId.safetyCommitment,
        );
      });

      test('throws ArgumentError for unknown value', () {
        expect(
          () => ConsentTypeId.fromString('unknown_consent'),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('throws ArgumentError for empty string', () {
        expect(
          () => ConsentTypeId.fromString(''),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('error message contains unknown value', () {
        expect(
          () => ConsentTypeId.fromString('invalid_type'),
          throwsA(
            predicate(
              (final e) =>
                  e is ArgumentError &&
                  e.message.toString().contains('invalid_type'),
            ),
          ),
        );
      });
    });
  });

  group('ConsentCategory', () {
    group('values', () {
      test('has 5 categories', () {
        expect(ConsentCategory.values.length, 5);
      });

      test('contains legal', () {
        expect(ConsentCategory.values, contains(ConsentCategory.legal));
      });

      test('contains privacy', () {
        expect(ConsentCategory.values, contains(ConsentCategory.privacy));
      });

      test('contains safety', () {
        expect(ConsentCategory.values, contains(ConsentCategory.safety));
      });

      test('contains marketing', () {
        expect(ConsentCategory.values, contains(ConsentCategory.marketing));
      });

      test('contains research', () {
        expect(ConsentCategory.values, contains(ConsentCategory.research));
      });
    });

    group('value property', () {
      test('legal has correct value', () {
        expect(ConsentCategory.legal.value, 'LEGAL');
      });

      test('privacy has correct value', () {
        expect(ConsentCategory.privacy.value, 'PRIVACY');
      });

      test('safety has correct value', () {
        expect(ConsentCategory.safety.value, 'SAFETY');
      });

      test('marketing has correct value', () {
        expect(ConsentCategory.marketing.value, 'MARKETING');
      });

      test('research has correct value', () {
        expect(ConsentCategory.research.value, 'RESEARCH');
      });
    });

    group('fromString', () {
      test('parses LEGAL', () {
        expect(ConsentCategory.fromString('LEGAL'), ConsentCategory.legal);
      });

      test('parses PRIVACY', () {
        expect(ConsentCategory.fromString('PRIVACY'), ConsentCategory.privacy);
      });

      test('parses SAFETY', () {
        expect(ConsentCategory.fromString('SAFETY'), ConsentCategory.safety);
      });

      test('parses MARKETING', () {
        expect(
          ConsentCategory.fromString('MARKETING'),
          ConsentCategory.marketing,
        );
      });

      test('parses RESEARCH', () {
        expect(
          ConsentCategory.fromString('RESEARCH'),
          ConsentCategory.research,
        );
      });

      test('throws ArgumentError for unknown value', () {
        expect(
          () => ConsentCategory.fromString('UNKNOWN'),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('is case sensitive', () {
        expect(
          () => ConsentCategory.fromString('legal'),
          throwsA(isA<ArgumentError>()),
        );
      });
    });
  });

  group('ConsentType', () {
    group('fromId factory', () {
      test('creates termsAndConditions type', () {
        final type = ConsentType.fromId(ConsentTypeId.termsAndConditions);

        expect(type.id, ConsentTypeId.termsAndConditions);
        expect(type.name, 'Terms & Conditions');
        expect(type.description, 'Core service agreement for using Safeword');
        expect(type.isMandatory, true);
        expect(type.category, ConsentCategory.legal);
      });

      test('creates privacyPolicy type', () {
        final type = ConsentType.fromId(ConsentTypeId.privacyPolicy);

        expect(type.id, ConsentTypeId.privacyPolicy);
        expect(type.name, 'Privacy Policy');
        expect(type.description, 'How we collect, use, and protect your data');
        expect(type.isMandatory, true);
        expect(type.category, ConsentCategory.privacy);
      });

      test('creates ageVerification type', () {
        final type = ConsentType.fromId(ConsentTypeId.ageVerification);

        expect(type.id, ConsentTypeId.ageVerification);
        expect(type.name, 'Age Verification');
        expect(type.description, 'Confirmation that you are 18 years or older');
        expect(type.isMandatory, true);
        expect(type.category, ConsentCategory.legal);
      });

      test('creates marketingCommunications type', () {
        final type = ConsentType.fromId(ConsentTypeId.marketingCommunications);

        expect(type.id, ConsentTypeId.marketingCommunications);
        expect(type.name, 'Marketing Communications');
        expect(type.description, 'Receive updates and promotional content');
        expect(type.isMandatory, false);
        expect(type.category, ConsentCategory.marketing);
      });

      test('creates dataSharing type', () {
        final type = ConsentType.fromId(ConsentTypeId.dataSharing);

        expect(type.id, ConsentTypeId.dataSharing);
        expect(type.name, 'Partner Data Sharing');
        expect(type.description, 'Share anonymized data with trusted partners');
        expect(type.isMandatory, false);
        expect(type.category, ConsentCategory.privacy);
      });

      test('creates researchParticipation type', () {
        final type = ConsentType.fromId(ConsentTypeId.researchParticipation);

        expect(type.id, ConsentTypeId.researchParticipation);
        expect(type.name, 'Research Participation');
        expect(type.description, 'Contribute to consent education research');
        expect(type.isMandatory, false);
        expect(type.category, ConsentCategory.research);
      });

      test('creates safetyCommitment type', () {
        final type = ConsentType.fromId(ConsentTypeId.safetyCommitment);

        expect(type.id, ConsentTypeId.safetyCommitment);
        expect(type.name, 'Safety Commitment');
        expect(type.description, 'Additional safety features and protocols');
        expect(type.isMandatory, false);
        expect(type.category, ConsentCategory.safety);
      });
    });

    group('fromString factory', () {
      test('creates type from terms_and_conditions string', () {
        final type = ConsentType.fromString('terms_and_conditions');
        expect(type.id, ConsentTypeId.termsAndConditions);
      });

      test('creates type from privacy_policy string', () {
        final type = ConsentType.fromString('privacy_policy');
        expect(type.id, ConsentTypeId.privacyPolicy);
      });

      test('creates type from age_verification string', () {
        final type = ConsentType.fromString('age_verification');
        expect(type.id, ConsentTypeId.ageVerification);
      });

      test('throws ArgumentError for unknown string', () {
        expect(
          () => ConsentType.fromString('unknown_type'),
          throwsA(isA<ArgumentError>()),
        );
      });
    });

    group('const constructor', () {
      test('creates custom consent type', () {
        const type = ConsentType(
          id: ConsentTypeId.termsAndConditions,
          name: 'Custom Name',
          description: 'Custom description',
          isMandatory: true,
          category: ConsentCategory.legal,
        );

        expect(type.name, 'Custom Name');
        expect(type.description, 'Custom description');
      });
    });

    group('static getters', () {
      test('all returns all 7 consent types', () {
        final allTypes = ConsentType.all;
        expect(allTypes.length, 7);
      });

      test('all contains each consent type id', () {
        final allTypes = ConsentType.all;
        final ids = allTypes.map((final t) => t.id).toList();

        expect(ids, contains(ConsentTypeId.termsAndConditions));
        expect(ids, contains(ConsentTypeId.privacyPolicy));
        expect(ids, contains(ConsentTypeId.ageVerification));
        expect(ids, contains(ConsentTypeId.marketingCommunications));
        expect(ids, contains(ConsentTypeId.dataSharing));
        expect(ids, contains(ConsentTypeId.researchParticipation));
        expect(ids, contains(ConsentTypeId.safetyCommitment));
      });

      test('mandatory returns only mandatory types', () {
        final mandatoryTypes = ConsentType.mandatory;

        expect(mandatoryTypes.length, 3);
        expect(mandatoryTypes.every((final t) => t.isMandatory), true);
      });

      test('mandatory includes terms and conditions', () {
        final mandatoryTypes = ConsentType.mandatory;
        final ids = mandatoryTypes.map((final t) => t.id).toList();

        expect(ids, contains(ConsentTypeId.termsAndConditions));
      });

      test('mandatory includes privacy policy', () {
        final mandatoryTypes = ConsentType.mandatory;
        final ids = mandatoryTypes.map((final t) => t.id).toList();

        expect(ids, contains(ConsentTypeId.privacyPolicy));
      });

      test('mandatory includes age verification', () {
        final mandatoryTypes = ConsentType.mandatory;
        final ids = mandatoryTypes.map((final t) => t.id).toList();

        expect(ids, contains(ConsentTypeId.ageVerification));
      });

      test('optional returns only optional types', () {
        final optionalTypes = ConsentType.optional;

        expect(optionalTypes.length, 4);
        expect(optionalTypes.every((final t) => !t.isMandatory), true);
      });

      test('optional includes marketing communications', () {
        final optionalTypes = ConsentType.optional;
        final ids = optionalTypes.map((final t) => t.id).toList();

        expect(ids, contains(ConsentTypeId.marketingCommunications));
      });

      test('optional includes data sharing', () {
        final optionalTypes = ConsentType.optional;
        final ids = optionalTypes.map((final t) => t.id).toList();

        expect(ids, contains(ConsentTypeId.dataSharing));
      });

      test('optional includes research participation', () {
        final optionalTypes = ConsentType.optional;
        final ids = optionalTypes.map((final t) => t.id).toList();

        expect(ids, contains(ConsentTypeId.researchParticipation));
      });

      test('optional includes safety commitment', () {
        final optionalTypes = ConsentType.optional;
        final ids = optionalTypes.map((final t) => t.id).toList();

        expect(ids, contains(ConsentTypeId.safetyCommitment));
      });

      test('mandatory plus optional equals all', () {
        final allTypes = ConsentType.all;
        final mandatoryTypes = ConsentType.mandatory;
        final optionalTypes = ConsentType.optional;

        expect(mandatoryTypes.length + optionalTypes.length, allTypes.length);
      });
    });

    group('category grouping', () {
      test('legal category has 2 types', () {
        final legalTypes = ConsentType.all.where(
          (final t) => t.category == ConsentCategory.legal,
        );

        expect(legalTypes.length, 2);
      });

      test('privacy category has 2 types', () {
        final privacyTypes = ConsentType.all.where(
          (final t) => t.category == ConsentCategory.privacy,
        );

        expect(privacyTypes.length, 2);
      });

      test('safety category has 1 type', () {
        final safetyTypes = ConsentType.all.where(
          (final t) => t.category == ConsentCategory.safety,
        );

        expect(safetyTypes.length, 1);
      });

      test('marketing category has 1 type', () {
        final marketingTypes = ConsentType.all.where(
          (final t) => t.category == ConsentCategory.marketing,
        );

        expect(marketingTypes.length, 1);
      });

      test('research category has 1 type', () {
        final researchTypes = ConsentType.all.where(
          (final t) => t.category == ConsentCategory.research,
        );

        expect(researchTypes.length, 1);
      });
    });
  });

  group('Consent Type Business Rules', () {
    test('terms and conditions is mandatory and legal', () {
      final type = ConsentType.fromId(ConsentTypeId.termsAndConditions);

      expect(type.isMandatory, true);
      expect(type.category, ConsentCategory.legal);
    });

    test('privacy policy is mandatory and privacy', () {
      final type = ConsentType.fromId(ConsentTypeId.privacyPolicy);

      expect(type.isMandatory, true);
      expect(type.category, ConsentCategory.privacy);
    });

    test('age verification is mandatory and legal', () {
      final type = ConsentType.fromId(ConsentTypeId.ageVerification);

      expect(type.isMandatory, true);
      expect(type.category, ConsentCategory.legal);
    });

    test('marketing is optional', () {
      final type = ConsentType.fromId(ConsentTypeId.marketingCommunications);

      expect(type.isMandatory, false);
    });

    test('data sharing is optional privacy', () {
      final type = ConsentType.fromId(ConsentTypeId.dataSharing);

      expect(type.isMandatory, false);
      expect(type.category, ConsentCategory.privacy);
    });

    test('research is optional', () {
      final type = ConsentType.fromId(ConsentTypeId.researchParticipation);

      expect(type.isMandatory, false);
      expect(type.category, ConsentCategory.research);
    });

    test('safety commitment is optional', () {
      final type = ConsentType.fromId(ConsentTypeId.safetyCommitment);

      expect(type.isMandatory, false);
      expect(type.category, ConsentCategory.safety);
    });
  });

  group('Consent Type Names', () {
    test('all types have non-empty names', () {
      for (final type in ConsentType.all) {
        expect(type.name.isNotEmpty, true);
      }
    });

    test('all types have non-empty descriptions', () {
      for (final type in ConsentType.all) {
        expect(type.description.isNotEmpty, true);
      }
    });
  });

  group('Round-trip serialization', () {
    test('ConsentTypeId value can be parsed back', () {
      for (final id in ConsentTypeId.values) {
        final parsed = ConsentTypeId.fromString(id.value);
        expect(parsed, id);
      }
    });

    test('ConsentCategory value can be parsed back', () {
      for (final category in ConsentCategory.values) {
        final parsed = ConsentCategory.fromString(category.value);
        expect(parsed, category);
      }
    });
  });
}
