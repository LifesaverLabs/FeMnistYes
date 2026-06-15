// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Test to debug why "BREAK" uppercase isn't being detected

// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/phrase_config_manager.dart';
import 'package:safeword/service/phrase_detector.dart';

void main() {
  group('Break Case Sensitivity Debug', () {
    test('Test case sensitivity for BREAK detection', () async {
      // Load the actual configuration
      final phrasesFile = File('assets/phrases/default_phrases.json');
      final jsonContent = await phrasesFile.readAsString();
      final jsonData = json.decode(jsonContent);

      final config = PhraseConfig.fromJson(jsonData as Map<String, dynamic>);
      final detector = PhraseDetector(config: config);

      debugPrint('=== CASE SENSITIVITY DEBUG ===');
      debugPrint('Config case sensitive: ${config.caseSensitive}');
      debugPrint('Config allow partial matches: ${config.allowPartialMatches}');

      // Find the break phrase
      final breakPhrase = config.phrases.firstWhere(
        (final p) => p.phrase == 'break',
      );
      debugPrint('Break phrase: "${breakPhrase.phrase}"');
      debugPrint('Break regex: "${breakPhrase.regexPattern}"');
      debugPrint('Break variations: ${breakPhrase.variations}');

      // Test all case variations
      final testCases = [
        'break', // lowercase
        'Break', // title case
        'BREAK', // uppercase
        'brake', // lowercase variation
        'Brake', // title case variation
        'BRAKE', // uppercase variation
      ];

      for (final testCase in testCases) {
        final detection = detector.detectPhrase(testCase);
        if (detection != null) {
          debugPrint(
            '✅ DETECTED: "$testCase" -> phrase: "${detection.phrase}", action: ${detection.action}, confidence: ${detection.confidence}',
          );
        } else {
          debugPrint('❌ NOT DETECTED: "$testCase"');
        }
      }

      // Manual debug of the matching process for "BREAK"
      debugPrint('\n=== MANUAL MATCHING DEBUG FOR "BREAK" ===');
      const testText = 'BREAK';
      final normalizedText = config.caseSensitive
          ? testText
          : testText.toLowerCase();
      debugPrint('Original text: "$testText"');
      debugPrint('Normalized text: "$normalizedText"');
      debugPrint('Case sensitive mode: ${config.caseSensitive}');

      // Test exact phrase match
      final phraseToMatch = config.caseSensitive
          ? breakPhrase.phrase
          : breakPhrase.phrase.toLowerCase();
      final exactMatch = normalizedText == phraseToMatch;
      debugPrint('Phrase to match: "$phraseToMatch"');
      debugPrint('Exact phrase match: $exactMatch');

      // Test regex match
      if (breakPhrase.regexPattern?.isNotEmpty ?? false) {
        final regex = RegExp(
          breakPhrase.regexPattern!,
          caseSensitive: config.caseSensitive,
        );
        final regexMatch = regex.hasMatch(normalizedText);
        final fullMatch =
            regex.firstMatch(normalizedText)?.group(0) == normalizedText;
        debugPrint('Regex pattern: "${breakPhrase.regexPattern}"');
        debugPrint('Regex has match: $regexMatch');
        debugPrint('Regex full match: $fullMatch');
      }

      // Test variation matches
      for (final variation in breakPhrase.variations) {
        final variationToMatch = config.caseSensitive
            ? variation
            : variation.toLowerCase();
        final variationMatch = normalizedText == variationToMatch;
        debugPrint(
          'Variation "$variation" -> "$variationToMatch": $variationMatch',
        );
      }

      // All uppercase variations should be detected
      expect(
        detector.detectPhrase('BREAK'),
        isNotNull,
        reason: 'BREAK should be detected',
      );
      expect(
        detector.detectPhrase('BRAKE'),
        isNotNull,
        reason: 'BRAKE should be detected',
      );
    });
  });
}
