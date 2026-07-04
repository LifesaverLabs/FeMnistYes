// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';

/// A per-feature adapter between a feature cubit and [CoupleSyncService].
///
/// Each handler owns one envelope [type]: it broadcasts local changes as
/// sealed, signed [SyncEnvelope]s of that type and applies verified inbound
/// envelopes of that type back to its cubit. Handlers never touch the
/// transport or crypto directly — `CoupleSyncCoordinator` routes inbound
/// envelopes to the matching handler by [type], and the handler enqueues
/// outbound ones through the [CoupleSyncService] it is [bind]ed to.
abstract interface class FeatureSyncHandler {
  /// The envelope type this handler produces and consumes, e.g.
  /// `ground_rules`. Must be unique across the registered handlers.
  String get type;

  /// Starts observing the local cubit and enqueueing its changes through
  /// [service]. Called once by the coordinator.
  void bind(final CoupleSyncService service);

  /// Applies a verified inbound payload from the partner to the cubit.
  void applyRemote(final Map<String, Object?> payload);

  /// Stops observing and releases resources.
  Future<void> dispose();
}
