// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// AES-256-GCM encryption for a sealed conflict-recording's audio blob.
///
/// A clip's raw PCM is encrypted here so that the blob is ciphertext both at
/// rest (in the SQLCipher drift DB) and in transit (mirrored to the partner
/// over BLE) — the plaintext audio never leaves this boundary. The wire/at-rest
/// format is `nonce (12 bytes) || ciphertext || tag (16 bytes)`, identical to
/// the pairing channel's `SessionCipher`; this class is the same AES-GCM
/// primitive but works on plain [Uint8List] in and out rather than the locked
/// `SealedMessage` type.
///
/// The `key` is the per-couple shared key derived from the pairing, so BOTH
/// phones hold it and BOTH can decrypt and play the clip — equal ownership,
/// by design. This cipher deliberately carries no integrity anchor of its own:
/// the plaintext SHA-256 tamper anchor lives on the `SealedRecording`, not here.
class ClipCipher {
  /// [key] must be the 32-byte per-couple shared key derived from the pairing.
  ClipCipher(final List<int> key) : _key = List.unmodifiable(key) {
    if (key.length != 32) {
      throw ArgumentError.value(key.length, 'key', 'must be 32 bytes');
    }
  }

  static const int nonceLength = 12;
  static const int tagLength = 16;

  final List<int> _key;
  final AesGcm _algorithm = AesGcm.with256bits();

  /// Encrypts [plaintext] (a clip's PCM) into `nonce || ciphertext || tag`.
  ///
  /// A fresh random nonce is generated per call, so encrypting the same clip
  /// twice yields different sealed bytes.
  Future<Uint8List> encrypt(final List<int> plaintext) async {
    final nonce = _algorithm.newNonce();
    final secretBox = await _algorithm.encrypt(
      plaintext,
      secretKey: SecretKey(_key),
      nonce: nonce,
    );
    return Uint8List.fromList(
      nonce + secretBox.cipherText + secretBox.mac.bytes,
    );
  }

  /// Decrypts the output of [encrypt], returning the original PCM bytes.
  ///
  /// Throws [ArgumentError] on malformed input (too short to hold a nonce and
  /// tag) and lets [SecretBoxAuthenticationError] propagate when authentication
  /// fails (wrong key or tampered bytes).
  Future<Uint8List> decrypt(final List<int> sealed) async {
    if (sealed.length < nonceLength + tagLength) {
      throw ArgumentError.value(
        sealed.length,
        'sealed',
        'too short to hold nonce and tag',
      );
    }
    final nonce = sealed.sublist(0, nonceLength);
    final cipherText = sealed.sublist(nonceLength, sealed.length - tagLength);
    final mac = Mac(sealed.sublist(sealed.length - tagLength));
    final clearText = await _algorithm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: SecretKey(_key),
    );
    return Uint8List.fromList(clearText);
  }
}
