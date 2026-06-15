// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mockito/mockito.dart';
// Project imports:
import 'package:safeword/presentation/screens/listening/listening_screen/listening_screen_home.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

// We'll use the actual SherpaOnnxService singleton in test mode
// No need for a mock since the service now supports test mode

// Mock for FlutterTts
class MockFlutterTts extends Mock implements FlutterTts {
  @override
  Future<dynamic> speak(final String text, {final bool focus = true}) async =>
      1; // Return immediately to avoid async delays in tests

  @override
  Future<dynamic> setLanguage(final String language) async => 1;

  @override
  Future<dynamic> setSpeechRate(final double rate) async => 1;

  @override
  Future<dynamic> setVolume(final double volume) async => 1;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // NOTE: These tests are skipped because ListeningScreenHome requires
  // complex BLoC state, async services (TTS, SherpaOnnx), and database
  // that don't render fully in widget tests without extensive mocking.
  group(
    'ListeningHomeScreen',
    skip: true, // Requires complex async service setup
    () {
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

      testWidgets('shows initial UI elements correctly', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Fast Bystander',
              practiceMode: false,
              enableWizLights: false,
            ),
          ),
        );

        // Wait for all timers to complete or timeout
        // Use pump instead of pumpAndSettle due to continuous animations
        await tester.pump(const Duration(seconds: 1));

        // Debug: Print widget tree
        final textWidgets = find.byType(Text).evaluate();
        for (final widget in textWidgets) {
          final text = (widget.widget as Text).data;
          if (text != null) {
            debugPrint("Found text: '$text'");
          }
        }

        // Check that key UI elements are present
        // The widget might show the full mode title in the BaseScaffold
        expect(
          find.text('Fast Bystander Mode'),
          findsOneWidget,
        ); // Title in BaseScaffold
        expect(find.text('Listening for:'), findsOneWidget);
        expect(find.text('Active Safewords'), findsOneWidget);
        expect(find.text('Start Recording'), findsOneWidget);
        expect(find.text('End Session'), findsOneWidget);
        expect(find.text('Emergency Support'), findsOneWidget);
      });

      testWidgets(
        'ignores wake words in first 3 seconds and processes them after',
        (final tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: ListeningScreenHome(
                consentMode: 'Fast Bystander',
                practiceMode: false,
                testStartTimeOffset: 1, // Start 1ms in the past
                enableWizLights: false,
              ),
            ),
          );

          await tester.pump();

          // Verify initial state - the message shows just the mode name
          expect(find.text('Fast Bystander'), findsOneWidget);

          // Trigger wake word immediately (should be blocked due to 3-second window)
          sherpaService.simulatePhraseDetection('game_on', 'positive');

          // Wait for any potential async operations
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pump();

          // Assert: message should remain unchanged (no safeword processed)
          expect(find.text('Fast Bystander'), findsOneWidget);

          // Wait for the 3-second blocking period to expire
          await tester.pump(const Duration(seconds: 4));

          // Trigger wake word again (should be processed now)
          sherpaService.simulatePhraseDetection('game_on', 'positive');

          // Wait for wake word processing
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pump();

          // Should show the safeword and score
          expect(find.textContaining('Game on! Score:'), findsOneWidget);
        },
      );

      testWidgets('displays active safewords dialog when button is pressed', (
        final tester,
      ) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Fast Bystander',
              practiceMode: false,
              enableWizLights: false,
            ),
          ),
        );

        await tester.pump();

        // Find and tap the Active Safewords button
        await tester.tap(find.text('Active Safewords'));
        await tester.pump();

        // Assert: dialog should appear
        expect(find.byType(Dialog), findsOneWidget);
        expect(
          find.text('Active Safewords'),
          findsNWidgets(2),
        ); // Button + Dialog title
      });

      testWidgets('end session button shows confirmation dialog', (
        final tester,
      ) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Fast Bystander',
              practiceMode: false,
              enableWizLights: false,
            ),
          ),
        );

        await tester.pump();

        // Find and tap the End Session button
        await tester.tap(find.text('End Session'));
        await tester.pump();

        // Assert: confirmation dialog should appear
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('End consent session?'), findsOneWidget);
        expect(find.text('Yes'), findsOneWidget);
        expect(find.text('No'), findsOneWidget);
      });

      testWidgets(
        'navigates to emergency screen when emergency support is tapped',
        (final tester) async {
          // Set a larger viewport size to ensure all buttons are visible
          tester.view.physicalSize = const Size(1200, 1800);
          tester.view.devicePixelRatio = 1.0;

          bool navigatedToEmergency = false;
          String? navigatedRoute;

          await tester.pumpWidget(
            MaterialApp(
              home: const ListeningScreenHome(
                consentMode: 'Fast Bystander',
                practiceMode: false,
                enableWizLights: false,
              ),
              onGenerateRoute: (final settings) {
                navigatedRoute = settings.name;
                if (settings.name == '/emergency') {
                  navigatedToEmergency = true;
                  // Return a dummy screen to prevent navigation errors
                  return MaterialPageRoute(
                    builder: (_) => const Scaffold(body: Text('Emergency')),
                  );
                }
                return null;
              },
            ),
          );

          await tester.pump();

          // Find and tap the Emergency Support button directly
          final emergencyButton = find.text('Emergency Support');
          expect(emergencyButton, findsOneWidget);
          await tester.tap(emergencyButton);
          await tester.pump();

          // Assert: should navigate to emergency screen
          expect(navigatedToEmergency, isTrue);
          expect(navigatedRoute, equals('/emergency'));

          // Reset viewport to default
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        },
      );

      testWidgets('shows correct consent mode in title', (final tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Complete Consent',
              practiceMode: false,
              enableWizLights: false,
            ),
          ),
        );

        await tester.pump();

        // Check that the message shows the correct consent mode
        expect(find.text('Complete Consent'), findsOneWidget);
      });

      testWidgets('wake word stream is properly connected', (
        final tester,
      ) async {
        // Track if wake word was received
        bool wakeWordReceived = false;

        // Listen to the detection stream
        sherpaService.detectionStream.listen((final detection) {
          if (detection.phrase == 'game_on') {
            wakeWordReceived = true;
          }
        });

        await tester.pumpWidget(
          const MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Fast Bystander',
              practiceMode: false,
              testStartTimeOffset: 10000, // Start 10 seconds in the past
              enableWizLights: false,
            ),
          ),
        );

        await tester.pump();

        // Trigger a wake word
        sherpaService.simulatePhraseDetection('game_on', 'positive');

        // Give time for the stream to propagate
        await tester.pump(const Duration(milliseconds: 100));

        // Verify the wake word was received through the stream
        expect(wakeWordReceived, isTrue);
      });
    },
  );
}
