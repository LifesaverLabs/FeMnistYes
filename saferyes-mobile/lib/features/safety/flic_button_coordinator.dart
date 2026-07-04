// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:saferyes/data/services/flic/flic_button_service.dart';

/// Wires Flic 2 button presses to app reactions (spec): single → start a
/// session (consent → listening), double → end the session, hold → SOS.
///
/// The callbacks are supplied by the composition root so this stays free of
/// cubit/navigation dependencies (and testable with a fake service).
class FlicButtonCoordinator {
  FlicButtonCoordinator({
    required final FlicButtonService service,
    required final VoidCallback onStartSession,
    required final VoidCallback onEndSession,
    required final VoidCallback onSos,
  }) : _service = service,
       _onStartSession = onStartSession,
       _onEndSession = onEndSession,
       _onSos = onSos;

  final FlicButtonService _service;
  final VoidCallback _onStartSession;
  final VoidCallback _onEndSession;
  final VoidCallback _onSos;
  StreamSubscription<FlicAction>? _subscription;

  /// Initialise the button link and start reacting to presses.
  Future<void> start() async {
    _subscription = _service.actions.listen(_handle);
    await _service.start();
  }

  void _handle(final FlicAction action) {
    switch (action) {
      case FlicAction.startSession:
        _onStartSession();
      case FlicAction.endSession:
        _onEndSession();
      case FlicAction.sos:
        _onSos();
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _service.dispose();
  }
}
