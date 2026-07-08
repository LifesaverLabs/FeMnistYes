// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/data/services/flic/flic_sync_handler.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/pairing/message_framing.dart';
import 'package:saferyes/data/services/sync/couple_sync_coordinator.dart';
import 'package:saferyes/data/services/sync/voiceprint_sync_handler.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/bond/sync/bond_sync_handler.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/closeness/sync/closeness_sync_handler.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/ground_rules/sync/ground_rules_sync_handler.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/journal/sync/clip_sync_handler.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/session/sync/session_sync_handler.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/sync/sti_appointment_sync_handler.dart';

/// The couple-sync stack for one live pairing connection: a [CoupleSyncService]
/// over a connected [SyncTransport] plus a [CoupleSyncCoordinator] wired to the
/// per-feature handlers (ground rules, bond greens, session safewords).
///
/// Constructed when a pairing link goes live (its lifecycle follows the BLE
/// link) and disposed on disconnect. The [SyncTransport] comes from the BLE
/// adapters (`ble_sync_transport.dart`); `sessionKey` is the derived pairing
/// key; `keys`/`partnerSigningKeyBase64` enable signing + inbound verification.
class LiveCoupleSync {
  LiveCoupleSync._(this.service, this.coordinator);

  factory LiveCoupleSync.connect({
    required final SyncTransport transport,
    required final List<int> sessionKey,
    required final GroundRulesCubit groundRules,
    required final BondCubit bond,
    required final SessionCubit session,
    final FlicConfigRepository? flicConfig,
    final StiCubit? sti,
    final VoiceprintStore? voiceprints,
    final ClipCubit? clips,
    final ClosenessCubit? closeness,
    final EcdhKeyService? keys,
    final String? partnerSigningKeyBase64,
    final void Function()? onPartnerFrame,
  }) {
    final service = CoupleSyncService(
      transport: transport,
      cipher: SessionCipher(sessionKey),
      keys: keys,
      partnerSigningKeyBase64: partnerSigningKeyBase64,
      // Safewords are never pushed cross-distance: sync them over BLE only, never
      // the cloud relay. (Local recognition/reaction is on-device, unaffected.)
      // Voiceprints are biometric data — same rule, BLE only.
      directOnlyTypes: const <String>{
        SessionSyncHandler.kType,
        VoiceprintSyncHandler.kType,
      },
    );
    final coordinator = CoupleSyncCoordinator(
      service: service,
      onInboundFrame: onPartnerFrame,
      handlers: [
        GroundRulesSyncHandler(groundRules),
        BondSyncHandler(bond),
        SessionSyncHandler(session),
        // Share the couple's Flic buttons across both bed locations.
        if (flicConfig != null) FlicSyncHandler(flicConfig),
        // "Your partner booked an STI test" heads-up.
        if (sti != null) StiAppointmentSyncHandler(sti),
        // Mirror each phone's own voiceprint so BOTH voices are enrolled on
        // BOTH phones — required for confident speaker attribution.
        if (voiceprints != null) VoiceprintSyncHandler(voiceprints),
        // Clip replays + own-copy delete requests/confirmations.
        if (clips != null) ClipSyncHandler(clips),
        // The closeness-dial signal — want/cues/green days — delivered to the
        // partner. Rides the default transports (BLE near, sealed relay apart).
        if (closeness != null) ClosenessSyncHandler(closeness),
      ],
    );
    return LiveCoupleSync._(service, coordinator);
  }

  final CoupleSyncService service;
  final CoupleSyncCoordinator coordinator;

  Future<void> dispose() async {
    await coordinator.dispose();
    await service.dispose();
  }
}
