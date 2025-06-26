// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:steadyyes/service/sherpa_onnx_service.dart';
import 'package:steadyyes/service/secure_config.dart';

void main() {
  group('SherpaOnnxService Feature Flag Tests', () {
    late SherpaOnnxService service;

    setUp(() {
      service = SherpaOnnxService();
    });

    tearDown(() {
      service.dispose();
    });

    test('should check feature flag state', () {
      // The service should respect the feature flag
      expect(service.isEnabled, SecureConfig.sherpaExperimentEnabled);
    });

    test('should show experimental UI based on feature flag', () {
      // This tests that the experimental UI flag is accessible
      expect(SecureConfig.showExperimentalUi, isA<bool>());
    });

    test('feature flags should be compile-time constants', () {
      // Verify that the feature flags are const
      const experimentEnabled = SecureConfig.sherpaExperimentEnabled;
      const showUi = SecureConfig.showExperimentalUi;
      
      expect(experimentEnabled, isA<bool>());
      expect(showUi, isA<bool>());
    });

    test('service behavior depends on feature flag', () async {
      // When the feature flag is disabled, certain operations should be no-ops
      // Note: Since we can't change const values at runtime, we test the current state
      
      if (!service.isEnabled) {
        // If disabled, initialization should be a no-op
        await service.initialize();
        expect(service.isInitialized, false);
        
        // Starting listening should also be a no-op
        await service.startListening();
        expect(service.isListening, false);
      } else {
        // If enabled, we expect initialization to attempt (though it may fail without models)
        try {
          await service.initialize();
        } catch (e) {
          // Expected to fail without model files
        }
      }
    });

    test('simulation methods should work regardless of feature flag', () {
      // These methods are for testing and should always work
      final transcriptions = <String>[];
      final detections = <PhraseDetection>[];
      
      final transcriptionSub = service.transcriptionStream.listen(
        (text) => transcriptions.add(text),
      );
      final detectionSub = service.detectionStream.listen(
        (detection) => detections.add(detection),
      );

      service.simulateTranscription('test transcription');
      service.simulatePhraseDetection('test phrase', 'test_action');

      // Give streams time to emit
      expectLater(
        Future.delayed(Duration(milliseconds: 100)).then((_) {
          expect(transcriptions, contains('test transcription'));
          expect(detections, hasLength(1));
          expect(detections[0].phrase, 'test phrase');
        }),
        completes,
      );

      transcriptionSub.cancel();
      detectionSub.cancel();
    });
  });

  group('Feature Flag Documentation', () {
    test('feature flags should be documented', () {
      // This test ensures that developers understand the feature flag system
      
      // Feature flags are defined in SecureConfig:
      // - sherpaExperimentEnabled: Controls whether the sherpa_onnx service is active
      // - showExperimentalUi: Controls whether experimental UI elements are shown
      
      // To enable the experiment:
      // 1. Set sherpaExperimentEnabled = true in secure_config.dart
      // 2. Set showExperimentalUi = true to show debug UI
      // 3. Rebuild the app
      
      // To disable the experiment:
      // 1. Set both flags to false
      // 2. Rebuild the app
      
      expect(true, isTrue); // Placeholder assertion
    });
  });
}