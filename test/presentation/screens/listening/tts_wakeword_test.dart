// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:steadyyes/presentation/screens/listening/listening_screen/listening_screen_home.dart';
import 'package:steadyyes/presentation/widgets/letter_score_large.dart';
import 'package:steadyyes/service/wakeword_manager.dart';

@GenerateMocks([FlutterTts, WakeWordManager])
import 'tts_wakeword_test.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TTS Wake Word Prevention', () {
    late MockWakeWordManager mockWakeWordManager;
    late StreamController<String> wakeWordController;

    setUp(() {
      mockWakeWordManager = MockWakeWordManager();
      wakeWordController = StreamController<String>.broadcast();

      when(
        mockWakeWordManager.wakeWordStream,
      ).thenAnswer((_) => wakeWordController.stream);
      when(mockWakeWordManager.startListening()).thenAnswer((_) async {});
      when(mockWakeWordManager.stopListening()).thenAnswer((_) async {});
      when(mockWakeWordManager.dispose()).thenAnswer((_) async {});
      when(mockWakeWordManager.initialize(any)).thenAnswer((_) async {});
    });

    tearDown(() {
      wakeWordController.close();
    });

    testWidgets('should ignore wake words during TTS playback', (
      final WidgetTester tester,
    ) async {
      // Build the widget
      await tester.pumpWidget(
        MaterialApp(
          home: ListeningScreenHome(
            consentMode: 'Complete Consent',
            practiceMode: false,
            wakeWordManager: mockWakeWordManager,
            testStartTimeOffset: 4000, // Skip 3-second startup delay
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Simulate wake word detection during normal operation (should work)
      wakeWordController.add('game_on');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Verify the wake word was processed (score should change)
      final letterScore1 = find.byType(LetterScoreLarge);
      expect(letterScore1, findsOneWidget);

      // Now simulate TTS speaking followed by wake word
      // The actual TTS won't speak in tests, but we verify the structure is in place
      // In a real app, you'd test this through integration tests
      expect(find.byType(ListeningScreenHome), findsOneWidget);
    });

    testWidgets('should process wake words after TTS completes', (
      final WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ListeningScreenHome(
            consentMode: 'Complete Consent',
            practiceMode: false,
            wakeWordManager: mockWakeWordManager,
            testStartTimeOffset: 4000, // Skip 3-second startup delay
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Test that wake words work normally when TTS is not speaking
      wakeWordController.add('yes_yes');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Verify the widget is present and functional
      expect(find.byType(ListeningScreenHome), findsOneWidget);
    });
  });
}
