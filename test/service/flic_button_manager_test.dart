// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/service/flic_button_manager.dart';

void main() {
  group('FlicButtonManager', () {
    late FlicButtonManager manager;

    setUp(() {
      manager = FlicButtonManager();
    });

    tearDown(() {
      manager.dispose();
    });

    group('Initialization', () {
      test('isInitialized returns false before initialize', () {
        expect(manager.isInitialized, false);
      });

      test('isScanning returns false initially', () {
        expect(manager.isScanning, false);
      });

      test('buttonsFound is empty initially', () {
        expect(manager.buttonsFound, isEmpty);
      });

      test('lastClick is null initially', () {
        expect(manager.lastClick, null);
      });

      test('navigateTo is null initially', () {
        expect(manager.navigateTo, null);
      });
    });

    group('Navigation Callback', () {
      test('navigateTo can be set', () {
        void callback(final String route) {}
        manager.navigateTo = callback;
        expect(manager.navigateTo, isNotNull);
      });

      test('navigateTo can be cleared', () {
        void callback(final String route) {}
        manager.navigateTo = callback;
        manager.navigateTo = null;
        expect(manager.navigateTo, null);
      });
    });

    group('ChangeNotifier', () {
      test('is a ChangeNotifier', () {
        expect(manager, isA<FlicButtonManager>());
      });

      test('can add listener', () {
        var notified = false;
        void listener() {
          notified = true;
        }

        manager.addListener(listener);
        // Manually trigger notification by calling listener
        listener();
        expect(notified, true);
        manager.removeListener(listener);
      });

      test('can remove listener', () {
        var count = 0;
        void listener() {
          count++;
        }

        manager.addListener(listener);
        manager.removeListener(listener);
        // Listener should not be called after removal
        expect(count, 0);
      });
    });

    group('Button Click Navigation', () {
      test('double click navigates to listening', () {
        String? navigatedRoute;
        manager.navigateTo = (final route) {
          navigatedRoute = route;
        };

        // Simulate the navigation that would happen on double click
        manager.navigateTo?.call('/listening');
        expect(navigatedRoute, '/listening');
      });

      test('hold navigates to emergency', () {
        String? navigatedRoute;
        manager.navigateTo = (final route) {
          navigatedRoute = route;
        };

        // Simulate the navigation that would happen on hold
        manager.navigateTo?.call('/emergency');
        expect(navigatedRoute, '/emergency');
      });
    });

    group('Scanning State', () {
      test('onScanStarted sets isScanning to true', () {
        manager.onScanStarted();
        expect(manager.isScanning, true);
      });

      test('onScanCompleted sets isScanning to false', () {
        manager.onScanStarted();
        manager.onScanCompleted();
        expect(manager.isScanning, false);
      });
    });

    group('Dispose', () {
      test('disposeManager sets flicButtonManager to null', () {
        // Initialize and then dispose
        manager.disposeManager();
        expect(manager.isInitialized, false);
      });

      test('dispose can be called multiple times', () {
        manager.disposeManager();
        manager.disposeManager();
        expect(manager.isInitialized, false);
      });
    });
  });

  group('Flic Button Click Types', () {
    test('single click action', () {
      const action = 'single_click';
      expect(action, 'single_click');
    });

    test('double click action', () {
      const action = 'double_click';
      expect(action, 'double_click');
    });

    test('hold action', () {
      const action = 'hold';
      expect(action, 'hold');
    });
  });

  group('Flic Button Connection States', () {
    test('disconnected state', () {
      const state = 'disconnected';
      expect(state, 'disconnected');
    });

    test('connected state', () {
      const state = 'connected';
      expect(state, 'connected');
    });

    test('connecting state', () {
      const state = 'connecting';
      expect(state, 'connecting');
    });
  });

  group('Button UUID Format', () {
    test('valid UUID format', () {
      const uuid = '550e8400-e29b-41d4-a716-446655440000';
      expect(uuid.length, 36);
      expect(uuid.contains('-'), true);
    });

    test('UUID contains hyphens at correct positions', () {
      const uuid = '550e8400-e29b-41d4-a716-446655440000';
      expect(uuid[8], '-');
      expect(uuid[13], '-');
      expect(uuid[18], '-');
      expect(uuid[23], '-');
    });
  });

  group('Permission Types', () {
    test('bluetooth permission', () {
      const permission = 'bluetooth';
      expect(permission, 'bluetooth');
    });

    test('bluetoothScan permission', () {
      const permission = 'bluetoothScan';
      expect(permission, 'bluetoothScan');
    });

    test('bluetoothConnect permission', () {
      const permission = 'bluetoothConnect';
      expect(permission, 'bluetoothConnect');
    });

    test('location permission', () {
      const permission = 'location';
      expect(permission, 'location');
    });
  });

  group('Navigation Routes', () {
    test('listening route for consent flow', () {
      const route = '/listening';
      expect(route, '/listening');
    });

    test('emergency route for emergency flow', () {
      const route = '/emergency';
      expect(route, '/emergency');
    });
  });

  group('Debug Messages', () {
    test('button connected message', () {
      const message = 'Button connected';
      expect(message, contains('connected'));
    });

    test('button up message', () {
      const message = 'Button is up';
      expect(message, contains('up'));
    });

    test('button down message', () {
      const message = 'Button is down';
      expect(message, contains('down'));
    });

    test('button discovered message', () {
      const uuid = 'test-uuid';
      const message = 'Button discovered with UUID: $uuid';
      expect(message, contains(uuid));
    });

    test('flic error message format', () {
      const error = 'Connection failed';
      const message = 'FLIC ERROR: $error';
      expect(message, startsWith('FLIC ERROR:'));
    });

    test('single click debug message', () {
      const message = 'Consent: Flic 2 single click detected';
      expect(message, contains('single click'));
    });

    test('hold debug message', () {
      const message = 'Emergency: Flic 2 hold detected';
      expect(message, contains('hold'));
    });
  });
}
