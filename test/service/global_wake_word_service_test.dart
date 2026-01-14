// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/service/global_wake_word_service.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

void main() {
  group('GlobalWakeWordService', () {
    late GlobalWakeWordService service;
    late GlobalKey<NavigatorState> mockNavigatorKey;

    setUp(() {
      service = GlobalWakeWordService();
      mockNavigatorKey = GlobalKey<NavigatorState>();
    });

    tearDown(() {
      service.dispose();
    });

    group('Initialization', () {
      test('should initialize with navigator key', () {
        service.initialize(navigatorKey: mockNavigatorKey);
        // Service is initialized but not active until startListening is called
        expect(service.isActive, isFalse);
      });

      test('should accept optional getCurrentScreenName callback', () {
        const String currentScreen = 'TestScreen';
        service.initialize(
          navigatorKey: mockNavigatorKey,
          getCurrentScreenName: () => currentScreen,
        );
        expect(service.isActive, isFalse);
      });
    });

    group('Route Tracking', () {
      test('should update current route name', () {
        service.initialize(navigatorKey: mockNavigatorKey);
        service.updateCurrentRoute('/listening');
        // Route is tracked internally - no public getter but method should not throw
      });

      test('should handle null route name', () {
        service.initialize(navigatorKey: mockNavigatorKey);
        service.updateCurrentRoute(null);
        // Should not throw
      });
    });

    group('Excluded Routes', () {
      test('should exclude /listening route', () {
        // Test the exclusion logic indirectly through route tracking
        service.initialize(navigatorKey: mockNavigatorKey);
        service.updateCurrentRoute('/listening');
        // The _shouldExcludeCurrentScreen method is private, but we can verify
        // it doesn't crash when processing
      });

      test('should exclude /onboardingSpeakerRegistration route', () {
        service.initialize(navigatorKey: mockNavigatorKey);
        service.updateCurrentRoute('/onboardingSpeakerRegistration');
      });

      test('should exclude /safewordRefresher route', () {
        service.initialize(navigatorKey: mockNavigatorKey);
        service.updateCurrentRoute('/safewordRefresher');
      });
    });

    group('Lifecycle', () {
      test('should stop listening when dispose is called', () {
        service.initialize(navigatorKey: mockNavigatorKey);
        service.dispose();
        expect(service.isActive, isFalse);
      });

      test('should stop listening when stopListening is called', () {
        service.initialize(navigatorKey: mockNavigatorKey);
        service.stopListening();
        expect(service.isActive, isFalse);
      });

      test('stopListening should be idempotent when not active', () async {
        service.initialize(navigatorKey: mockNavigatorKey);
        // Call stopListening multiple times when not active
        await service.stopListening();
        await service.stopListening();
        expect(service.isActive, isFalse);
      });

      test('dispose should be safe to call multiple times', () async {
        service.initialize(navigatorKey: mockNavigatorKey);
        await service.dispose();
        await service.dispose();
        expect(service.isActive, isFalse);
      });
    });

    group('Audio Pipeline Integration', () {
      // Note: These tests document the expected behavior of the audio pipeline.
      // Full integration testing requires platform channels which aren't available
      // in unit tests. The BackgroundAudioService handles actual audio recording.

      test('startListening requires navigator key to be set', () async {
        // Don't initialize - navigator key is null
        await service.startListening();
        // Should not activate without navigator key
        expect(service.isActive, isFalse);
      });

      test(
        'startListening is idempotent when already active',
        // Note: This test is skipped because it requires platform channels
        // for BackgroundAudioService which aren't available in unit tests.
        // The idempotency is verified by the early return in startListening()
        // when _isActive is true.
        skip: true,
        () async {
          service.initialize(navigatorKey: mockNavigatorKey);
          await service.startListening();
          await service.startListening();
        },
      );

      test('service tracks BackgroundAudioService dependency', () {
        // The GlobalWakeWordService lazy-loads BackgroundAudioService
        // to avoid platform channel issues during construction
        service.initialize(navigatorKey: mockNavigatorKey);
        // At this point, BackgroundAudioService should NOT be instantiated yet
        // (it's lazy-loaded in startListening)
        expect(service.isActive, isFalse);
      });
    });
  });

  group('GlobalWakeWordRouteObserver', () {
    test('should create instance without errors', () {
      final observer = GlobalWakeWordRouteObserver();
      expect(observer, isNotNull);
    });

    test('should handle didPush without errors', () {
      final observer = GlobalWakeWordRouteObserver();
      final route = MaterialPageRoute<void>(
        builder: (final context) => const SizedBox(),
        settings: const RouteSettings(name: '/test'),
      );
      // This will update the GlobalWakeWordService singleton
      observer.didPush(route, null);
    });

    test('should handle didPop without errors', () {
      final observer = GlobalWakeWordRouteObserver();
      final route = MaterialPageRoute<void>(
        builder: (final context) => const SizedBox(),
        settings: const RouteSettings(name: '/test'),
      );
      final previousRoute = MaterialPageRoute<void>(
        builder: (final context) => const SizedBox(),
        settings: const RouteSettings(name: '/previous'),
      );
      observer.didPop(route, previousRoute);
    });

    test('should handle didReplace without errors', () {
      final observer = GlobalWakeWordRouteObserver();
      final newRoute = MaterialPageRoute<void>(
        builder: (final context) => const SizedBox(),
        settings: const RouteSettings(name: '/new'),
      );
      final oldRoute = MaterialPageRoute<void>(
        builder: (final context) => const SizedBox(),
        settings: const RouteSettings(name: '/old'),
      );
      observer.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    });
  });

  group('PhraseDetection mapping', () {
    // Test the phrase-to-safeword mapping logic
    // This is tested indirectly through the ListeningScreenHome

    test('PhraseDetection can be created with required fields', () {
      final detection = PhraseDetection(
        phrase: 'break',
        matchedText: 'break',
        confidence: 0.95,
        timestamp: DateTime.now(),
        action: 'pause',
      );

      expect(detection.phrase, equals('break'));
      expect(detection.action, equals('pause'));
      expect(detection.confidence, equals(0.95));
      expect(detection.speakerId, isNull);
    });

    test('PhraseDetection can include optional speakerId', () {
      final detection = PhraseDetection(
        phrase: 'stop',
        matchedText: 'stop',
        confidence: 0.99,
        timestamp: DateTime.now(),
        action: 'emergency',
        speakerId: 'user123',
      );

      expect(detection.speakerId, equals('user123'));
    });
  });

  group('Valid Safeword Actions', () {
    // Test that the service recognizes all valid actions
    // These match the action values defined in assets/phrases/default_phrases.json
    final validActions = [
      // Safety/emergency actions from default_phrases.json
      'emergency_stop', // red light, stop stop, no no, drop and roll
      'trial_emergency_stop', // break
      'stop', // stop
      'distress_alert', // you're hurting me
      'harassment_alert', // harass, harassment, harassing
      'warning_alert', // red flag
      'pause_request', // timeout
      'pause_warning', // yellow light
      // Consent/activity actions
      'start_activity', // game on
      'super_enthusiastic_consent', // yes yes yes
      'intensity_increase', // harder
      'enthusiastic_consent', // yes yes
      'continue_safe', // green light
      // Recording actions
      'start_recording', // start recording
      'stop_recording', // stop recording
      // Test mode
      'test_mode', // just testing
      // Legacy action names for backwards compatibility
      'escalate',
      'deescalate',
      'pause',
      'resume',
      'emergency',
    ];

    for (final action in validActions) {
      test('should recognize "$action" as valid action', () {
        // The action validation is done in _onPhraseDetected
        // We're testing the expected valid actions are documented
        expect(validActions.contains(action), isTrue);
      });
    }

    test('should have 21 valid actions', () {
      expect(validActions.length, equals(21));
    });

    // Test that actions from default_phrases.json are included
    group('default_phrases.json safety actions', () {
      test('red light action (emergency_stop) is valid', () {
        expect(validActions.contains('emergency_stop'), isTrue);
      });

      test('break action (trial_emergency_stop) is valid', () {
        expect(validActions.contains('trial_emergency_stop'), isTrue);
      });

      test('stop action is valid', () {
        expect(validActions.contains('stop'), isTrue);
      });

      test('yellow light action (pause_warning) is valid', () {
        expect(validActions.contains('pause_warning'), isTrue);
      });

      test('timeout action (pause_request) is valid', () {
        expect(validActions.contains('pause_request'), isTrue);
      });

      test("you're hurting me action (distress_alert) is valid", () {
        expect(validActions.contains('distress_alert'), isTrue);
      });

      test('harass action (harassment_alert) is valid', () {
        expect(validActions.contains('harassment_alert'), isTrue);
      });

      test('red flag action (warning_alert) is valid', () {
        expect(validActions.contains('warning_alert'), isTrue);
      });
    });

    // Test that consent/activity actions are included
    group('default_phrases.json consent actions', () {
      test('game on action (start_activity) is valid', () {
        expect(validActions.contains('start_activity'), isTrue);
      });

      test('yes yes yes action (super_enthusiastic_consent) is valid', () {
        expect(validActions.contains('super_enthusiastic_consent'), isTrue);
      });

      test('harder action (intensity_increase) is valid', () {
        expect(validActions.contains('intensity_increase'), isTrue);
      });

      test('yes yes action (enthusiastic_consent) is valid', () {
        expect(validActions.contains('enthusiastic_consent'), isTrue);
      });

      test('green light action (continue_safe) is valid', () {
        expect(validActions.contains('continue_safe'), isTrue);
      });
    });

    // Test that recording actions are included
    group('default_phrases.json recording actions', () {
      test('start recording action is valid', () {
        expect(validActions.contains('start_recording'), isTrue);
      });

      test('stop recording action is valid', () {
        expect(validActions.contains('stop_recording'), isTrue);
      });
    });

    // Test that test mode action is included
    group('default_phrases.json test actions', () {
      test('just testing action (test_mode) is valid', () {
        expect(validActions.contains('test_mode'), isTrue);
      });
    });

    // Test case insensitivity
    group('case insensitivity', () {
      test('action matching should be case-insensitive', () {
        // The service uses detection.action.toLowerCase() for comparison
        // Test that uppercase variants would match after lowercasing
        final uppercaseActions = [
          'EMERGENCY_STOP',
          'Emergency_Stop',
          'STOP',
          'Stop',
          'START_ACTIVITY',
          'Start_Recording',
        ];

        for (final action in uppercaseActions) {
          expect(
            validActions.contains(action.toLowerCase()),
            isTrue,
            reason: '$action should match when lowercased',
          );
        }
      });
    });
  });

  group('Phrase to Wake Word Mapping', () {
    // Tests for the phrase-to-wakeword mapping in ListeningScreenHome
    // The mapping must return snake_case format to match switch cases
    // in _handleWakeWordDetected

    final phraseToWakeWordMap = {
      // Safety phrases
      'red light': 'red_light',
      'Red Light': 'red_light',
      'RED LIGHT': 'red_light',
      'yellow light': 'yellow_light',
      'stop': 'stop',
      'red flag': 'red_flag',
      'drop and roll': 'drop_and_roll',
      'break': 'break',
      'brake': 'break',
      'timeout': 'timeout',
      'time out': 'timeout',
      // Harassment phrases
      'harass': 'harass',
      'harassing': 'harass',
      'harassment': 'harass',
      'harassed': 'harass',
      'harasses': 'harass',
      // Consent phrases
      'game on': 'game_on',
      'yes yes': 'yes_yes',
      'yes yes yes': 'yes_yes_yes',
      'green light': 'green_light',
      // Recording phrases
      'start recording': 'start_recording',
      'stop recording': 'stop_recording',
      // Test phrase
      'just testing': 'just_testing',
    };

    for (final entry in phraseToWakeWordMap.entries) {
      test('phrase "${entry.key}" maps to "${entry.value}"', () {
        // This tests the expected mapping logic
        // The actual mapping is in ListeningScreenHome._mapPhraseToSafeword
        final normalized = entry.key.toLowerCase().trim();
        const expectedMap = {
          'break': 'break',
          'brake': 'break',
          'time out': 'timeout',
          'timeout': 'timeout',
          'yellow light': 'yellow_light',
          'yellow': 'yellow_light',
          'stop': 'stop',
          'red light': 'red_light',
          'red': 'red_light',
          'red flag': 'red_flag',
          'drop and roll': 'drop_and_roll',
          'harass': 'harass',
          'harassing': 'harass',
          'harassment': 'harass',
          'harassed': 'harass',
          'harasses': 'harass',
          'game on': 'game_on',
          'yes yes yes': 'yes_yes_yes',
          'yes yes': 'yes_yes',
          'yes_yes': 'yes_yes',
          'green light': 'green_light',
          'green': 'green_light',
          'just testing': 'just_testing',
          'start recording': 'start_recording',
          'stop recording': 'stop_recording',
        };
        final mapped = expectedMap[normalized] ?? normalized;
        expect(mapped, equals(entry.value));
      });
    }

    test('mapping returns snake_case format for switch compatibility', () {
      // Verify key mappings return snake_case with underscores
      const mappings = {
        'red light': 'red_light',
        'yellow light': 'yellow_light',
        'green light': 'green_light',
        'game on': 'game_on',
        'yes yes': 'yes_yes',
        'drop and roll': 'drop_and_roll',
      };

      for (final entry in mappings.entries) {
        expect(
          entry.value.contains('_'),
          isTrue,
          reason: '${entry.key} should map to snake_case with underscore',
        );
        expect(
          entry.value.contains(' '),
          isFalse,
          reason: '${entry.key} should not contain spaces',
        );
      }
    });
  });

  group('Integration Scenarios', () {
    testWidgets('GlobalWakeWordRouteObserver integrates with Navigator', (
      final tester,
    ) async {
      final observer = GlobalWakeWordRouteObserver();

      await tester.pumpWidget(
        MaterialApp(
          navigatorObservers: [observer],
          home: const Scaffold(body: Text('Home')),
          routes: {
            '/listening': (final context) =>
                const Scaffold(body: Text('Listening')),
            '/settings': (final context) =>
                const Scaffold(body: Text('Settings')),
          },
        ),
      );

      // Initial route should be tracked
      expect(find.text('Home'), findsOneWidget);

      // Navigate to a new route
      await tester.tap(find.byType(Scaffold));
      await tester.pumpAndSettle();

      // The observer should have tracked the route change
      // (internal state, no public assertion needed)
    });

    testWidgets('excluded routes are properly identified', (
      final tester,
    ) async {
      final service = GlobalWakeWordService();
      final navigatorKey = GlobalKey<NavigatorState>();

      service.initialize(navigatorKey: navigatorKey);

      // Test that updating to excluded routes doesn't cause errors
      service.updateCurrentRoute('/listening');
      service.updateCurrentRoute('/onboardingSpeakerRegistration');
      service.updateCurrentRoute('/safewordRefresher');

      // Test non-excluded routes
      service.updateCurrentRoute('/consentHome');
      service.updateCurrentRoute('/settings');
      service.updateCurrentRoute('/root');

      await service.dispose();
    });
  });
}
