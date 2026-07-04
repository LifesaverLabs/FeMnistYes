// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/sync/feature_sync_handler.dart';

/// Wires a set of [FeatureSyncHandler]s to one [CoupleSyncService]: it routes
/// each verified inbound [SyncEnvelope] to the handler that owns its type, and
/// binds every handler so it can broadcast local changes.
///
/// Constructed once per live pairing connection (its lifecycle follows the
/// BLE link), with the feature cubits it should keep in sync.
class CoupleSyncCoordinator {
  CoupleSyncCoordinator({
    required final CoupleSyncService service,
    required final List<FeatureSyncHandler> handlers,
    final void Function()? onInboundFrame,
  }) : _handlers = handlers,
       _byType = {for (final h in handlers) h.type: h},
       _onInboundFrame = onInboundFrame {
    assert(
      _byType.length == handlers.length,
      'FeatureSyncHandlers must have unique types',
    );
    _subscription = service.inbound.listen(_route);
    for (final handler in handlers) {
      handler.bind(service);
    }
  }

  final List<FeatureSyncHandler> _handlers;
  final Map<String, FeatureSyncHandler> _byType;

  /// Fired once per verified inbound partner frame that a handler owns — used to
  /// wake the partner's phone with a notification (foreground). Never fires for
  /// this device's own changes: only the OTHER phone's frames reach `inbound`.
  final void Function()? _onInboundFrame;
  StreamSubscription<SyncEnvelope>? _subscription;

  void _route(final SyncEnvelope envelope) {
    final FeatureSyncHandler? handler = _byType[envelope.type];
    if (handler == null) {
      return;
    }
    handler.applyRemote(envelope.payload);
    _onInboundFrame?.call();
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    for (final handler in _handlers) {
      await handler.dispose();
    }
  }
}
