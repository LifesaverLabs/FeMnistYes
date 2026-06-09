// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:math';
import 'dart:typed_data';

// Package imports:
import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

/// Pure cryptographic primitives for the Bluetooth pairing protocol.
///
/// All members are static and side-effect free so they can be unit tested
/// with published test vectors (RFC 4231 for HMAC, RFC 5869 for HKDF).
class PairingCryptoService {
  PairingCryptoService._();

  static const int aesGcmNonceLength = 12;
  static const int aesGcmTagLength = 16;

  /// HMAC-SHA256 of [message] keyed with [key].
  static Uint8List hmacSha256({
    required final List<int> key,
    required final List<int> message,
  }) {
    final hmac = crypto.Hmac(crypto.sha256, key);
    return Uint8List.fromList(hmac.convert(message).bytes);
  }

  /// HKDF-SHA256 (RFC 5869) deriving [length] bytes from [ikm].
  static Future<Uint8List> hkdfSha256({
    required final List<int> ikm,
    required final List<int> salt,
    required final List<int> info,
    required final int length,
  }) async {
    final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: length);
    final derived = await hkdf.deriveKey(
      secretKey: SecretKey(ikm),
      nonce: salt,
      info: info,
    );
    return Uint8List.fromList(await derived.extractBytes());
  }

  /// SHA-256 digest of [data].
  static Uint8List sha256Bytes(final List<int> data) =>
      Uint8List.fromList(crypto.sha256.convert(data).bytes);

  /// Compares two byte lists in constant time to avoid timing side channels.
  static bool constantTimeEquals(final List<int> a, final List<int> b) {
    if (a.length != b.length) {
      return false;
    }
    int diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  /// Encrypts [plaintext] with AES-256-GCM.
  ///
  /// Returns `nonce (12 bytes) || ciphertext || tag (16 bytes)`.
  static Future<Uint8List> aesGcmSeal({
    required final List<int> key,
    required final List<int> plaintext,
  }) async {
    final algorithm = AesGcm.with256bits();
    final nonce = algorithm.newNonce();
    final secretBox = await algorithm.encrypt(
      plaintext,
      secretKey: SecretKey(key),
      nonce: nonce,
    );
    return Uint8List.fromList(
      nonce + secretBox.cipherText + secretBox.mac.bytes,
    );
  }

  /// Decrypts the output of [aesGcmSeal].
  ///
  /// Throws [ArgumentError] on malformed input and
  /// [SecretBoxAuthenticationError] when authentication fails.
  static Future<Uint8List> aesGcmOpen({
    required final List<int> key,
    required final List<int> sealed,
  }) async {
    if (sealed.length < aesGcmNonceLength + aesGcmTagLength) {
      throw ArgumentError('Sealed payload too short: ${sealed.length} bytes');
    }
    final nonce = sealed.sublist(0, aesGcmNonceLength);
    final cipherText = sealed.sublist(
      aesGcmNonceLength,
      sealed.length - aesGcmTagLength,
    );
    final mac = Mac(sealed.sublist(sealed.length - aesGcmTagLength));
    final algorithm = AesGcm.with256bits();
    final clearText = await algorithm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: SecretKey(key),
    );
    return Uint8List.fromList(clearText);
  }

  /// Generates a random pairing token of [length] bytes.
  ///
  /// Callers must pass a cryptographically secure [random] in production
  /// (e.g. `Random.secure()`); tests may inject a seeded [Random].
  static Uint8List generateToken({
    required final Random random,
    final int length = 16,
  }) => Uint8List.fromList(
    List<int>.generate(length, (_) => random.nextInt(256)),
  );
}
