// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:convert';
import 'dart:io';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/phrase_config_manager.dart';
import 'package:safeword/service/phrase_detector.dart';

void main() {
  group('PhraseDetector - Break/Brake Integration Test', () {
    late PhraseConfig config;
    late PhraseDetector detector;

    setUp(() async {
      // Load the actual default phrases configuration
      final phrasesFile = File('assets/phrases/default_phrases.json');
      final jsonContent = await phrasesFile.readAsString();
      final jsonData = json.decode(jsonContent);
      
      config = PhraseConfig.fromJson(jsonData as Map<String, dynamic>);
      detector = PhraseDetector(config: config);
    });

    test('should detect "break" with actual config', () {
      final detection = detector.detectPhrase('break');
      
      expect(detection, isNotNull);
      expect(detection!.phrase, 'break');
      expect(detection.action, 'trial_emergency_stop');
      expect(detection.confidence, greaterThanOrEqualTo(0.9));
    });

    test('should detect "brake" with actual config', () {
      final detection = detector.detectPhrase('brake');
      
      expect(detection, isNotNull);
      expect(detection!.phrase, 'break');  // The main phrase is "break"
      expect(detection.action, 'trial_emergency_stop');
      expect(detection.confidence, greaterThanOrEqualTo(0.9));
    });

    test('should detect "Break" (capitalized) with actual config', () {
      final detection = detector.detectPhrase('Break');
      
      expect(detection, isNotNull);
      expect(detection!.phrase, 'break');
      expect(detection.action, 'trial_emergency_stop');
      expect(detection.confidence, greaterThanOrEqualTo(0.9));
    });

    test('should detect "Brake" (capitalized) with actual config', () {
      final detection = detector.detectPhrase('Brake');
      
      expect(detection, isNotNull);
      expect(detection!.phrase, 'break');
      expect(detection.action, 'trial_emergency_stop');
      expect(detection.confidence, greaterThanOrEqualTo(0.9));
    });

    test('should detect "BREAK" (uppercase) with actual config', () {
      final detection = detector.detectPhrase('BREAK');
      
      expect(detection, isNotNull);
      expect(detection!.phrase, 'break');
      expect(detection.action, 'trial_emergency_stop');
      expect(detection.confidence, greaterThanOrEqualTo(0.9));
    });

    test('should detect "BRAKE" (uppercase) with actual config', () {
      final detection = detector.detectPhrase('BRAKE');
      
      expect(detection, isNotNull);
      expect(detection!.phrase, 'break');
      expect(detection.action, 'trial_emergency_stop');
      expect(detection.confidence, greaterThanOrEqualTo(0.9));
    });

    test('should detect "brake word" variation with actual config', () {
      final detection = detector.detectPhrase('brake word');
      
      expect(detection, isNotNull);
      expect(detection!.phrase, 'break');
      expect(detection.action, 'trial_emergency_stop');
      expect(detection.confidence, greaterThanOrEqualTo(0.9));
    });

    test('should detect "break word" variation with actual config', () {
      final detection = detector.detectPhrase('break word');
      
      expect(detection, isNotNull);
      expect(detection!.phrase, 'break');
      expect(detection.action, 'trial_emergency_stop');
      expect(detection.confidence, greaterThanOrEqualTo(0.9));
    });

    test('should NOT detect similar words', () {
      // These should NOT be detected as "break"
      final detection1 = detector.detectPhrase('breaking');
      final detection2 = detector.detectPhrase('braking');
      final detection3 = detector.detectPhrase('breaks');
      final detection4 = detector.detectPhrase('brakes');
      final detection5 = detector.detectPhrase('breakpoint');
      final detection6 = detector.detectPhrase('breakfast');
      
      expect(detection1, isNull);
      expect(detection2, isNull);
      expect(detection3, isNull);
      expect(detection4, isNull);
      expect(detection5, isNull);
      expect(detection6, isNull);
    });

    test('should detect break/brake in context', () {
      // Test detection in realistic speech contexts
      final detection1 = detector.detectPhrase('I need a break');
      final detection2 = detector.detectPhrase('hit the brake');
      final detection3 = detector.detectPhrase('Break now please');
      final detection4 = detector.detectPhrase('Brake immediately');
      
      // With allowPartialMatches: false, these should NOT be detected
      // because the whole transcript doesn't match exactly
      expect(detection1, isNull);
      expect(detection2, isNull);
      expect(detection3, isNull);
      expect(detection4, isNull);
      
      // Only exact matches should work
      final exactDetection1 = detector.detectPhrase('break');
      final exactDetection2 = detector.detectPhrase('brake');
      
      expect(exactDetection1, isNotNull);
      expect(exactDetection2, isNotNull);
    });

    test('should handle break/brake with extra whitespace', () {
      final detection1 = detector.detectPhrase('  break  ');
      final detection2 = detector.detectPhrase('\tbrake\t');
      final detection3 = detector.detectPhrase('  Break  ');
      final detection4 = detector.detectPhrase('\nBrake\n');
      
      expect(detection1, isNotNull);
      expect(detection1!.action, 'trial_emergency_stop');
      
      expect(detection2, isNotNull);
      expect(detection2!.action, 'trial_emergency_stop');
      
      expect(detection3, isNotNull);
      expect(detection3!.action, 'trial_emergency_stop');
      
      expect(detection4, isNotNull);
      expect(detection4!.action, 'trial_emergency_stop');
    });

    test('should detect all phrases are properly loaded', () {
      // Verify the configuration has all expected phrases
      final phraseNames = config.phrases.map((final p) => p.phrase).toSet();
      
      // Check that critical safety phrases are present
      expect(phraseNames, contains('break'));
      expect(phraseNames, contains('stop'));
      expect(phraseNames, contains('red light'));
      expect(phraseNames, contains('yellow light'));
      expect(phraseNames, contains('green light'));
      expect(phraseNames, contains("you're hurting me"));
      
      // Find the break phrase specifically
      final breakPhrase = config.phrases.firstWhere((final p) => p.phrase == 'break');
      
      // Verify it has the expected variations
      expect(breakPhrase.variations, contains('brake'));
      expect(breakPhrase.variations, contains('break'));
      expect(breakPhrase.variations, contains('brake word'));
      expect(breakPhrase.variations, contains('break word'));
      
      // Verify it has the correct action
      expect(breakPhrase.action, 'trial_emergency_stop');
      
      // Verify it has the correct confidence threshold
      expect(breakPhrase.confidenceThreshold, 0.9);
    });
  });
}
