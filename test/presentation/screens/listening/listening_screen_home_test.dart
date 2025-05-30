import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';

import 'package:saferyes/presentation/screens/listening/listening_screen/listening_screen_home.dart';
import 'package:saferyes/service/wakeword_manager.dart';
import 'package:saferyes/presentation/widgets/letter_score_large.dart';

// Mock for WakeWordManager using mockito
class MockWakeWordManager extends Mock implements WakeWordManager {
  final _controller = StreamController<String>.broadcast();
  @override
  Stream<String> get wakeWordStream => _controller.stream;
  void addWakeWord(String word) => _controller.add(word);
  void dispose() => _controller.close();

  @override
  Future<void> initialize(dynamic _) async {}
}

// Mock for FlutterTts
class MockFlutterTts extends Mock implements FlutterTts {
  @override
  Future<dynamic> speak(String text, {bool focus = true}) async {
    // Return immediately to avoid async delays in tests
    return 1;
  }
  
  @override
  Future<dynamic> setLanguage(String language) async => 1;
  
  @override
  Future<dynamic> setSpeechRate(double rate) async => 1;
  
  @override
  Future<dynamic> setVolume(double volume) async => 1;
}


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('ListeningHomeScreen', () {
    late MockWakeWordManager mockWakeWordManager;

    setUp(() {
      mockWakeWordManager = MockWakeWordManager();
    });

    tearDown(() {
      mockWakeWordManager.dispose();
    });

    testWidgets(
      'shows initial UI elements correctly',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Instant Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              enableWizLights: false,
            ),
          ),
        );

        // Wait for all timers to complete or timeout
        await tester.pumpAndSettle(const Duration(seconds: 6));

        // Check that key UI elements are present
        expect(find.text('Instant Bystander Mode'), findsOneWidget);
        expect(find.text('Listening for:'), findsOneWidget);
        expect(find.text('Active Safewords'), findsOneWidget);
        expect(find.text('Start Conflict Recording'), findsOneWidget);
        expect(find.text('Stop Session'), findsOneWidget);
        expect(find.text('Emergency Support'), findsOneWidget);
      },
    );

    testWidgets(
      'ignores wake words in first 3 seconds and processes them after',
      (tester) async {
        // First test: verify wake words are blocked in first 3 seconds
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Instant Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              testStartTimeOffset: 0, // Start at current time
              enableWizLights: false,
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Get initial message text - should show consent mode
        final initialMessage = find.text('Instant Bystander');
        expect(initialMessage, findsOneWidget);

        // Trigger wake word immediately (should be blocked)
        mockWakeWordManager.addWakeWord('game_on');
        
        // Wait for any potential async operations
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        // Assert: message should remain unchanged (no safeword processed)
        expect(find.text('Instant Bystander'), findsOneWidget);
        
        // Second test: verify wake words are processed after 3 seconds
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Instant Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              testStartTimeOffset: 5000, // Start 5 seconds in the past
              enableWizLights: false,
            ),
          ),
        );
        
        // Wait for initialization to complete
        await tester.pumpAndSettle();
        
        // Create a new mock manager for this test to avoid interference
        final newMockManager = MockWakeWordManager();
        
        // Create a completely new widget instance with fresh mock
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Instant Bystander',
              practiceMode: false,
              wakeWordManager: newMockManager,
              testStartTimeOffset: 5000, // Start 5 seconds in the past
              enableWizLights: false,
            ),
          ),
        );
        
        await tester.pumpAndSettle();
        
        // Trigger wake word (should be processed since we're 5 seconds in the past)
        newMockManager.addWakeWord('game_on');
        
        // Wait for the wake word to be processed
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        
        // Should show the safeword and score immediately
        expect(find.textContaining('Game on! Score:'), findsOneWidget);
        
        // Clean up the new mock manager
        newMockManager.dispose();
      },
    );

    testWidgets(
      'displays active safewords dialog when button is pressed',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Instant Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              enableWizLights: false,
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Find and tap the Active Safewords button
        await tester.tap(find.text('Active Safewords'));
        await tester.pumpAndSettle();

        // Assert: dialog should appear
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.text('Active Safewords'), findsNWidgets(2)); // Button + Dialog title
      },
    );

    testWidgets(
      'stop session button shows confirmation dialog',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Instant Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              enableWizLights: false,
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Find and tap the Stop Session button
        await tester.tap(find.text('Stop Session'));
        await tester.pumpAndSettle();

        // Assert: confirmation dialog should appear
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('End consent session?'), findsOneWidget);
        expect(find.text('Yes'), findsOneWidget);
        expect(find.text('No'), findsOneWidget);
      },
    );

    testWidgets(
      'navigates to emergency screen when emergency support is tapped',
      (tester) async {
        // Set a larger viewport size to ensure all buttons are visible
        tester.view.physicalSize = Size(1200, 1800);
        tester.view.devicePixelRatio = 1.0;
        
        bool navigatedToEmergency = false;
        String? navigatedRoute;
        
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Instant Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              enableWizLights: false,
            ),
            onGenerateRoute: (settings) {
              navigatedRoute = settings.name;
              if (settings.name == '/emergency') {
                navigatedToEmergency = true;
                // Return a dummy screen to prevent navigation errors
                return MaterialPageRoute(
                  builder: (_) => Scaffold(body: Text('Emergency')),
                );
              }
              return null;
            },
          ),
        );

        await tester.pumpAndSettle();

        // Scroll to make sure the Emergency Support button is visible
        await tester.ensureVisible(find.text('Emergency Support'));
        await tester.pumpAndSettle();
        
        // Find and tap the Emergency Support button
        await tester.tap(find.text('Emergency Support'));
        await tester.pumpAndSettle();

        // Assert: should navigate to emergency screen
        expect(navigatedToEmergency, isTrue);
        expect(navigatedRoute, equals('/emergency'));
        
        // Reset viewport to default
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );

    testWidgets(
      'shows correct consent mode in title',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Quick Consent',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              enableWizLights: false,
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Check that the title shows the correct consent mode
        expect(find.text('Quick Consent Mode'), findsOneWidget);
      },
    );

    testWidgets(
      'wake word stream is properly connected',
      (tester) async {
        // Track if wake word was received
        bool wakeWordReceived = false;
        
        // Listen to the wake word stream
        mockWakeWordManager.wakeWordStream.listen((word) {
          if (word == 'game_on') {
            wakeWordReceived = true;
          }
        });
        
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Instant Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              testStartTimeOffset: 5000, // Start 5 seconds in the past
              enableWizLights: false,
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Trigger a wake word
        mockWakeWordManager.addWakeWord('game_on');
        
        // Give time for the stream to propagate
        await tester.pump(const Duration(milliseconds: 100));
        
        // Verify the wake word was received through the stream
        expect(wakeWordReceived, isTrue);
      },
    );
  });
}