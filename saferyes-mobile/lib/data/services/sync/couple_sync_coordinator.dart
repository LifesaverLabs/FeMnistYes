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
  }) : _handlers = handlers,
       _byType = {for (final h in handlers) h.type: h} {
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
  StreamSubscription<SyncEnvelope>? _subscription;

  void _route(final SyncEnvelope envelope) =>
      _byType[envelope.type]?.applyRemote(envelope.payload);

  Future<void> dispose() async {
    await _subscription?.cancel();
    for (final handler in _handlers) {
      await handler.dispose();
    }
  }
}
