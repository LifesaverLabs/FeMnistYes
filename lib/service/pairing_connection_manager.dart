// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/service/ble_pairing_transport.dart';
import 'package:safeword/service/pairing_session_controller.dart';

/// App-level owner of the single [PairingSessionController] backed by real
/// BLE transports.
///
/// Exactly one controller may drive the radios: the pairing screen and the
/// ambient proximity monitor share this one instead of creating their own.
/// Widgets must never dispose it. The pairing screen takes the
/// [interactivePairingActive] lease while it is open, which tells the
/// ambient monitor to suspend its duty cycle (an already-live paired
/// channel is left up and simply reused by the screen).
class PairingConnectionManager {
  PairingConnectionManager._(this._controllerFactory);

  /// Builds a manager around an injected controller (tests).
  @visibleForTesting
  factory PairingConnectionManager.forTest(
    final PairingSessionController controller,
  ) => PairingConnectionManager._(() => controller);

  /// The app-wide instance. Tests may assign a [PairingConnectionManager.forTest]
  /// manager directly (test files run in isolated processes).
  static PairingConnectionManager instance = PairingConnectionManager._(
    () => PairingSessionController(
      centralTransport: BleCentralPairingTransport(),
      peripheralTransport: BlePeripheralPairingTransport(),
    ),
  );

  final PairingSessionController Function() _controllerFactory;
  PairingSessionController? _controller;

  /// Lazily created, app-lifetime controller (never widget-disposed).
  PairingSessionController get controller =>
      _controller ??= _controllerFactory();

  /// True while the interactive pairing UI is open. The ambient proximity
  /// monitor suspends scanning/advertising while held.
  final ValueNotifier<bool> interactivePairingActive = ValueNotifier<bool>(
    false,
  );
}
