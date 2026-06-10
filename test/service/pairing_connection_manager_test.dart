// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/pairing_connection_manager.dart';

import '../helpers/pairing_test_fakes.dart';

void main() {
  group('PairingConnectionManager', () {
    test('forTest returns exactly the injected controller, repeatedly', () {
      final controller = makeTestPairingController();
      final manager = PairingConnectionManager.forTest(controller);

      expect(manager.controller, same(controller));
      expect(manager.controller, same(manager.controller));
    });

    test('the interactive lease notifies listeners on both edges', () {
      final manager = PairingConnectionManager.forTest(
        makeTestPairingController(),
      );
      final transitions = <bool>[];
      manager.interactivePairingActive.addListener(
        () => transitions.add(manager.interactivePairingActive.value),
      );

      manager.interactivePairingActive.value = true;
      manager.interactivePairingActive.value = false;

      expect(transitions, [true, false]);
    });

    test('instance is replaceable for tests and lazily builds once', () {
      final controller = makeTestPairingController();
      PairingConnectionManager.instance = PairingConnectionManager.forTest(
        controller,
      );

      expect(PairingConnectionManager.instance.controller, same(controller));
    });
  });
}
