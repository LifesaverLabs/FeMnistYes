// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';
// Project imports:
import 'package:safeword/service/phrase_config_manager.dart';
import 'package:safeword/service/phrase_detector.dart';

void main() {
  group('PhraseDetector', () {
    late PhraseConfig config;
    late PhraseDetector detector;

    setUp(() {
      // Create a test configuration
      config = PhraseConfig(
        phrases: [
          PhraseEntry(
            phrase: 'red light',
            regexPattern: r'red\s*lights?',
            variations: ['red light', 'redlight'],
            action: 'emergency_stop',
            confidenceThreshold: 0.8,
          ),
          PhraseEntry(
            phrase: 'yellow light',
            regexPattern: r'yellow\s*lights?',
            variations: ['yellow light', 'yellowlight'],
            action: 'pause_warning',
            confidenceThreshold: 0.8,
          ),
          PhraseEntry(
            phrase: "you're hurting me",
            regexPattern: r"you(?:'re|\s+are)\s+hurting\s+me",
            variations: ["you're hurting me', 'you are hurting me"],
            action: 'distress_alert',
            confidenceThreshold: 0.85,
          ),
          PhraseEntry(
            phrase: 'yes yes',
            regexPattern: r'yes\s+yes',
            variations: ['yes yes'],
            action: 'enthusiastic_consent',
            confidenceThreshold: 0.8,
          ),
          PhraseEntry(
            phrase: 'yes yes yes',
            regexPattern: r'yes\s+yes\s+yes',
            variations: ['yes yes yes'],
            action: 'super_enthusiastic_consent',
            confidenceThreshold: 0.8,
          ),
        ],
        caseSensitive: false,
        allowPartialMatches: false,
      );

      detector = PhraseDetector(config: config);
    });

    test('should detect exact phrase match', () {
      final detection = detector.detectPhrase('red light');

      expect(detection, isNotNull);
      expect(detection!.phrase, 'red light');
      expect(detection.action, 'emergency_stop');
      expect(detection.confidence, greaterThanOrEqualTo(0.8));
    });

    test('should detect phrase using regex pattern', () {
      final detection1 = detector.detectPhrase('red lights');
      final detection2 = detector.detectPhrase('redlight');

      expect(detection1, isNotNull);
      expect(detection1!.action, 'emergency_stop');

      expect(detection2, isNotNull);
      expect(detection2!.action, 'emergency_stop');
    });

    test('should detect complex regex patterns', () {
      final detection1 = detector.detectPhrase("you're hurting me");
      final detection2 = detector.detectPhrase('you are hurting me');

      expect(detection1, isNotNull);
      expect(detection1!.action, 'distress_alert');

      expect(detection2, isNotNull);
      expect(detection2!.action, 'distress_alert');
    });

    test('should detect yes yes yes pattern', () {
      final detection = detector.detectPhrase('yes yes yes');

      expect(detection, isNotNull);
      expect(detection!.phrase, 'yes yes yes');
      expect(detection.action, 'super_enthusiastic_consent');
    });

    test('should distinguish between yes yes and yes yes yes', () {
      final detection1 = detector.detectPhrase('yes yes');
      final detection2 = detector.detectPhrase('yes yes yes');

      expect(detection1, isNotNull);
      expect(detection1!.action, 'enthusiastic_consent');

      expect(detection2, isNotNull);
      expect(detection2!.action, 'super_enthusiastic_consent');
    });

    test('should handle case insensitive matching', () {
      final detection1 = detector.detectPhrase('RED LIGHT');
      final detection2 = detector.detectPhrase('Yellow Light');

      expect(detection1, isNotNull);
      expect(detection1!.action, 'emergency_stop');

      expect(detection2, isNotNull);
      expect(detection2!.action, 'pause_warning');
    });

    test('should not detect partial matches when disabled', () {
      final detection = detector.detectPhrase('the red light is on');

      expect(detection, isNull);
    });

    test('should detect partial matches when enabled', () {
      // Create config with partial matches enabled
      final partialConfig = PhraseConfig(
        phrases: config.phrases,
        caseSensitive: false,
        allowPartialMatches: true,
      );
      final partialDetector = PhraseDetector(config: partialConfig);

      final detection = partialDetector.detectPhrase('the red light is on');

      expect(detection, isNotNull);
      expect(detection!.action, 'emergency_stop');
    });

    test('should handle case sensitive matching', () {
      // Create case sensitive config
      final caseConfig = PhraseConfig(
        phrases: config.phrases,
        caseSensitive: true,
        allowPartialMatches: false,
      );
      final caseDetector = PhraseDetector(config: caseConfig);

      final detection1 = caseDetector.detectPhrase('red light');
      final detection2 = caseDetector.detectPhrase('RED LIGHT');

      expect(detection1, isNotNull);
      expect(detection2, isNull); // Should not match due to case
    });

    test('should detect phrases across multiple transcriptions', () {
      // Create a config with partial matches enabled for this test
      final partialConfig = PhraseConfig(
        phrases: config.phrases,
        caseSensitive: false,
        allowPartialMatches: true,  // Enable partial matches for sliding window
      );
      final partialDetector = PhraseDetector(config: partialConfig);
      
      // Disable time window filtering for this test to simulate old behavior
      partialDetector.setTimeWindowFiltering(false);
      
      // Add transcriptions that form a phrase when combined
      partialDetector.detectPhrase('say yes');
      partialDetector.detectPhrase('yes');

      // Now the buffer contains 'say yes yes' which should match 'yes yes'
      final detection = partialDetector.detectPhrase('something');

      expect(detection, isNotNull);
      expect(detection!.phrase, 'yes yes');
      expect(detection.action, 'enthusiastic_consent');
    });

    test('should maintain buffer size limit', () {
      final smallBufferDetector = PhraseDetector(
        config: config,
        maxBufferSize: 3,
      );

      // Add more than buffer size
      smallBufferDetector.detectPhrase('one');
      smallBufferDetector.detectPhrase('two');
      smallBufferDetector.detectPhrase('three');
      smallBufferDetector.detectPhrase('four');

      expect(smallBufferDetector.bufferSize, 3);
    });

    test('should clear buffer', () {
      detector.detectPhrase('test1');
      detector.detectPhrase('test2');

      expect(detector.bufferSize, 2);

      detector.clearBuffer();

      expect(detector.bufferSize, 0);
    });

    test('should handle empty transcript', () {
      final detection = detector.detectPhrase('');

      expect(detection, isNull);
    });

    test('should handle invalid regex patterns gracefully', () {
      // Create config with invalid regex
      final badConfig = PhraseConfig(
        phrases: [
          PhraseEntry(
            phrase: 'test',
            regexPattern: '[invalid(regex',
            variations: [],
            action: 'test',
            confidenceThreshold: 0.8,
          ),
        ],
        caseSensitive: false,
        allowPartialMatches: false,
      );
      final badDetector = PhraseDetector(config: badConfig);

      // Should not throw
      final detection = badDetector.detectPhrase('test');

      // Should still match using exact phrase matching
      expect(detection, isNotNull);
    });

    test('should calculate confidence correctly', () {
      final detection1 = detector.detectPhrase('red light');
      final detection2 = detector.detectPhrase('redlight');

      // Exact match should have higher confidence
      expect(detection1!.confidence, greaterThan(detection2!.confidence));
    });

    test('should respect confidence thresholds', () {
      final detection = detector.detectPhrase("you're hurting me");

      expect(detection!.confidence, greaterThanOrEqualTo(0.85));
    });

    test('should normalize text properly', () {
      final detection1 = detector.detectPhrase('  red   light  ');
      final detection2 = detector.detectPhrase('red\tlight');

      expect(detection1, isNotNull);
      expect(detection2, isNotNull);
    });

    test('should detect variations', () {
      // Create a detector that uses variations
      final varConfig = PhraseConfig(
        phrases: [
          PhraseEntry(
            phrase: 'main phrase',
            variations: ['variant one', 'variant two'],
            action: 'test_action',
            confidenceThreshold: 0.8,
          ),
        ],
        caseSensitive: false,
        allowPartialMatches: false,
      );
      final varDetector = PhraseDetector(config: varConfig);

      final detection1 = varDetector.detectPhrase('variant one');
      final detection2 = varDetector.detectPhrase('variant two');
      final detection3 = varDetector.detectPhrase('main phrase');

      expect(detection1, isNotNull);
      expect(detection2, isNotNull);
      expect(detection3, isNotNull);
      expect(detection1!.action, 'test_action');
    });

    test('should detect "break" and "brake" variations', () {
      // Create a detector with break/brake configuration
      final breakConfig = PhraseConfig(
        phrases: [
          PhraseEntry(
            phrase: 'break',
            regexPattern: 'break',
            variations: ['brake', 'break', 'brake word', 'break word'],
            action: 'trial_emergency_stop',
            confidenceThreshold: 0.9,
          ),
        ],
        caseSensitive: false,
        allowPartialMatches: false,
      );
      final breakDetector = PhraseDetector(config: breakConfig);

      // Test exact matches for both "break" and "brake"
      final detection1 = breakDetector.detectPhrase('break');
      final detection2 = breakDetector.detectPhrase('brake');
      final detection3 = breakDetector.detectPhrase('BREAK');
      final detection4 = breakDetector.detectPhrase('BRAKE');
      final detection5 = breakDetector.detectPhrase('Break');
      final detection6 = breakDetector.detectPhrase('Brake');
      
      // Test variations
      final detection7 = breakDetector.detectPhrase('break word');
      final detection8 = breakDetector.detectPhrase('brake word');

      // All should be detected
      expect(detection1, isNotNull);
      expect(detection1!.action, 'trial_emergency_stop');
      expect(detection1.confidence, greaterThanOrEqualTo(0.9));
      
      expect(detection2, isNotNull);
      expect(detection2!.action, 'trial_emergency_stop');
      expect(detection2.confidence, greaterThanOrEqualTo(0.9));
      
      expect(detection3, isNotNull);
      expect(detection3!.action, 'trial_emergency_stop');
      
      expect(detection4, isNotNull);
      expect(detection4!.action, 'trial_emergency_stop');
      
      expect(detection5, isNotNull);
      expect(detection5!.action, 'trial_emergency_stop');
      
      expect(detection6, isNotNull);
      expect(detection6!.action, 'trial_emergency_stop');
      
      expect(detection7, isNotNull);
      expect(detection7!.action, 'trial_emergency_stop');
      
      expect(detection8, isNotNull);
      expect(detection8!.action, 'trial_emergency_stop');

      // Test that similar words are NOT detected
      final noDetection1 = breakDetector.detectPhrase('breaking');
      final noDetection2 = breakDetector.detectPhrase('braking');
      final noDetection3 = breakDetector.detectPhrase('breaks');
      final noDetection4 = breakDetector.detectPhrase('brakes');
      
      expect(noDetection1, isNull);
      expect(noDetection2, isNull);
      expect(noDetection3, isNull);
      expect(noDetection4, isNull);
    });
  });
}
