// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/models/mode_stats.dart';

void main() {
  group('ModeStats', () {
    group('Construction', () {
      test('creates with all required fields', () {
        const stats = ModeStats(
          maxScore: 100,
          bigScore: 95,
          initialScore: 90,
          lowScore: 50,
        );

        expect(stats.maxScore, 100);
        expect(stats.bigScore, 95);
        expect(stats.initialScore, 90);
        expect(stats.lowScore, 50);
      });

      test('is const constructible', () {
        const stats = ModeStats(
          maxScore: 110,
          bigScore: 100,
          initialScore: 97,
          lowScore: 55,
        );
        expect(stats, isA<ModeStats>());
      });

      test('allows zero scores', () {
        const stats = ModeStats(
          maxScore: 0,
          bigScore: 0,
          initialScore: 0,
          lowScore: 0,
        );

        expect(stats.maxScore, 0);
        expect(stats.bigScore, 0);
        expect(stats.initialScore, 0);
        expect(stats.lowScore, 0);
      });

      test('allows high scores', () {
        const stats = ModeStats(
          maxScore: 1000,
          bigScore: 950,
          initialScore: 900,
          lowScore: 500,
        );

        expect(stats.maxScore, 1000);
      });
    });

    group('Score Relationships', () {
      test('maxScore is typically highest', () {
        const stats = ModeStats(
          maxScore: 100,
          bigScore: 95,
          initialScore: 90,
          lowScore: 50,
        );

        expect(stats.maxScore, greaterThanOrEqualTo(stats.bigScore));
        expect(stats.bigScore, greaterThanOrEqualTo(stats.initialScore));
        expect(stats.initialScore, greaterThanOrEqualTo(stats.lowScore));
      });
    });
  });

  group('modeStatsMap', () {
    test('contains Fast Bystander mode', () {
      expect(modeStatsMap.containsKey('Fast Bystander'), true);
    });

    test('contains Complete Consent mode', () {
      expect(modeStatsMap.containsKey('Complete Consent'), true);
    });

    test('contains Healthy Consent mode', () {
      expect(modeStatsMap.containsKey('Healthy Consent'), true);
    });

    test('has exactly 3 modes', () {
      expect(modeStatsMap.length, 3);
    });

    group('Fast Bystander mode', () {
      test('has maxScore of 100', () {
        expect(modeStatsMap['Fast Bystander']!.maxScore, 100);
      });

      test('has bigScore of 95', () {
        expect(modeStatsMap['Fast Bystander']!.bigScore, 95);
      });

      test('has initialScore of 95', () {
        expect(modeStatsMap['Fast Bystander']!.initialScore, 95);
      });

      test('has lowScore of 30', () {
        expect(modeStatsMap['Fast Bystander']!.lowScore, 30);
      });
    });

    group('Complete Consent mode', () {
      test('has maxScore of 105', () {
        expect(modeStatsMap['Complete Consent']!.maxScore, 105);
      });

      test('has bigScore of 97', () {
        expect(modeStatsMap['Complete Consent']!.bigScore, 97);
      });

      test('has initialScore of 96', () {
        expect(modeStatsMap['Complete Consent']!.initialScore, 96);
      });

      test('has lowScore of 50', () {
        expect(modeStatsMap['Complete Consent']!.lowScore, 50);
      });
    });

    group('Healthy Consent mode', () {
      test('has maxScore of 110', () {
        expect(modeStatsMap['Healthy Consent']!.maxScore, 110);
      });

      test('has bigScore of 100', () {
        expect(modeStatsMap['Healthy Consent']!.bigScore, 100);
      });

      test('has initialScore of 97', () {
        expect(modeStatsMap['Healthy Consent']!.initialScore, 97);
      });

      test('has lowScore of 55', () {
        expect(modeStatsMap['Healthy Consent']!.lowScore, 55);
      });
    });

    group('Mode Progression', () {
      test('Healthy Consent has highest maxScore', () {
        final fastBystander = modeStatsMap['Fast Bystander']!.maxScore;
        final completeConsent = modeStatsMap['Complete Consent']!.maxScore;
        final healthyConsent = modeStatsMap['Healthy Consent']!.maxScore;

        expect(healthyConsent, greaterThan(completeConsent));
        expect(completeConsent, greaterThan(fastBystander));
      });

      test('Healthy Consent has highest lowScore threshold', () {
        final fastBystander = modeStatsMap['Fast Bystander']!.lowScore;
        final completeConsent = modeStatsMap['Complete Consent']!.lowScore;
        final healthyConsent = modeStatsMap['Healthy Consent']!.lowScore;

        expect(healthyConsent, greaterThan(completeConsent));
        expect(completeConsent, greaterThan(fastBystander));
      });
    });
  });

  group('maxScorePerMode', () {
    test('returns correct score for Fast Bystander', () {
      expect(maxScorePerMode('Fast Bystander'), 100);
    });

    test('returns correct score for Complete Consent', () {
      expect(maxScorePerMode('Complete Consent'), 105);
    });

    test('returns correct score for Healthy Consent', () {
      expect(maxScorePerMode('Healthy Consent'), 110);
    });

    test('returns default 100 for unknown mode', () {
      expect(maxScorePerMode('Unknown Mode'), 100);
    });

    test('returns default 100 for empty string', () {
      expect(maxScorePerMode(''), 100);
    });

    test('is case sensitive', () {
      expect(
        maxScorePerMode('fast bystander'),
        100,
      ); // Default due to case mismatch
      expect(
        maxScorePerMode('FAST BYSTANDER'),
        100,
      ); // Default due to case mismatch
    });
  });

  group('bigScorePerMode', () {
    test('returns correct score for Fast Bystander', () {
      expect(bigScorePerMode('Fast Bystander'), 95);
    });

    test('returns correct score for Complete Consent', () {
      expect(bigScorePerMode('Complete Consent'), 97);
    });

    test('returns correct score for Healthy Consent', () {
      expect(bigScorePerMode('Healthy Consent'), 100);
    });

    test('returns default 95 for unknown mode', () {
      expect(bigScorePerMode('Unknown Mode'), 95);
    });

    test('returns default 95 for empty string', () {
      expect(bigScorePerMode(''), 95);
    });
  });

  group('lowScorePerMode', () {
    test('returns correct score for Fast Bystander', () {
      expect(lowScorePerMode('Fast Bystander'), 30);
    });

    test('returns correct score for Complete Consent', () {
      expect(lowScorePerMode('Complete Consent'), 50);
    });

    test('returns correct score for Healthy Consent', () {
      expect(lowScorePerMode('Healthy Consent'), 55);
    });

    test('returns default 50 for unknown mode', () {
      expect(lowScorePerMode('Unknown Mode'), 50);
    });

    test('returns default 50 for empty string', () {
      expect(lowScorePerMode(''), 50);
    });
  });

  group('Score Consistency', () {
    test('all modes have valid score ranges', () {
      for (final entry in modeStatsMap.entries) {
        final stats = entry.value;
        expect(
          stats.maxScore,
          greaterThanOrEqualTo(stats.bigScore),
          reason: '${entry.key}: maxScore should be >= bigScore',
        );
        expect(
          stats.bigScore,
          greaterThanOrEqualTo(stats.initialScore),
          reason: '${entry.key}: bigScore should be >= initialScore',
        );
        expect(
          stats.initialScore,
          greaterThanOrEqualTo(stats.lowScore),
          reason: '${entry.key}: initialScore should be >= lowScore',
        );
        expect(
          stats.lowScore,
          greaterThanOrEqualTo(0),
          reason: '${entry.key}: lowScore should be >= 0',
        );
      }
    });

    test('helper functions return values within mode range', () {
      for (final mode in modeStatsMap.keys) {
        final maxScore = maxScorePerMode(mode);
        final bigScore = bigScorePerMode(mode);
        final lowScore = lowScorePerMode(mode);

        expect(maxScore, greaterThanOrEqualTo(bigScore));
        expect(bigScore, greaterThanOrEqualTo(lowScore));
      }
    });
  });
}
