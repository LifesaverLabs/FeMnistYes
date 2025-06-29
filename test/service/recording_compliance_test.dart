// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:steadyyes/service/recording_compliance.dart';

void main() {
  group('RecordingComplianceService', () {
    group('State Name Normalization', () {
      test('should recognize state abbreviations', () {
        // Two-party consent states
        expect(RecordingComplianceService.requiresTwoPartyConsent('CA'), true);
        expect(RecordingComplianceService.requiresTwoPartyConsent('FL'), true);
        expect(RecordingComplianceService.requiresTwoPartyConsent('MD'), true);
        expect(RecordingComplianceService.requiresTwoPartyConsent('WA'), true);

        // One-party consent states
        expect(RecordingComplianceService.requiresTwoPartyConsent('TX'), false);
        expect(RecordingComplianceService.requiresTwoPartyConsent('NY'), false);
        expect(RecordingComplianceService.requiresTwoPartyConsent('GA'), false);
      });

      test('should recognize full state names', () {
        // Two-party consent states
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('California'),
          true,
        );
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Florida'),
          true,
        );
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Maryland'),
          true,
        );
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Washington'),
          true,
        );

        // One-party consent states
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Texas'),
          false,
        );
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('New York'),
          false,
        );
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Georgia'),
          false,
        );
      });

      test('should handle case insensitive state names', () {
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('california'),
          true,
        );
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('CALIFORNIA'),
          true,
        );
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('CaliFORnia'),
          true,
        );
      });

      test('should handle case insensitive abbreviations', () {
        expect(RecordingComplianceService.requiresTwoPartyConsent('ca'), true);
        expect(RecordingComplianceService.requiresTwoPartyConsent('Ca'), true);
        expect(RecordingComplianceService.requiresTwoPartyConsent('cA'), true);
      });

      test('should handle territories', () {
        expect(RecordingComplianceService.requiresTwoPartyConsent('PR'), false);
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Puerto Rico'),
          false,
        );
        expect(RecordingComplianceService.requiresTwoPartyConsent('DC'), false);
        expect(
          RecordingComplianceService.requiresTwoPartyConsent(
            'District of Columbia',
          ),
          false,
        );
      });

      test('should default to two-party consent for unknown states', () {
        expect(RecordingComplianceService.requiresTwoPartyConsent('XX'), true);
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Unknown State'),
          true,
        );
        expect(RecordingComplianceService.requiresTwoPartyConsent(''), true);
      });

      test('should get full state name from abbreviation', () {
        expect(RecordingComplianceService.getFullStateName('CA'), 'California');
        expect(RecordingComplianceService.getFullStateName('TX'), 'Texas');
        expect(RecordingComplianceService.getFullStateName('NY'), 'New York');
        expect(
          RecordingComplianceService.getFullStateName('California'),
          'California',
        );
        expect(RecordingComplianceService.getFullStateName('texas'), 'Texas');
      });

      test('should get consent requirement by state name or abbreviation', () {
        expect(
          RecordingComplianceService.getConsentRequirement('CA'),
          RecordingComplianceService.twoPartyConsent,
        );
        expect(
          RecordingComplianceService.getConsentRequirement('California'),
          RecordingComplianceService.twoPartyConsent,
        );
        expect(
          RecordingComplianceService.getConsentRequirement('TX'),
          RecordingComplianceService.onePartyConsent,
        );
        expect(
          RecordingComplianceService.getConsentRequirement('Texas'),
          RecordingComplianceService.onePartyConsent,
        );
        expect(
          RecordingComplianceService.getConsentRequirement('Unknown'),
          null,
        );
      });
    });

    group('Consent State Lists', () {
      test('should return correct two-party consent states', () {
        final twoPartyStates =
            RecordingComplianceService.getTwoPartyConsentStates();
        expect(twoPartyStates.contains('California'), true);
        expect(twoPartyStates.contains('Florida'), true);
        expect(twoPartyStates.contains('Washington'), true);
        expect(twoPartyStates.contains('Texas'), false);
      });

      test('should return correct one-party consent states', () {
        final onePartyStates =
            RecordingComplianceService.getOnePartyConsentStates();
        expect(onePartyStates.contains('Texas'), true);
        expect(onePartyStates.contains('New York'), true);
        expect(onePartyStates.contains('Georgia'), true);
        expect(onePartyStates.contains('California'), false);
      });
    });
  });
}
