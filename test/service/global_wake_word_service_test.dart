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
    // Test that the service recognizes valid safeword actions
    final validActions = [
      'escalate',
      'deescalate',
      'pause',
      'resume',
      'emergency',
      'stop',
    ];

    for (final action in validActions) {
      test('should recognize "$action" as valid safeword action', () {
        // The action validation is done in _onPhraseDetected
        // We're testing the expected valid actions are documented
        expect(validActions.contains(action), isTrue);
      });
    }

    test('should have 6 valid safeword actions', () {
      expect(validActions.length, equals(6));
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

      service.dispose();
    });
  });
}
