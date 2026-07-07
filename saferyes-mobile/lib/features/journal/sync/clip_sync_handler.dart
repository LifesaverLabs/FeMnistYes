// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/sync/feature_sync_handler.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';

/// Carries sealed-clip events between the two phones (envelope type
/// `clip_events`):
///
/// - `replayed` — the partner opened the clip under the covenant. Delivery
///   alone is the notification (the coordinator's inbound-frame hook wakes
///   this phone), which makes "your partner has been notified" true.
/// - `deleteRequested` — the partner deleted THEIR copy and asks this phone
///   to delete its own. Their request never deletes anything here: it only
///   surfaces the sheet; this user's own confirmation does the deleting
///   (docs/sealed_recording_sync.md — neither partner can delete the
///   other's copy).
/// - `deleteDone` — this phone's earlier request was honored; both copies
///   are gone.
class ClipSyncHandler implements FeatureSyncHandler {
  ClipSyncHandler(this._cubit);

  static const String kType = 'clip_events';

  final ClipCubit _cubit;
  CoupleSyncService? _service;
  StreamSubscription<ClipCoupleEvent>? _subscription;

  @override
  String get type => kType;

  @override
  void bind(final CoupleSyncService service) {
    _service = service;
    _subscription = _cubit.events.listen(
      (final event) => unawaited(
        _service?.enqueue(type, <String, Object?>{
          'action': event.action.name,
          'clipId': event.clipId,
        }),
      ),
    );
  }

  @override
  void applyRemote(final Map<String, Object?> payload) {
    final Object? action = payload['action'];
    final Object? clipId = payload['clipId'];
    if (action is! String || clipId is! String) {
      return;
    }
    switch (action) {
      case 'deleteRequested':
        _cubit.applyPartnerDeleteRequest(clipId);
      case 'deleteDone':
        _cubit.applyPartnerDeleteDone(clipId);
      case 'replayed':
        // Delivery is the notification; nothing to mutate locally.
        break;
    }
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
  }
}
