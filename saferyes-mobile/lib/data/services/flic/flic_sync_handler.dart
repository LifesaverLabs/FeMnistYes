// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/sync/feature_sync_handler.dart';

/// Couple-syncs the Flic button setup so a couple's buttons at both bed
/// locations are known to both phones: it broadcasts this device's own buttons
/// to the partner and stores the partner's inbound buttons in the
/// [FlicConfigRepository]. Envelope type `flic_config`.
class FlicSyncHandler implements FeatureSyncHandler {
  FlicSyncHandler(this._repo);

  final FlicConfigRepository _repo;
  CoupleSyncService? _service;
  StreamSubscription<List<FlicButtonRef>>? _subscription;

  @override
  String get type => 'flic_config';

  @override
  void bind(final CoupleSyncService service) {
    _service = service;
    _subscription = _repo.myButtonChanges.listen(_send);
    // Catch the partner up with the current set on (re)connect.
    unawaited(_repo.myButtons().then(_send));
  }

  void _send(final List<FlicButtonRef> buttons) {
    if (buttons.isEmpty) {
      return;
    }
    unawaited(
      _service?.enqueue(type, <String, Object?>{
        'buttons': <Object?>[for (final FlicButtonRef b in buttons) b.toJson()],
      }),
    );
  }

  @override
  void applyRemote(final Map<String, Object?> payload) {
    final Object? list = payload['buttons'];
    if (list is! List) {
      return;
    }
    final List<FlicButtonRef> buttons = <FlicButtonRef>[
      for (final Object? e in list)
        if (FlicButtonRef.fromJson(e) case final FlicButtonRef b) b,
    ];
    unawaited(_repo.setPartnerButtons(buttons));
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
  }
}
