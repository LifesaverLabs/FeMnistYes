// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/session_summary/consent_score_validator.dart';

void main() {
  group('validateConsentScore', () {
    const testMaxScore = 100;
    const fastBystanderMode = 'Fast Bystander';
    const completeConsentMode = 'Complete Consent';
    const healthyConsentMode = 'Healthy Consent';

    group('Null and Empty Values', () {
      test('returns error for null value', () {
        final result = validateConsentScore(
          null,
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Please enter a score.');
      });

      test('returns error for empty string', () {
        final result = validateConsentScore(
          '',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Please enter a score.');
      });

      test('returns error for whitespace only', () {
        final result = validateConsentScore(
          '   ',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, isNot(null));
      });
    });

    group('Invalid Number Format', () {
      test('returns error for non-numeric string', () {
        final result = validateConsentScore(
          'abc',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Please enter a valid number.');
      });

      test('returns error for decimal number', () {
        final result = validateConsentScore(
          '50.5',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Please enter a valid number.');
      });

      test('returns error for mixed alphanumeric', () {
        final result = validateConsentScore(
          '50a',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Please enter a valid number.');
      });

      test('returns error for special characters', () {
        final result = validateConsentScore(
          '!@#',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Please enter a valid number.');
      });

      test('returns error for negative sign only', () {
        final result = validateConsentScore(
          '-',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Please enter a valid number.');
      });
    });

    group('Negative Values', () {
      test('returns error for negative number', () {
        final result = validateConsentScore(
          '-1',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Score cannot be negative.');
      });

      test('returns error for large negative number', () {
        final result = validateConsentScore(
          '-100',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Score cannot be negative.');
      });

      test('returns error for very small negative', () {
        final result = validateConsentScore(
          '-9999',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, 'Score cannot be negative.');
      });
    });

    group('Valid Scores', () {
      test('returns null for valid score at minimum', () {
        final result = validateConsentScore(
          '0',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, null);
      });

      test('returns null for valid score in middle', () {
        final result = validateConsentScore(
          '50',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, null);
      });

      test('returns null for valid score at maximum', () {
        final result = validateConsentScore(
          '100',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, null);
      });

      test('returns null for score of 1', () {
        final result = validateConsentScore(
          '1',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, null);
      });

      test('returns null for score just below max', () {
        final result = validateConsentScore(
          '99',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, null);
      });
    });

    group('Score Exceeds Maximum - Fast Bystander Mode', () {
      test('returns helpful message for exceeding max in Fast Bystander', () {
        final result = validateConsentScore(
          '101',
          testMaxScore,
          fastBystanderMode,
        );
        expect(result, isNot(null));
        expect(result!.contains('Score can not exceed'), true);
        expect(result.contains('Complete Consent'), true);
        expect(result.contains('Healthy Consent'), true);
      });

      test('message suggests higher score modes', () {
        final result = validateConsentScore('200', 50, fastBystanderMode);
        expect(result, isNot(null));
        expect(
          result!.contains('try Complete Consent or Healthy Consent'),
          true,
        );
      });
    });

    group('Score Exceeds Maximum - Complete Consent Mode', () {
      test('returns helpful message for exceeding max in Complete Consent', () {
        final result = validateConsentScore(
          '101',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, isNot(null));
        expect(result!.contains('Score can not exceed'), true);
        expect(result.contains('Healthy Consent'), true);
      });

      test('message suggests Healthy Consent', () {
        final result = validateConsentScore('200', 100, completeConsentMode);
        expect(result, isNot(null));
        expect(result!.contains('try Healthy Consent next time'), true);
      });
    });

    group('Score Exceeds Maximum - Healthy Consent Mode', () {
      test('returns final message for exceeding max in Healthy Consent', () {
        final result = validateConsentScore(
          '101',
          testMaxScore,
          healthyConsentMode,
        );
        expect(result, isNot(null));
        expect(result!.contains('Score can not exceed'), true);
        expect(result.contains('very highest score possible'), true);
      });

      test('does not suggest other modes', () {
        final result = validateConsentScore('200', 100, healthyConsentMode);
        expect(result, isNot(null));
        expect(result!.contains('Complete Consent'), false);
        expect(result.contains('Fast Bystander'), false);
      });
    });

    group('Score Exceeds Maximum - Unknown Mode', () {
      test('returns generic message for unknown mode', () {
        final result = validateConsentScore(
          '101',
          testMaxScore,
          'Unknown Mode',
        );
        expect(result, 'Score cannot exceed 100.');
      });

      test('returns generic message for empty mode', () {
        final result = validateConsentScore('101', testMaxScore, '');
        expect(result, 'Score cannot exceed 100.');
      });
    });

    group('Edge Cases', () {
      test('handles max score of 0', () {
        final result = validateConsentScore('1', 0, completeConsentMode);
        expect(result, isNot(null));
        expect(result!.contains('Score can not exceed 0'), true);
      });

      test('handles very large valid score', () {
        final result = validateConsentScore(
          '999999',
          1000000,
          completeConsentMode,
        );
        expect(result, null);
      });

      test('handles leading zeros', () {
        final result = validateConsentScore(
          '050',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, null);
      });

      test('handles positive sign prefix (Dart parses +50 as valid)', () {
        // Note: Dart's int.tryParse accepts '+50' as valid, returning 50
        final result = validateConsentScore(
          '+50',
          testMaxScore,
          completeConsentMode,
        );
        expect(result, null);
      });
    });

    group('Mode Case Sensitivity', () {
      test('Fast Bystander mode is case sensitive', () {
        final resultExact = validateConsentScore(
          '101',
          testMaxScore,
          'Fast Bystander',
        );
        final resultLower = validateConsentScore(
          '101',
          testMaxScore,
          'fast bystander',
        );

        // Exact case should give mode-specific message
        expect(resultExact!.contains('try Complete Consent'), true);
        // Lower case won't match, gets default message
        expect(resultLower, 'Score cannot exceed 100.');
      });

      test('Complete Consent mode is case sensitive', () {
        final resultExact = validateConsentScore(
          '101',
          testMaxScore,
          'Complete Consent',
        );
        final resultLower = validateConsentScore(
          '101',
          testMaxScore,
          'complete consent',
        );

        expect(resultExact!.contains('try Healthy Consent'), true);
        expect(resultLower, 'Score cannot exceed 100.');
      });

      test('Healthy Consent mode is case sensitive', () {
        final resultExact = validateConsentScore(
          '101',
          testMaxScore,
          'Healthy Consent',
        );
        final resultLower = validateConsentScore(
          '101',
          testMaxScore,
          'healthy consent',
        );

        expect(resultExact!.contains('very highest'), true);
        expect(resultLower, 'Score cannot exceed 100.');
      });
    });

    group('Boundary Testing', () {
      test('score exactly at boundary is valid', () {
        expect(validateConsentScore('0', 100, completeConsentMode), null);
        expect(validateConsentScore('100', 100, completeConsentMode), null);
      });

      test('score just over boundary is invalid', () {
        expect(
          validateConsentScore('101', 100, completeConsentMode),
          isNot(null),
        );
      });

      test('score just under boundary is valid', () {
        expect(validateConsentScore('99', 100, completeConsentMode), null);
      });

      test('negative boundary', () {
        expect(
          validateConsentScore('-1', 100, completeConsentMode),
          'Score cannot be negative.',
        );
        expect(validateConsentScore('0', 100, completeConsentMode), null);
      });
    });

    group('Different Max Scores', () {
      test('works with max score of 50', () {
        expect(validateConsentScore('50', 50, completeConsentMode), null);
        expect(
          validateConsentScore('51', 50, completeConsentMode),
          isNot(null),
        );
      });

      test('works with max score of 200', () {
        expect(validateConsentScore('200', 200, completeConsentMode), null);
        expect(
          validateConsentScore('201', 200, completeConsentMode),
          isNot(null),
        );
      });

      test('works with max score of 1000', () {
        expect(validateConsentScore('1000', 1000, completeConsentMode), null);
        expect(
          validateConsentScore('1001', 1000, completeConsentMode),
          isNot(null),
        );
      });
    });
  });
}
