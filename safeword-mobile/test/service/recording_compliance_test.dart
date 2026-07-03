// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/recording_compliance.dart';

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

    group('RecordingComplianceResult', () {
      test('one-party consent result has correct properties', () {
        const result = RecordingComplianceResult(
          requiresTwoPartyConsent: false,
          isInUnitedStates: true,
          stateName: 'Georgia',
          countryName: 'United States',
        );

        expect(result.requiresTwoPartyConsent, false);
        expect(result.isInUnitedStates, true);
        expect(result.stateName, 'Georgia');
        expect(result.isSuccess, true);
        expect(result.recordingAvailable, true);
      });

      test('two-party consent result has correct properties', () {
        const result = RecordingComplianceResult(
          requiresTwoPartyConsent: true,
          isInUnitedStates: true,
          stateName: 'California',
          countryName: 'United States',
        );

        expect(result.requiresTwoPartyConsent, true);
        expect(result.isInUnitedStates, true);
        expect(result.stateName, 'California');
        expect(result.isSuccess, true);
        expect(result.recordingAvailable, true);
      });

      test('non-US result disables recording only, never the app', () {
        const result = RecordingComplianceResult(
          requiresTwoPartyConsent: false,
          isInUnitedStates: false,
          countryName: 'Canada',
          error: 'Conflict recording is unavailable outside the United States',
        );

        expect(result.requiresTwoPartyConsent, false);
        expect(result.isInUnitedStates, false);
        expect(result.isSuccess, false);
        expect(result.recordingAvailable, false);
      });

      test(
        'undeterminable location disables recording as the safe default',
        () {
          const result = RecordingComplianceResult(
            requiresTwoPartyConsent: false,
            isInUnitedStates: false,
            error: 'Unable to determine location from GPS coordinates',
          );

          expect(result.recordingAvailable, false);
        },
      );

      test('an unknown US state keeps recording available under the '
          'two-party default', () {
        const result = RecordingComplianceResult(
          requiresTwoPartyConsent: true,
          isInUnitedStates: true,
          stateName: 'Atlantis',
          error: 'Unknown state, defaulting to two-party consent for safety',
        );

        expect(result.recordingAvailable, true);
        expect(result.requiresTwoPartyConsent, true);
      });
    });

    group('One-Party Consent Auto-Approval Behavior', () {
      // These tests document the expected behavior when the app is used in
      // one-party consent states. Recording should be auto-enabled without
      // showing a consent dialog, since only the user's consent is legally required.

      test('Georgia is a one-party consent state', () {
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Georgia'),
          false,
        );
        expect(RecordingComplianceService.requiresTwoPartyConsent('GA'), false);
        expect(
          RecordingComplianceService.getConsentRequirement('Georgia'),
          RecordingComplianceService.onePartyConsent,
        );
      });

      test('Texas is a one-party consent state', () {
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Texas'),
          false,
        );
        expect(RecordingComplianceService.requiresTwoPartyConsent('TX'), false);
        expect(
          RecordingComplianceService.getConsentRequirement('Texas'),
          RecordingComplianceService.onePartyConsent,
        );
      });

      test('New York is a one-party consent state', () {
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('New York'),
          false,
        );
        expect(RecordingComplianceService.requiresTwoPartyConsent('NY'), false);
        expect(
          RecordingComplianceService.getConsentRequirement('New York'),
          RecordingComplianceService.onePartyConsent,
        );
      });

      test('one-party consent result should NOT require two-party consent', () {
        // This tests the expected behavior: in one-party consent states,
        // the app should auto-enable recording without showing a dialog
        const georgiaResult = RecordingComplianceResult(
          requiresTwoPartyConsent: false,
          isInUnitedStates: true,
          stateName: 'Georgia',
          countryName: 'United States',
        );

        // In one-party states, requiresTwoPartyConsent should be false
        // which means the ListeningScreenHome should auto-approve recording
        expect(georgiaResult.requiresTwoPartyConsent, false);
        expect(georgiaResult.isInUnitedStates, true);
        expect(georgiaResult.recordingAvailable, true);
      });

      test('all one-party states should have consent requirement of 1', () {
        final onePartyStates =
            RecordingComplianceService.getOnePartyConsentStates();

        for (final state in onePartyStates) {
          expect(
            RecordingComplianceService.getConsentRequirement(state),
            RecordingComplianceService.onePartyConsent,
            reason: '$state should require one-party consent',
          );
          expect(
            RecordingComplianceService.requiresTwoPartyConsent(state),
            false,
            reason: '$state should NOT require two-party consent',
          );
        }
      });
    });

    group('Two-Party Consent Dialog Behavior', () {
      // These tests document when the consent dialog SHOULD be shown

      test('California requires two-party consent dialog', () {
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('California'),
          true,
        );
        expect(
          RecordingComplianceService.getConsentRequirement('California'),
          RecordingComplianceService.twoPartyConsent,
        );
      });

      test('Florida requires two-party consent dialog', () {
        expect(
          RecordingComplianceService.requiresTwoPartyConsent('Florida'),
          true,
        );
        expect(
          RecordingComplianceService.getConsentRequirement('Florida'),
          RecordingComplianceService.twoPartyConsent,
        );
      });

      test('two-party consent result should require consent dialog', () {
        const californiaResult = RecordingComplianceResult(
          requiresTwoPartyConsent: true,
          isInUnitedStates: true,
          stateName: 'California',
          countryName: 'United States',
        );

        // In two-party states, requiresTwoPartyConsent should be true
        // which means ListeningScreenHome should show the consent dialog
        expect(californiaResult.requiresTwoPartyConsent, true);
        expect(californiaResult.isInUnitedStates, true);
        expect(californiaResult.recordingAvailable, true);
      });

      test('all two-party states should have consent requirement of 2', () {
        final twoPartyStates =
            RecordingComplianceService.getTwoPartyConsentStates();

        for (final state in twoPartyStates) {
          expect(
            RecordingComplianceService.getConsentRequirement(state),
            RecordingComplianceService.twoPartyConsent,
            reason: '$state should require two-party consent',
          );
          expect(
            RecordingComplianceService.requiresTwoPartyConsent(state),
            true,
            reason: '$state should require two-party consent',
          );
        }
      });

      test('there are exactly 12 two-party consent states', () {
        final twoPartyStates =
            RecordingComplianceService.getTwoPartyConsentStates();
        // CA, CT, FL, IL, MD, MA, MI, MT, NV, NH, PA, WA
        expect(twoPartyStates.length, 12);
      });
    });
  });
}
