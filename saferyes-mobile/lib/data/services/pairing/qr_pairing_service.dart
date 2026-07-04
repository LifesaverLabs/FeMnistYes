// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';
import 'dart:math';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/pairing/pairing_models.dart';

/// Thrown when a scanned pairing code cannot be used.
class QrPairingException implements Exception {
  QrPairingException(this.code, this.message);

  /// Machine-readable code: `bad_payload`, `bad_version`, `stale`,
  /// `bad_signature`, or `self_pair`.
  final String code;
  final String message;

  @override
  String toString() => 'QrPairingException($code): $message';
}

/// Builds and consumes the Safer Yes pairing QR code.
///
/// The QR text is `base64url(utf8(json))` of a [PairingPayload], signed
/// with the presenting device's Ed25519 key. The QR itself is the trusted
/// out-of-band channel (like safeword-mobile's ceremony); the signature
/// additionally binds the display name and attested date of birth to the
/// key material so nothing between screen and camera can be edited
/// undetected.
///
/// Rendering (qr_flutter) and scanning (mobile_scanner) stay in the
/// feature layer — this service only speaks strings.
class QrPairingService {
  QrPairingService({
    required final EcdhKeyService keys,
    required final SecureStore store,
    final Clock clock = const SystemClock(),
    final Random? random,
  }) : _keys = keys,
       _store = store,
       _clock = clock,
       _random = random ?? Random.secure();

  /// How long a displayed code stays scannable. Codes are minted on
  /// screen-open, so this only needs to cover the couple's fumble time.
  static const Duration freshnessWindow = Duration(minutes: 2);

  /// Secure-storage prefix for derived session keys; the full ref is
  /// `<prefix><partner deviceId>` (see [PairedPartner.sharedSecretRef]).
  static const String sharedSecretRefPrefix = 'saferyes_session_key_';

  /// Secure-storage key for this install's stable pairing device id.
  static const String storageKeyDeviceId = 'saferyes_device_id';

  final EcdhKeyService _keys;
  final SecureStore _store;
  final Clock _clock;
  final Random _random;

  /// This install's stable device id — a random 128-bit value minted once
  /// and persisted in secure storage (never a radio/hardware address).
  Future<String> deviceId() async {
    final String? existing = await _store.read(storageKeyDeviceId);
    if (existing != null) {
      return existing;
    }
    final List<int> bytes = List<int>.generate(
      16,
      (final _) => _random.nextInt(256),
    );
    final String id = base64UrlEncode(bytes);
    await _store.write(storageKeyDeviceId, id);
    return id;
  }

  /// Convenience over [buildQrPayload] that supplies this install's own
  /// [deviceId]. The feature layer renders the returned text as a QR image.
  Future<String> buildMyQrText({
    required final String displayName,
    required final DateTime dateOfBirth,
  }) async => buildQrPayload(
    deviceId: await deviceId(),
    displayName: displayName,
    dateOfBirth: dateOfBirth,
  );

  /// Builds the signed QR text for this device.
  ///
  /// [dateOfBirth] is the presenting user's attested DOB — carried so the
  /// scanning partner's legality engine can run the age check before the
  /// pairing is celebrated.
  Future<String> buildQrPayload({
    required final String deviceId,
    required final String displayName,
    required final DateTime dateOfBirth,
  }) async {
    await _keys.initialize();
    final unsigned = PairingPayload(
      version: PairingPayload.currentVersion,
      deviceId: deviceId,
      publicKey: await _keys.agreementPublicKeyBase64(),
      signingKey: await _keys.signingPublicKeyBase64(),
      displayName: displayName,
      dateOfBirth: dateOfBirth,
      createdAt: _clock.now(),
      signature: '',
    );
    final signed = unsigned.copyWith(
      signature: base64UrlEncode(await _keys.sign(unsigned.signedBytes())),
    );
    return base64UrlEncode(utf8.encode(jsonEncode(signed.toJson())));
  }

  /// Parses and authenticates scanned QR [qrText].
  ///
  /// Throws [QrPairingException] (`bad_payload`, `bad_version`, `stale`,
  /// `bad_signature`) when the code cannot be trusted.
  Future<PairingPayload> parseQrPayload(final String qrText) async {
    final PairingPayload payload;
    try {
      final Object? decoded = jsonDecode(utf8.decode(base64Url.decode(qrText)));
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('not a JSON object');
      }
      payload = PairingPayload.fromJson(decoded);
    } on FormatException catch (e) {
      throw QrPairingException('bad_payload', 'Unreadable code: $e');
    }

    if (payload.version != PairingPayload.currentVersion) {
      throw QrPairingException(
        'bad_version',
        'Unsupported payload version ${payload.version}',
      );
    }
    final age = _clock.now().difference(payload.createdAt);
    if (age.abs() > freshnessWindow) {
      throw QrPairingException('stale', 'This code has expired');
    }

    final List<int> signatureBytes;
    try {
      signatureBytes = base64Url.decode(payload.signature);
    } on FormatException {
      throw QrPairingException('bad_signature', 'Signature is not base64url');
    }
    final verified = await _keys.verify(
      message: payload.signedBytes(),
      signature: signatureBytes,
      signingPublicKeyBase64: payload.signingKey,
    );
    if (!verified) {
      throw QrPairingException(
        'bad_signature',
        'Payload signature does not verify',
      );
    }
    return payload;
  }

  /// Derives the pairing from an authenticated [payload]: computes the
  /// ECDH session key with the partner's agreement key, persists it in
  /// secure storage, and returns the [PairedPartner] record for the
  /// repository layer.
  ///
  /// Both phones run this against each other's payload and end up holding
  /// the identical session key.
  Future<PairedPartner> derivePairing(
    final PairingPayload payload, {
    required final String ownDeviceId,
  }) async {
    if (payload.deviceId == ownDeviceId) {
      throw QrPairingException('self_pair', 'Scanned this device’s own code');
    }
    await _keys.initialize();
    final sessionKey = await _keys.deriveSessionKey(
      remotePublicKeyBase64: payload.publicKey,
    );
    final sharedSecretRef = '$sharedSecretRefPrefix${payload.deviceId}';
    await _store.write(sharedSecretRef, base64UrlEncode(sessionKey));
    return PairedPartner(
      id: payload.deviceId,
      name: payload.displayName,
      publicKey: payload.publicKey,
      sharedSecretRef: sharedSecretRef,
      pairedAt: _clock.now(),
    );
  }

  /// Removes the persisted session key for [partner] (unlink).
  Future<void> forgetPairing(final PairedPartner partner) =>
      _store.delete(partner.sharedSecretRef);
}
