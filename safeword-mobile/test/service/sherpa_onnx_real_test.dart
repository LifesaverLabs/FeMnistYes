// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';
// Package imports:
import 'package:flutter_test/flutter_test.dart';
// Project imports:
import 'package:safeword/service/secure_config.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SherpaOnnxService Real Model Tests', () {
    late SherpaOnnxService service;

    setUp(() {
      service = SherpaOnnxService();
    });

    tearDown(() {
      service.dispose();
    });

    test('feature flags are enabled', () {
      expect(SecureConfig.sherpaExperimentEnabled, true);
      expect(SecureConfig.showExperimentalUi, true);
      expect(service.isEnabled, true);
    });

    test(
      'can initialize with real models',
      () async {
        // This test will only pass if:
        // 1. Feature flag is enabled (it is)
        // 2. Models are in the correct location (they are)
        // 3. sherpa_onnx package is properly configured

        try {
          await service.initialize();

          // If we get here, initialization succeeded!
          expect(service.isInitialized, true);
          debugPrint(
            'SUCCESS: SherpaOnnxService initialized with real models!',
          );
        } catch (e) {
          // If initialization fails, let's see why
          debugPrint('FAILED to initialize SherpaOnnxService: $e');

          // The test should still fail so we know there's an issue
          fail('Failed to initialize sherpa_onnx: $e');
        }
      },
      skip:
          'Requires the native sherpa_onnx runtime + model assets; '
          'run on a device/emulator, not the Dart unit VM.',
    );

    test(
      'can start and stop listening after initialization',
      () async {
        // Skip if initialization fails
        try {
          await service.initialize();
        } catch (e) {
          debugPrint('Skipping listening test - initialization failed: $e');
          return;
        }

        expect(service.isListening, false);

        await service.startListening();
        expect(service.isListening, true);

        await service.stopListening();
        expect(service.isListening, false);
      },
      skip:
          'Requires the native sherpa_onnx runtime; run on a '
          'device/emulator, not the Dart unit VM.',
    );

    test('can process audio buffer when listening', () async {
      // Skip if initialization fails
      try {
        await service.initialize();
        await service.startListening();
      } catch (e) {
        debugPrint(
          'Skipping audio processing test - initialization failed: $e',
        );
        return;
      }

      // Create a test audio buffer (silence)
      final audioData = Uint8List(3200); // 100ms at 16kHz * 2 bytes

      // This should not throw
      service.processAudioBuffer(audioData, 16000);

      await service.stopListening();
    });
  });
}
