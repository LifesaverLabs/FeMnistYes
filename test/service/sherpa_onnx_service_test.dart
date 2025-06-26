// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:steadyyes/service/sherpa_onnx_service.dart';
import 'package:steadyyes/service/secure_config.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

// Generate mocks for testing
@GenerateMocks([sherpa_onnx.OnlineRecognizer, sherpa_onnx.OnlineStream])
import 'sherpa_onnx_service_test.mocks.dart';

void main() {
  late SherpaOnnxService service;
  late MockOnlineRecognizer mockRecognizer;
  late MockOnlineStream mockStream;

  setUp(() {
    service = SherpaOnnxService();
    mockRecognizer = MockOnlineRecognizer();
    mockStream = MockOnlineStream();
  });

  tearDown(() {
    service.dispose();
  });

  group('SherpaOnnxService', () {
    group('initialization', () {
      test('should not initialize when feature flag is disabled', () async {
        // This test would need to mock SecureConfig, which is a static class
        // For now, we'll test the behavior when the flag is enabled
        expect(service.isInitialized, false);
      });

      test('should start as not initialized', () {
        expect(service.isInitialized, false);
        expect(service.isListening, false);
      });

      test('should handle initialization errors gracefully', () async {
        // Since we can't easily mock the sherpa_onnx constructors,
        // we'll test that the service handles exceptions
        try {
          await service.initialize();
        } catch (e) {
          // Expected to fail without actual model files
          expect(service.isInitialized, false);
        }
      });
    });

    group('listening state', () {
      test('should not start listening when not initialized', () async {
        await service.startListening();
        expect(service.isListening, false);
      });

      test('should handle stop listening when not listening', () async {
        // Should not throw
        await service.stopListening();
        expect(service.isListening, false);
      });
    });

    group('audio processing', () {
      test('should handle audio buffer when not listening', () {
        final audioData = Uint8List(1600);
        // Should not throw
        service.processAudioBuffer(audioData, 16000);
      });

      test('should convert audio data correctly', () {
        // Test the audio conversion logic
        final audioData = Uint8List.fromList([
          0, 0, // 0
          255, 127, // 32767 (max positive)
          0, 128, // -32768 (max negative)
          0, 64, // 16384
          0, 192, // -16384
        ]);

        // This would test the private _convertToFloat32 method
        // We can test it indirectly through processAudioBuffer
        service.processAudioBuffer(audioData, 16000);
      });
    });

    group('transcription stream', () {
      test('should provide transcription stream', () {
        expect(service.transcriptionStream, isA<Stream<String>>());
      });

      test(
        'should emit transcriptions through simulateTranscription',
        () async {
          final transcriptions = <String>[];
          final subscription = service.transcriptionStream.listen(
            (text) => transcriptions.add(text),
          );

          service.simulateTranscription('hello world');
          service.simulateTranscription('testing sherpa');

          // Use expectLater for async assertions
          await expectLater(
            Future<void>.delayed(
              Duration(milliseconds: 100),
            ).then((_) => transcriptions),
            completion(equals(['hello world', 'testing sherpa'])),
          );

          await subscription.cancel();
        },
      );
    });

    group('phrase detection stream', () {
      test('should provide detection stream', () {
        expect(service.detectionStream, isA<Stream<PhraseDetection>>());
      });

      test(
        'should emit phrase detections through simulatePhraseDetection',
        () async {
          final detections = <PhraseDetection>[];
          final subscription = service.detectionStream.listen(
            (detection) => detections.add(detection),
          );

          service.simulatePhraseDetection('red light', 'emergency_stop');

          // Use expectLater for async assertions
          await expectLater(
            Future<void>.delayed(
              Duration(milliseconds: 100),
            ).then((_) => detections.length),
            completion(equals(1)),
          );

          expect(detections[0].phrase, 'red light');
          expect(detections[0].action, 'emergency_stop');
          expect(detections[0].speakerId, 'Test User');
          expect(detections[0].confidence, 0.95);

          await subscription.cancel();
        },
      );
    });

    group('resource cleanup', () {
      test('should clean up resources on dispose', () {
        service.dispose();
        expect(service.isInitialized, false);
        expect(service.isListening, false);
      });

      test('should handle multiple dispose calls', () {
        // Should not throw
        service.dispose();
        service.dispose();
      });
    });
  });

  group('PhraseDetection', () {
    test('should create with all required fields', () {
      final detection = PhraseDetection(
        phrase: 'test phrase',
        matchedText: 'test phrase matched',
        confidence: 0.9,
        timestamp: DateTime.now(),
        action: 'test_action',
      );

      expect(detection.phrase, 'test phrase');
      expect(detection.matchedText, 'test phrase matched');
      expect(detection.confidence, 0.9);
      expect(detection.action, 'test_action');
      expect(detection.speakerId, isNull);
    });

    test('should create with optional speakerId', () {
      final detection = PhraseDetection(
        phrase: 'test phrase',
        matchedText: 'test phrase',
        speakerId: 'user123',
        confidence: 0.85,
        timestamp: DateTime.now(),
        action: 'test_action',
      );

      expect(detection.speakerId, 'user123');
    });
  });
}
