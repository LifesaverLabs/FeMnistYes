// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flic_button/flic_button.dart';

import 'package:saferyes/data/services/flic/flic_config.dart';

/// What a Flic 2 button press maps to (product spec):
/// - **single** press → start a session (consent → listening mode)
/// - **double** press → end the session
/// - **hold** (long press) → SOS
enum FlicAction { startSession, endSession, sos }

/// Pure mapping from a Flic click's flags to a [FlicAction] (null = ignore).
/// Hold is checked first so a long press is always the SOS.
FlicAction? flicActionForClick({
  required final bool single,
  required final bool isDouble,
  required final bool hold,
}) {
  if (hold) {
    return FlicAction.sos;
  }
  if (isDouble) {
    return FlicAction.endSession;
  }
  if (single) {
    return FlicAction.startSession;
  }
  return null;
}

/// Pairs and listens to a Flic 2 bystander button and turns presses into
/// [FlicAction]s. The default [NoopFlicButtonService] does nothing (demo /
/// tests); `main` injects [PlatformFlicButtonService].
abstract class FlicButtonService {
  /// Button-press actions.
  Stream<FlicAction> get actions;

  /// A new button was found + paired during [scanAndPair] — its ref, so the
  /// pairing UI can confirm the connection. Fires only for freshly scanned
  /// buttons, not the background reconnect of an already-paired one.
  Stream<FlicButtonRef> get discovered;

  /// Initialise and reconnect any already-paired button.
  Future<void> start();

  /// Scan for a new Flic 2 button and connect it (the pairing flow). Completing
  /// means the scan *started*; the button surfaces later via [discovered].
  Future<void> scanAndPair();

  Future<void> dispose();
}

class NoopFlicButtonService implements FlicButtonService {
  const NoopFlicButtonService();

  @override
  Stream<FlicAction> get actions => const Stream<FlicAction>.empty();

  @override
  Stream<FlicButtonRef> get discovered => const Stream<FlicButtonRef>.empty();

  @override
  Future<void> start() async {}

  @override
  Future<void> scanAndPair() async {}

  @override
  Future<void> dispose() async {}
}

/// Real Flic 2 integration over the `flic_button` plugin.
///
/// When a [FlicConfigRepository] is provided, a newly paired button is recorded
/// there (which couple-syncs it to the partner), and on [start] the service also
/// tries to listen to every button the couple knows — its own plus the
/// partner's — so a phone at either bed can pick up that bed's button.
class PlatformFlicButtonService extends Flic2Listener
    implements FlicButtonService {
  PlatformFlicButtonService({final FlicConfigRepository? config})
    : _config = config;

  final FlicConfigRepository? _config;
  final StreamController<FlicAction> _controller =
      StreamController<FlicAction>.broadcast();
  final StreamController<FlicButtonRef> _discovered =
      StreamController<FlicButtonRef>.broadcast();
  FlicButtonPlugin? _plugin;

  @override
  Stream<FlicAction> get actions => _controller.stream;

  @override
  Stream<FlicButtonRef> get discovered => _discovered.stream;

  FlicButtonPlugin _ensurePlugin() =>
      _plugin ??= FlicButtonPlugin(flic2listener: this);

  @override
  Future<void> start() async {
    final FlicButtonPlugin plugin = _ensurePlugin();
    await plugin.invokation;
    // Reconnect + listen to any button already paired on this device.
    for (final Flic2Button button in await plugin.getFlic2Buttons()) {
      await plugin.listenToFlic2Button(button.uuid);
    }
    // Also try the couple's buttons (own + partner's, from the synced config).
    final FlicConfigRepository? config = _config;
    if (config != null) {
      for (final FlicButtonRef ref in await config.allButtons()) {
        await plugin.listenToFlic2Button(ref.uuid);
      }
    }
  }

  @override
  Future<void> scanAndPair() async {
    final FlicButtonPlugin plugin = _ensurePlugin();
    await plugin.invokation;
    await plugin.scanForFlic2();
  }

  // ── Flic2Listener ──────────────────────────────────────────────────────────
  @override
  void onButtonFound(final Flic2Button button) {
    // A newly scanned button — start listening + record it (which couple-syncs
    // it to the partner), and surface it so the pairing UI can confirm.
    final FlicButtonRef ref = FlicButtonRef(uuid: button.uuid);
    _plugin?.listenToFlic2Button(button.uuid);
    unawaited(_config?.addMyButton(ref));
    if (!_discovered.isClosed) {
      _discovered.add(ref);
    }
  }

  @override
  void onPairedButtonDiscovered(final Flic2Button button) {
    _plugin?.listenToFlic2Button(button.uuid);
  }

  @override
  void onButtonClicked(final Flic2ButtonClick buttonClick) {
    final FlicAction? action = flicActionForClick(
      single: buttonClick.isSingleClick,
      isDouble: buttonClick.isDoubleClick,
      hold: buttonClick.isHold,
    );
    if (action != null && !_controller.isClosed) {
      _controller.add(action);
    }
  }

  @override
  Future<void> dispose() async {
    await _plugin?.disposeFlic2();
    await _controller.close();
    await _discovered.close();
  }
}
