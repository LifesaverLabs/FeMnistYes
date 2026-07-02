// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
// Package imports:
import 'package:flutter_test/flutter_test.dart';
// Project imports:
import 'package:safeword/service/phrase_config_manager.dart';
import 'package:safeword/service/phrase_detector.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Sherpa ONNX Integration Tests', () {
    late SherpaOnnxService service;
    late PhraseConfigManager configManager;
    late PhraseDetector detector;
    late Directory tempDir;

    setUp(() async {
      service = SherpaOnnxService();
      configManager = PhraseConfigManager();

      // path_provider has no native impl in the unit runner — point
      // getApplicationDocumentsDirectory at a temp dir so the config
      // manager can persist (addPhrase/updateConfig need a real file).
      tempDir = await Directory.systemTemp.createTemp('sherpa_integration');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (final call) async => tempDir.path,
          );

      // Initialize config manager with test configuration
      await configManager.initialize();

      // Create phrase detector with loaded config
      if (configManager.config != null) {
        detector = PhraseDetector(config: configManager.config!);
      }
    });

    tearDown(() async {
      service.dispose();
      configManager.dispose();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          );
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('complete phrase detection workflow', () async {
      // This test demonstrates the full workflow from transcription to phrase detection

      // Set up listeners for events
      final transcriptions = <String>[];
      final detections = <PhraseDetection>[];

      final transcriptionSub = service.transcriptionStream.listen((final text) {
        transcriptions.add(text);

        // In real implementation, this would be in the service
        if (configManager.config != null) {
          final detection = detector.detectPhrase(text);
          if (detection != null) {
            detections.add(detection);
          }
        }
      });

      // Simulate transcriptions
      service.simulateTranscription('The traffic light is red');
      service.simulateTranscription('red light');
      service.simulateTranscription('yes yes');
      service.simulateTranscription('you are hurting me');

      // Wait for processing
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // Verify results
      expect(transcriptions, hasLength(4));
      expect(detections, hasLength(3)); // Should detect 3 phrases

      // Verify specific detections
      final redLightDetection = detections.firstWhere(
        (final d) => d.action == 'emergency_stop',
      );
      expect(redLightDetection.phrase, 'red light');

      final consentDetection = detections.firstWhere(
        (final d) => d.action == 'enthusiastic_consent',
      );
      expect(consentDetection.phrase, 'yes yes');

      final distressDetection = detections.firstWhere(
        (final d) => d.action == 'distress_alert',
      );
      expect(distressDetection.phrase, "you're hurting me");

      await transcriptionSub.cancel();
    });

    test('dynamic phrase configuration update', () async {
      if (configManager.config == null) {
        return;
      }

      // Listen for configuration changes
      final configChanges = <PhraseConfig>[];
      final configSub = configManager.configChanges.listen(configChanges.add);

      // Add a new phrase
      await configManager.addPhrase(
        PhraseEntry(
          phrase: 'custom phrase',
          variations: ['custom phrase'],
          action: 'custom_action',
          confidenceThreshold: 0.9,
        ),
      );

      // Wait for update
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // Verify configuration was updated
      expect(configChanges, isNotEmpty);
      final updatedConfig = configChanges.last;
      final customPhrase = updatedConfig.phrases.firstWhere(
        (final p) => p.phrase == 'custom phrase',
      );
      expect(customPhrase.action, 'custom_action');

      await configSub.cancel();
    });

    test('phrase detection with sliding window', () async {
      if (configManager.config == null) {
        return;
      }

      // Test that phrases can be detected across multiple transcriptions
      final detections = <PhraseDetection>[];

      // Simulate a conversation that forms phrases across utterances
      final utterances = ['I said yes', 'yes', 'yes', 'that means yes yes yes'];

      for (final utterance in utterances) {
        final detection = detector.detectPhrase(utterance);
        if (detection != null) {
          detections.add(detection);
        }
      }

      // Should detect both 'yes yes' and 'yes yes yes'
      expect(detections, hasLength(greaterThanOrEqualTo(2)));

      final hasYesYes = detections.any((final d) => d.phrase == 'yes yes');
      final hasYesYesYes = detections.any(
        (final d) => d.phrase == 'yes yes yes',
      );

      expect(hasYesYes || hasYesYesYes, isTrue);
    });

    test('regex pattern matching variations', () async {
      if (configManager.config == null) {
        return;
      }

      // Test various forms of the same phrase
      final variations = [
        "you're hurting me",
        'you are hurting me',
        "YOU'RE HURTING ME",
        'You Are Hurting Me',
      ];

      final detections = <PhraseDetection>[];
      for (final text in variations) {
        final detection = detector.detectPhrase(text);
        if (detection != null) {
          detections.add(detection);
        }
      }

      // All variations should be detected
      expect(detections, hasLength(variations.length));
      expect(
        detections.every((final d) => d.action == 'distress_alert'),
        isTrue,
      );
    });

    test('confidence scoring', () async {
      if (configManager.config == null) {
        return;
      }

      // Test confidence scores for different match types
      final exactMatch = detector.detectPhrase('red light');
      final regexMatch = detector.detectPhrase('red lights');

      expect(exactMatch, isNotNull);
      expect(regexMatch, isNotNull);

      // Exact matches should have higher confidence
      expect(exactMatch!.confidence, greaterThan(regexMatch!.confidence));

      // Both should meet minimum threshold
      expect(exactMatch.confidence, greaterThanOrEqualTo(0.8));
      expect(regexMatch.confidence, greaterThanOrEqualTo(0.8));
    });

    test('error handling and recovery', () async {
      // Test that the system handles errors gracefully

      // Simulate various error conditions
      service.processAudioBuffer(Uint8List(0), 16000); // Empty buffer
      service.processAudioBuffer(Uint8List(1), 16000); // Too small buffer

      // Service should continue functioning
      service.simulateTranscription('test after errors');

      final transcriptions = <String>[];
      final sub = service.transcriptionStream.listen(transcriptions.add);

      service.simulateTranscription('final test');

      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(transcriptions, contains('final test'));

      await sub.cancel();
    });
  });

  group('Performance Tests', () {
    test('phrase detection performance', () async {
      final config = PhraseConfig(
        phrases: List.generate(
          100,
          (final i) => PhraseEntry(
            phrase: 'phrase $i',
            regexPattern: 'phrase\\s+$i',
            variations: ['phrase$i', 'phrase $i'],
            action: 'action_$i',
            confidenceThreshold: 0.8,
          ),
        ),
        caseSensitive: false,
        allowPartialMatches: false,
      );

      final detector = PhraseDetector(config: config);

      // Measure detection time
      final stopwatch = Stopwatch()..start();

      for (int i = 0; i < 1000; i++) {
        detector.detectPhrase('phrase ${i % 100}');
      }

      stopwatch.stop();

      // Should complete 1000 detections quickly
      expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      debugPrint('Detected 1000 phrases in ${stopwatch.elapsedMilliseconds}ms');
    });
  });
}
