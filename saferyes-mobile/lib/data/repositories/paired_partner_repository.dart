// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:meta/meta.dart';

import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/pairing/pairing_models.dart';

/// The durable identity of the paired partner, persisted so the couple
/// recording/BLE link can be re-established after an app restart.
///
/// Extends [PairedPartner] (the record `QrPairingService.derivePairing`
/// returns) with the partner's Ed25519 [signingPublicKeyBase64] — the field
/// the couple-sync link needs to verify inbound clip authorship, and which the
/// transient [PairedPartner] does not carry. No secret key material lives here:
/// [sharedSecretRef] merely NAMES the secure-storage entry holding the derived
/// session key, so this record is safe in the (already encrypted) settings DB.
@immutable
class DurablePairedPartner {
  const DurablePairedPartner({
    required this.partnerId,
    required this.name,
    required this.publicKey,
    required this.signingPublicKeyBase64,
    required this.sharedSecretRef,
    required this.pairedAt,
  });

  /// Builds the durable record from the [PairedPartner] `derivePairing`
  /// returned plus the partner's Ed25519 verification key from the scanned
  /// [PairingPayload] (`PairingPayload.signingKey`).
  factory DurablePairedPartner.fromPairedPartner(
    final PairedPartner partner, {
    required final String signingPublicKeyBase64,
  }) => DurablePairedPartner(
    partnerId: partner.id,
    name: partner.name,
    publicKey: partner.publicKey,
    signingPublicKeyBase64: signingPublicKeyBase64,
    sharedSecretRef: partner.sharedSecretRef,
    pairedAt: partner.pairedAt,
  );

  factory DurablePairedPartner.fromJson(final Map<String, Object?> json) =>
      DurablePairedPartner(
        partnerId: json['partnerId']! as String,
        name: json['name']! as String,
        publicKey: json['publicKey']! as String,
        signingPublicKeyBase64: json['signingPublicKeyBase64']! as String,
        sharedSecretRef: json['sharedSecretRef']! as String,
        pairedAt: DateTime.parse(json['pairedAt']! as String),
      );

  /// The partner device's stable pairing id (`PairingPayload.deviceId`). Feeds
  /// the symmetric linkId and the BLE role assignment across restarts.
  final String partnerId;

  /// The partner's display name at pairing time.
  final String name;

  /// Base64url X25519 agreement public key of the partner.
  final String publicKey;

  /// Base64url Ed25519 verification key of the partner — used to authenticate
  /// inbound couple-sync envelopes (clip authorship).
  final String signingPublicKeyBase64;

  /// Secure-storage key under which the derived AES-256-GCM session key lives.
  final String sharedSecretRef;

  final DateTime pairedAt;

  Map<String, Object?> toJson() => {
    'partnerId': partnerId,
    'name': name,
    'publicKey': publicKey,
    'signingPublicKeyBase64': signingPublicKeyBase64,
    'sharedSecretRef': sharedSecretRef,
    'pairedAt': pairedAt.toIso8601String(),
  };
}

/// Durable, [SettingsStore]-backed store for the single paired partner's
/// identity + key references.
///
/// This is the missing persistence that lets the couple recording/BLE link
/// survive an app restart: `derivePairing` writes the session key to secure
/// storage, but the partner's identity (device id, keys, session-key ref) was
/// previously transient, so a relaunch had no partner to re-establish the link
/// with. Saving it here — as JSON under one settings key — closes that gap.
///
/// Fail-closed: [load] returns null when nothing is stored (or a record can't
/// be decoded), and the composition root treats a null partner as "no link".
class PairedPartnerRepository {
  const PairedPartnerRepository(this._store);

  final SettingsStore _store;

  /// Settings key holding the JSON-encoded [DurablePairedPartner].
  static const String storageKey = 'partnership.pairedPartner';

  /// Persists [partner], overwriting any previously stored record (a re-pair to
  /// a new partner replaces the old one).
  Future<void> save(final DurablePairedPartner partner) =>
      _store.setString(storageKey, jsonEncode(partner.toJson()));

  /// Loads the durable partner, or null when none is stored or the stored
  /// value can't be decoded (treated as "no partner" — fail-closed).
  Future<DurablePairedPartner?> load() async {
    final String? raw = await _store.getString(storageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        return null;
      }
      return DurablePairedPartner.fromJson(decoded);
    } on FormatException {
      return null;
      // Defensive: a corrupt persisted blob with the wrong shape decodes to
      // "no partner", never a crash.
      // ignore: avoid_catching_errors
    } on TypeError {
      return null;
    }
  }

  /// Clears the durable partner (unlink) so a severed link drops the partner
  /// identity. The session key in secure storage is cleared separately by the
  /// composition root (it owns the secure store).
  Future<void> clear() => _store.remove(storageKey);
}
