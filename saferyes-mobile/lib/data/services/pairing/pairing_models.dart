// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';
import 'dart:typed_data';

import 'package:meta/meta.dart';

/// The content of a Safer Yes pairing QR code (and of the in-band
/// `bump_hello` during bump-to-pair).
///
/// Carries everything the scanning phone needs to derive the pairing:
/// the presenter's X25519 agreement key, their Ed25519 verification key,
/// a display name, and the attested date of birth that feeds the
/// age-legality check in `lib/domain/logic`. The whole payload is signed
/// by the presenting device's Ed25519 key so any tampering between
/// display and scan is detectable ([signedBytes] is the exact byte string
/// the signature covers).
@immutable
class PairingPayload {
  const PairingPayload({
    required this.version,
    required this.deviceId,
    required this.publicKey,
    required this.signingKey,
    required this.displayName,
    required this.dateOfBirth,
    required this.createdAt,
    required this.signature,
  });

  /// Parses the JSON map produced by [toJson].
  ///
  /// Throws [FormatException] when required fields are missing or badly
  /// typed — callers translate that into a friendly "couldn't read this
  /// code" state.
  factory PairingPayload.fromJson(final Map<String, Object?> json) {
    final version = json['v'];
    final deviceId = json['id'];
    final publicKey = json['pk'];
    final signingKey = json['spk'];
    final displayName = json['name'];
    final dob = json['dob'];
    final ts = json['ts'];
    final signature = json['sig'];
    if (version is! int ||
        deviceId is! String ||
        publicKey is! String ||
        signingKey is! String ||
        displayName is! String ||
        dob is! String ||
        ts is! int ||
        signature is! String) {
      throw const FormatException('Pairing payload fields missing or mistyped');
    }
    return PairingPayload(
      version: version,
      deviceId: deviceId,
      publicKey: publicKey,
      signingKey: signingKey,
      displayName: displayName,
      dateOfBirth: DateTime.parse(dob),
      createdAt: DateTime.fromMillisecondsSinceEpoch(ts),
      signature: signature,
    );
  }

  /// Payload format version; bump on breaking wire changes.
  static const int currentVersion = 1;

  final int version;

  /// Stable identifier of the presenting device (a UUID minted once per
  /// install, not a radio address).
  final String deviceId;

  /// Base64url X25519 agreement public key.
  final String publicKey;

  /// Base64url Ed25519 verification public key (the "device key" that
  /// signed this payload).
  final String signingKey;

  /// The presenter's chosen display name.
  final String displayName;

  /// Attested date of birth (date precision) for the age-legality check.
  final DateTime dateOfBirth;

  /// When the payload was minted; scanned codes outside the freshness
  /// window are rejected.
  final DateTime createdAt;

  /// Base64url Ed25519 signature over [signedBytes].
  final String signature;

  /// ISO-8601 date (no time component) for [dateOfBirth].
  String get dateOfBirthIso {
    final y = dateOfBirth.year.toString().padLeft(4, '0');
    final m = dateOfBirth.month.toString().padLeft(2, '0');
    final d = dateOfBirth.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// The canonical byte string covered by [signature]: every field except
  /// the signature itself, JSON-encoded with a fixed key order. Kept
  /// stable forever — verification depends on it.
  Uint8List signedBytes() => Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'v': version,
        'id': deviceId,
        'pk': publicKey,
        'spk': signingKey,
        'name': displayName,
        'dob': dateOfBirthIso,
        'ts': createdAt.millisecondsSinceEpoch,
      }),
    ),
  );

  Map<String, Object?> toJson() => {
    'v': version,
    'id': deviceId,
    'pk': publicKey,
    'spk': signingKey,
    'name': displayName,
    'dob': dateOfBirthIso,
    'ts': createdAt.millisecondsSinceEpoch,
    'sig': signature,
  };

  /// Field-tweaked copy (used by tests to build tampered payloads).
  PairingPayload copyWith({
    final int? version,
    final String? deviceId,
    final String? publicKey,
    final String? signingKey,
    final String? displayName,
    final DateTime? dateOfBirth,
    final DateTime? createdAt,
    final String? signature,
  }) => PairingPayload(
    version: version ?? this.version,
    deviceId: deviceId ?? this.deviceId,
    publicKey: publicKey ?? this.publicKey,
    signingKey: signingKey ?? this.signingKey,
    displayName: displayName ?? this.displayName,
    dateOfBirth: dateOfBirth ?? this.dateOfBirth,
    createdAt: createdAt ?? this.createdAt,
    signature: signature ?? this.signature,
  );
}

/// A partner this device has completed a pairing ceremony with.
///
/// Key material is never stored here: [sharedSecretRef] names the
/// secure-storage entry holding the derived session key, so this record
/// is safe to persist in the (already encrypted) database.
@immutable
class PairedPartner {
  const PairedPartner({
    required this.id,
    required this.name,
    required this.publicKey,
    required this.sharedSecretRef,
    required this.pairedAt,
  });

  factory PairedPartner.fromJson(final Map<String, Object?> json) =>
      PairedPartner(
        id: json['id']! as String,
        name: json['name']! as String,
        publicKey: json['publicKey']! as String,
        sharedSecretRef: json['sharedSecretRef']! as String,
        pairedAt: DateTime.parse(json['pairedAt']! as String),
      );

  /// The partner device's [PairingPayload.deviceId].
  final String id;

  /// The partner's display name at pairing time.
  final String name;

  /// Base64url X25519 agreement public key of the partner.
  final String publicKey;

  /// Secure-storage key under which the derived session key lives.
  final String sharedSecretRef;

  final DateTime pairedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'publicKey': publicKey,
    'sharedSecretRef': sharedSecretRef,
    'pairedAt': pairedAt.toIso8601String(),
  };
}
