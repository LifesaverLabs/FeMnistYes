// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/services.dart';
// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/phrase_config_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PhraseEntry', () {
    test('should create from JSON', () {
      final json = {
        'phrase': 'red light',
        'regexPattern': r'red\s*lights?',
        'variations': ['red light', 'redlight'],
        'action': 'emergency_stop',
        'confidence': 0.85,
      };

      final entry = PhraseEntry.fromJson(json);

      expect(entry.phrase, 'red light');
      expect(entry.regexPattern, r'red\s*lights?');
      expect(entry.variations, ['red light', 'redlight']);
      expect(entry.action, 'emergency_stop');
      expect(entry.confidenceThreshold, 0.85);
    });

    test('should handle missing optional fields', () {
      final json = {
        'phrase': 'test phrase',
        'variations': <String>[],
        'action': 'test_action',
      };

      final entry = PhraseEntry.fromJson(json);

      expect(entry.phrase, 'test phrase');
      expect(entry.regexPattern, isNull);
      expect(entry.variations, isEmpty);
      expect(entry.action, 'test_action');
      expect(entry.confidenceThreshold, 0.8); // default value
    });

    test('should convert to JSON', () {
      final entry = PhraseEntry(
        phrase: 'yellow light',
        regexPattern: r'yellow\s*lights?',
        variations: ['yellow light', 'yellowlight'],
        action: 'pause_warning',
        confidenceThreshold: 0.9,
      );

      final json = entry.toJson();

      expect(json['phrase'], 'yellow light');
      expect(json['regexPattern'], r'yellow\s*lights?');
      expect(json['variations'], ['yellow light', 'yellowlight']);
      expect(json['action'], 'pause_warning');
      expect(json['confidence'], 0.9);
    });
  });

  group('PhraseConfig', () {
    test('should create from JSON', () {
      final json = {
        'caseSensitive': false,
        'allowPartialMatches': true,
        'phrases': [
          {
            'phrase': 'test phrase 1',
            'variations': <String>[],
            'action': 'action1',
            'confidence': 0.8,
          },
          {
            'phrase': 'test phrase 2',
            'variations': ['variant1', 'variant2'],
            'action': 'action2',
            'confidence': 0.9,
          },
        ],
      };

      final config = PhraseConfig.fromJson(json);

      expect(config.caseSensitive, false);
      expect(config.allowPartialMatches, true);
      expect(config.phrases.length, 2);
      expect(config.phrases[0].phrase, 'test phrase 1');
      expect(config.phrases[1].phrase, 'test phrase 2');
    });

    test('should handle default values', () {
      final json = {'phrases': <Map<String, dynamic>>[]};

      final config = PhraseConfig.fromJson(json);

      expect(config.caseSensitive, false);
      expect(config.allowPartialMatches, false);
      expect(config.phrases, isEmpty);
    });

    test('should convert to JSON', () {
      final config = PhraseConfig(
        phrases: [
          PhraseEntry(
            phrase: 'green light',
            variations: ['green light', 'greenlight'],
            action: 'continue_safe',
            confidenceThreshold: 0.85,
          ),
        ],
        caseSensitive: true,
        allowPartialMatches: false,
      );

      final json = config.toJson();

      expect(json['caseSensitive'], true);
      expect(json['allowPartialMatches'], false);
      expect(json['phrases'], hasLength(1));
      final phrases = json['phrases'] as List<dynamic>;
      final firstPhrase = phrases[0] as Map<String, dynamic>;
      expect(firstPhrase['phrase'], 'green light');
    });
  });

  group('PhraseConfigManager', () {
    late PhraseConfigManager manager;
    late Directory tempDir;

    setUp(() async {
      manager = PhraseConfigManager();
      // Create a temporary directory for testing
      tempDir = await Directory.systemTemp.createTemp('phrase_config_test');
      // path_provider has no native impl in the unit runner — point
      // getApplicationDocumentsDirectory at the temp dir so initialize()
      // can actually read/write the config file.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (final call) async => tempDir.path,
          );
    });

    tearDown(() async {
      manager.dispose();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          );
      // Clean up temp directory
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('should provide config stream', () {
      expect(manager.configChanges, isA<Stream<PhraseConfig>>());
    });

    test('should start with null config', () {
      expect(manager.config, isNull);
    });

    test('should handle JSON parsing errors gracefully', () async {
      // Create a test file with invalid JSON
      final testFile = File('${tempDir.path}/invalid.json');
      testFile.writeAsStringSync('{ invalid json }');

      // This should not throw
      await manager.loadConfig();

      // Should fall back to default or empty config
      expect(manager.config, isNotNull);
    });

    test('should update configuration', () async {
      // Initialize manager first
      await manager.initialize();

      final newConfig = PhraseConfig(
        phrases: [
          PhraseEntry(
            phrase: 'new phrase',
            variations: ['new phrase'],
            action: 'new_action',
            confidenceThreshold: 0.95,
          ),
        ],
        caseSensitive: true,
        allowPartialMatches: true,
      );

      // Listen for config changes
      final configChanges = <PhraseConfig>[];
      final subscription = manager.configChanges.listen(configChanges.add);

      await manager.updateConfig(newConfig);

      // Wait for stream to emit
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(configChanges, isNotEmpty);
      expect(manager.config?.caseSensitive, true);
      expect(manager.config?.phrases.length, 1);
      expect(manager.config?.phrases[0].phrase, 'new phrase');

      await subscription.cancel();
    });

    test('should add phrase to configuration', () async {
      // Initialize with empty config
      await manager.initialize();
      await manager.updateConfig(
        PhraseConfig(
          phrases: [],
          caseSensitive: false,
          allowPartialMatches: false,
        ),
      );

      final newPhrase = PhraseEntry(
        phrase: 'added phrase',
        variations: ['added phrase'],
        action: 'added_action',
        confidenceThreshold: 0.88,
      );

      await manager.addPhrase(newPhrase);

      expect(manager.config?.phrases.length, 1);
      expect(manager.config?.phrases[0].phrase, 'added phrase');
    });

    test('should remove phrase from configuration', () async {
      // Initialize with some phrases
      await manager.initialize();
      await manager.updateConfig(
        PhraseConfig(
          phrases: [
            PhraseEntry(
              phrase: 'phrase to keep',
              variations: [],
              action: 'keep',
              confidenceThreshold: 0.8,
            ),
            PhraseEntry(
              phrase: 'phrase to remove',
              variations: [],
              action: 'remove',
              confidenceThreshold: 0.8,
            ),
          ],
          caseSensitive: false,
          allowPartialMatches: false,
        ),
      );

      await manager.removePhrase('phrase to remove');

      expect(manager.config?.phrases.length, 1);
      expect(manager.config?.phrases[0].phrase, 'phrase to keep');
    });

    test('should throw when updating without initialization', () async {
      final newConfig = PhraseConfig(
        phrases: [],
        caseSensitive: false,
        allowPartialMatches: false,
      );

      expect(() => manager.updateConfig(newConfig), throwsException);
    });

    test('should throw when adding phrase without config', () async {
      final phrase = PhraseEntry(
        phrase: 'test',
        variations: [],
        action: 'test',
        confidenceThreshold: 0.8,
      );

      expect(() => manager.addPhrase(phrase), throwsException);
    });
  });
}
