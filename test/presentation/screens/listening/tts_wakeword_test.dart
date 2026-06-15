// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mockito/annotations.dart';
// Project imports:
import 'package:safeword/presentation/screens/listening/listening_screen/listening_screen_home.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

@GenerateMocks([FlutterTts])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TTS Wake Word Prevention', () {
    late SherpaOnnxService sherpaService;

    setUp(() {
      sherpaService = SherpaOnnxService();
      // Enable test mode to control service behavior
      sherpaService.enableTestMode(isListening: true);
    });

    tearDown(() {
      // Disable test mode to restore normal operation
      sherpaService.disableTestMode();
    });

    testWidgets('should construct ListeningScreenHome widget', (
      final WidgetTester tester,
    ) async {
      // Build the widget
      await tester.pumpWidget(
        const MaterialApp(
          home: ListeningScreenHome(
            consentMode: 'Complete Consent',
            practiceMode: false,
            testStartTimeOffset: 4000, // Skip 3-second startup delay
          ),
        ),
      );

      // Use pump() instead of pumpAndSettle() because ListeningScreenHome
      // has periodic timers that would cause pumpAndSettle() to timeout
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify the widget is present
      expect(find.byType(ListeningScreenHome), findsOneWidget);

      // Note: Full TTS wake word prevention testing (checking that wake words are
      // ignored during TTS and processed after) requires integration tests with
      // full app context including BlocProviders, database, and services.
      // This unit test verifies basic widget construction.
    });

    testWidgets('can simulate phrase detection', (
      final WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ListeningScreenHome(
            consentMode: 'Complete Consent',
            practiceMode: false,
            testStartTimeOffset: 4000, // Skip 3-second startup delay
          ),
        ),
      );

      // Use pump() instead of pumpAndSettle() because ListeningScreenHome
      // has periodic timers that would cause pumpAndSettle() to timeout
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Test that the sherpa service can simulate detection
      // Actual behavior verification requires integration tests
      sherpaService.simulatePhraseDetection('yes_yes', 'positive');
      await tester.pump();

      // Verify the widget is present and functional
      expect(find.byType(ListeningScreenHome), findsOneWidget);
    });
  });
}
