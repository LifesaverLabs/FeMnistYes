// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/models/division_disclosure.dart';
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/service/experience_preferences_repository.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_message_codec.dart';
import 'package:safeword/service/partner_message_router.dart';

/// Exchanges experience divisions between paired partners over the sealed
/// channel (PRD FR-2.1/FR-2.2). Sends my division on connect and on
/// change; records the partner's stated division (verified) and surfaces
/// a [DivisionDisclosure] for the disclosure moment.
///
/// The division travels only inside the encrypted channel — never the BLE
/// advertisement, never the cloud relay.
class DivisionSyncService {
  DivisionSyncService({
    required final ExperiencePreferencesRepository repository,
    required final PairingConnectionManager manager,
    final String partnerName = '',
    final DateTime Function()? clock,
  }) : _repository = repository,
       _manager = manager,
       _partnerName = partnerName,
       _clock = clock ?? DateTime.now;

  /// App-wide instance, created during startup; null in widget tests.
  static DivisionSyncService? appInstance;

  final ExperiencePreferencesRepository _repository;
  final PairingConnectionManager _manager;
  final String _partnerName;
  final DateTime Function() _clock;

  /// The latest disclosure to show, or null when nothing new to disclose.
  /// The pairing screen watches this and pops the disclosure moment.
  final ValueNotifier<DivisionDisclosure?> disclosure =
      ValueNotifier<DivisionDisclosure?>(null);

  int? _partnerId;
  PartnerMessageRouter? _router;
  StreamSubscription<PartnerMessage>? _sub;
  int _seq = 0;
  bool _running = false;

  /// Begins listening for the partner's division for [partnerId].
  Future<void> start({required final int partnerId}) async {
    if (_running) {
      return;
    }
    _running = true;
    _partnerId = partnerId;
    _router = PartnerMessageRouter(
      source: _manager.controller.incomingData,
      clock: _clock,
    );
    _sub = _router!
        .ofType(PartnerMessageType.divisionSync)
        .listen(_onPartnerDivision);
  }

  /// Sends my current division to the paired partner. Call after a
  /// pairing completes and whenever the user changes their division.
  Future<void> shareMyDivision() async {
    final controller = _manager.controller;
    if (controller.status != PairingSessionStatus.paired) {
      return;
    }
    final mine = await _repository.userDivision();
    try {
      await controller.sendData(
        PartnerMessageCodec.encode(
          type: PartnerMessageType.divisionSync,
          payload: {'division': mine.wire},
          timestamp: _clock(),
          seq: ++_seq,
        ),
      );
    } catch (e) {
      debugPrint('Division sync send failed: $e');
    }
  }

  Future<void> _onPartnerDivision(final PartnerMessage message) async {
    final partnerId = _partnerId;
    if (partnerId == null) {
      return;
    }
    final theirs = ExperienceDivision.fromWireOrNull(
      message.payload['division'] as String?,
    );
    if (theirs == null) {
      return; // Unparseable — ignore rather than narrow silently.
    }
    await _repository.recordPartnerDivision(
      partnerId: partnerId,
      division: theirs,
      verified: true,
    );
    final mine = await _repository.userDivision();
    disclosure.value = DivisionDisclosure(
      mine: mine,
      theirs: theirs,
      partnerName: _partnerName,
    );
  }

  /// Clears a shown disclosure (the screen dismissed it).
  void acknowledgeDisclosure() {
    disclosure.value = null;
  }

  Future<void> dispose() async {
    _running = false;
    await _sub?.cancel();
    _sub = null;
    await _router?.dispose();
    _router = null;
    disclosure.dispose();
  }
}
