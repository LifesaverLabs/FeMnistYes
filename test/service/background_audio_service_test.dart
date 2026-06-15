// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/service/background_audio_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BackgroundAudioService', () {
    late BackgroundAudioService service;

    setUp(() {
      service = BackgroundAudioService();
    });

    group('State Management', () {
      test('should initialize with correct default state', () {
        expect(service.isRunning, isFalse);
        expect(service.isBackgrounded, isFalse);
      });

      test('should be singleton instance', () {
        final instance1 = BackgroundAudioService();
        final instance2 = BackgroundAudioService();

        expect(identical(instance1, instance2), isTrue);
      });
    });

    group('Lifecycle Management', () {
      test('should track backgrounded state', () async {
        expect(service.isBackgrounded, isFalse);

        // Simulate backgrounding (won't actually update notification without running service)
        await service.onAppBackgrounded();
        expect(service.isBackgrounded, isTrue);

        // Simulate foregrounding
        await service.onAppForegrounded();
        expect(service.isBackgrounded, isFalse);
      });

      test(
        'should handle multiple background/foreground transitions',
        () async {
          expect(service.isBackgrounded, isFalse);

          // Multiple transitions
          await service.onAppBackgrounded();
          expect(service.isBackgrounded, isTrue);

          await service.onAppForegrounded();
          expect(service.isBackgrounded, isFalse);

          await service.onAppBackgrounded();
          expect(service.isBackgrounded, isTrue);

          await service.onAppForegrounded();
          expect(service.isBackgrounded, isFalse);
        },
      );
    });

    group('Stop Listening', () {
      test('should handle stop when not running', () async {
        // Should not throw when stopping without starting
        expect(service.isRunning, isFalse);
        await service.stopBackgroundListening();
        expect(service.isRunning, isFalse);
      });

      test('should clean up state on dispose', () async {
        // Should not throw on dispose
        expect(() async => service.dispose(), returnsNormally);
      });
    });

    // Note: Full integration tests with Sherpa, AudioRecorder, and platform-specific
    // behavior require physical devices and can't be fully tested in unit tests.
    // The following scenarios require integration testing:
    // - iOS: AVAudioSession configuration and notification handling
    // - Android: Foreground service lifecycle and notification management
    // - Audio recording and processing through SherpaOnnxService
    // - Wake word detection while app is backgrounded
    // - Automatic foreground return on safeword detection
  });
}
