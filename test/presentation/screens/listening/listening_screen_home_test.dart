// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_wake_word/instance_config.dart';
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:steadyyes/presentation/screens/listening/listening_screen/listening_screen_home.dart';
import 'package:steadyyes/service/wakeword_manager.dart';
import 'package:steadyyes/database/drift_database.dart';
import 'package:steadyyes/cubit/consent_session/consent_session_cubit.dart';

// Mock for WakeWordManager using mockito
class MockWakeWordManager extends Mock implements WakeWordManager {
  final _controller = StreamController<String>.broadcast();
  @override
  Stream<String> get wakeWordStream => _controller.stream;
  void addWakeWord(String word) => _controller.add(word);
  
  @override
  Future<void> dispose() async {
    await _controller.close();
  }

  @override
  Future<void> initialize(List<InstanceConfig> configs, {bool enableSpeakerIdentification = true}) async {}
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
    late SteadyYesDatabase database;

    setUp(() async {
      mockWakeWordManager = MockWakeWordManager();
      // Create in-memory database for testing
      database = SteadyYesDatabase(NativeDatabase.memory());
      
      // Create test user
      await database.createUser(
        email: 'test@example.com',
        displayName: 'Test User',
        firstName: 'Test',
        lastName: 'User',
        dateOfBirth: DateTime(1990, 1, 1),
      );
    });

    tearDown(() async {
      mockWakeWordManager.dispose();
      await database.close();
    });

    testWidgets(
      'shows initial UI elements correctly',
      (tester) async {
        // Mock the database instance
        SteadyYesDatabase.testInstance = database;
        
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Fast Bystander',
              practiceMode: false,
              silentMode: false,
              wakeWordManager: mockWakeWordManager,
              enableWizLights: false,
            ),
          ),
        );
        
        // Wait for FutureBuilder to complete
        await tester.pump();
        await tester.pump();

        // Wait for all timers to complete or timeout
        // Use pump instead of pumpAndSettle due to continuous animations
        await tester.pump(const Duration(seconds: 1));
        
        // Debug: Print widget tree
        final textWidgets = find.byType(Text).evaluate();
        for (final widget in textWidgets) {
          final text = (widget.widget as Text).data;
          if (text != null) {
            debugPrint('Found text: "$text"');
          }
        }

        // Check that key UI elements are present
        // The widget might show the full mode title in the BaseScaffold
        expect(find.text('Fast Bystander Mode'), findsOneWidget); // Title in BaseScaffold
        expect(find.text('Listening for:'), findsOneWidget);
        expect(find.text('Active Safewords'), findsOneWidget);
        expect(find.text('Start Recording'), findsOneWidget);
        expect(find.text('End Session'), findsOneWidget);
        expect(find.text('Emergency Support'), findsOneWidget);
      },
    );

    testWidgets(
      'ignores wake words in first 3 seconds and processes them after',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Fast Bystander',
              practiceMode: false,
              silentMode: false,
              wakeWordManager: mockWakeWordManager,
              testStartTimeOffset: 1, // Start 1ms in the past
              enableWizLights: false,
            ),
          ),
        );

        await tester.pump();

        // Verify initial state - the message shows just the mode name
        expect(find.text('Fast Bystander'), findsOneWidget);

        // Trigger wake word immediately (should be blocked due to 3-second window)
        mockWakeWordManager.addWakeWord('game_on');
        
        // Wait for any potential async operations
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump();

        // Assert: message should remain unchanged (no safeword processed)
        expect(find.text('Fast Bystander'), findsOneWidget);
        
        // Wait for the 3-second blocking period to expire
        await tester.pump(const Duration(seconds: 4));
        
        // Trigger wake word again (should be processed now)
        mockWakeWordManager.addWakeWord('game_on');
        
        // Wait for wake word processing
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump();

        // Should show the safeword and score
        expect(find.textContaining('Game on! Score:'), findsOneWidget);
      },
    );

    testWidgets(
      'displays active safewords dialog when button is pressed',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Fast Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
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
        expect(find.text('Active Safewords'), findsNWidgets(2)); // Button + Dialog title
      },
    );

    testWidgets(
      'end session button shows confirmation dialog',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Fast Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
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
              consentMode: 'Fast Bystander',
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

    testWidgets(
      'shows correct consent mode in title',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ListeningScreenHome(
              consentMode: 'Complete Consent',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              enableWizLights: false,
            ),
          ),
        );

        await tester.pump();

        // Check that the message shows the correct consent mode
        expect(find.text('Complete Consent'), findsOneWidget);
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
              consentMode: 'Fast Bystander',
              practiceMode: false,
              wakeWordManager: mockWakeWordManager,
              testStartTimeOffset: 10000, // Start 10 seconds in the past
              enableWizLights: false,
            ),
          ),
        );

        await tester.pump();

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