// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Minimal key-value secret storage.
///
/// Production uses [FlutterSecureStore] (platform keychain/keystore);
/// tests use [InMemorySecureStore]. Ported from safeword-mobile's
/// `PairingSecretStore`, promoted to the shared seam for everything in
/// this package that touches key material.
abstract class SecureStore {
  Future<String?> read(final String key);
  Future<void> write(final String key, final String value);
  Future<void> delete(final String key);

  /// Wipes EVERY secret this app stored (delete-account): pairing identity,
  /// session keys, clip key, PINs.
  Future<void> deleteAll();
}

/// [SecureStore] backed by the platform keychain/keystore.
class FlutterSecureStore implements SecureStore {
  const FlutterSecureStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(final String key) => _storage.read(key: key);

  @override
  Future<void> write(final String key, final String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(final String key) => _storage.delete(key: key);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}

/// In-memory [SecureStore] for tests.
class InMemorySecureStore implements SecureStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(final String key) async => _values[key];

  @override
  Future<void> write(final String key, final String value) async =>
      _values[key] = value;

  @override
  Future<void> delete(final String key) async => _values.remove(key);

  @override
  Future<void> deleteAll() async => _values.clear();
}

/// The device's long-lived pairing identity and the crypto around it.
///
/// Owns two keypairs, both derived from 32-byte seeds persisted in the
/// [SecureStore]:
///
/// * an **X25519 agreement key** — Diffie-Hellman with the partner's
///   public key yields the shared secret;
/// * an **Ed25519 signing key** — signs the pairing QR payload and sync
///   envelopes (X25519 keys cannot sign).
///
/// Session keys never come straight from the raw DH output: they are
/// derived with HKDF-SHA256 ([deriveSessionKey]) bound to both parties'
/// public keys, matching safeword-mobile's HKDF approach with the legacy
/// ephemeral-key and token paths removed (Safer Yes identities are
/// long-lived, and pairing is offline/BLE-only by design).
class EcdhKeyService {
  EcdhKeyService({required final SecureStore store, final Random? random})
    : _store = store,
      _random = random ?? Random.secure();

  /// Secure-storage keys for the persisted private seeds.
  static const String storageKeyAgreementSeed =
      'saferyes_device_agreement_seed';
  static const String storageKeySigningSeed = 'saferyes_device_signing_seed';

  static const int seedLength = 32;
  static const int sessionKeyLength = 32;

  /// HKDF domain-separation label; versioned with the pairing protocol.
  static const String hkdfInfoLabel = 'saferyes-pairing-v1';

  final SecureStore _store;
  final Random _random;
  final X25519 _agreement = X25519();
  final Ed25519 _signing = Ed25519();

  SimpleKeyPair? _agreementKeyPair;
  SimpleKeyPair? _signingKeyPair;

  /// Loads the persisted keypairs, generating and persisting fresh seeds
  /// on first run. Idempotent; all other members require it first.
  Future<void> initialize() async {
    _agreementKeyPair ??= await _agreement.newKeyPairFromSeed(
      await _loadOrCreateSeed(storageKeyAgreementSeed),
    );
    _signingKeyPair ??= await _signing.newKeyPairFromSeed(
      await _loadOrCreateSeed(storageKeySigningSeed),
    );
  }

  /// Base64url X25519 agreement public key (goes into the QR payload).
  Future<String> agreementPublicKeyBase64() async {
    final publicKey = await _requireAgreementKeyPair().extractPublicKey();
    return base64UrlEncode(publicKey.bytes);
  }

  /// Base64url Ed25519 verification public key.
  Future<String> signingPublicKeyBase64() async {
    final publicKey = await _requireSigningKeyPair().extractPublicKey();
    return base64UrlEncode(publicKey.bytes);
  }

  /// Signs [message] with the device's Ed25519 key.
  Future<Uint8List> sign(final List<int> message) async {
    final signature = await _signing.sign(
      message,
      keyPair: _requireSigningKeyPair(),
    );
    return Uint8List.fromList(signature.bytes);
  }

  /// Verifies an Ed25519 [signature] over [message] against a peer's
  /// base64url verification key. Malformed inputs verify false.
  Future<bool> verify({
    required final List<int> message,
    required final List<int> signature,
    required final String signingPublicKeyBase64,
  }) async {
    final List<int> keyBytes;
    try {
      keyBytes = base64Url.decode(signingPublicKeyBase64);
    } on FormatException {
      return false;
    }
    try {
      return await _signing.verify(
        message,
        signature: Signature(
          signature,
          publicKey: SimplePublicKey(keyBytes, type: KeyPairType.ed25519),
        ),
      );
    } catch (_) {
      // Wrong-length keys/signatures are "not verified", not crashes.
      return false;
    }
  }

  /// Raw X25519 shared secret with the peer's base64url agreement key.
  ///
  /// Never use this directly as a cipher key — feed [deriveSessionKey].
  Future<Uint8List> sharedSecretWith(final String remotePublicKeyBase64) async {
    final secret = await _agreement.sharedSecretKey(
      keyPair: _requireAgreementKeyPair(),
      remotePublicKey: SimplePublicKey(
        base64Url.decode(remotePublicKeyBase64),
        type: KeyPairType.x25519,
      ),
    );
    return Uint8List.fromList(await secret.extractBytes());
  }

  /// Derives the 32-byte AES-256-GCM session key for the pairing with the
  /// holder of [remotePublicKeyBase64].
  ///
  /// HKDF-SHA256 over the DH shared secret, with the info bound to the
  /// [hkdfInfoLabel] and BOTH public keys in lexicographic order — so the
  /// two phones compute identical keys and a secret derived for one
  /// partner can never be confused with another's.
  Future<Uint8List> deriveSessionKey({
    required final String remotePublicKeyBase64,
    final List<int> salt = const [],
  }) async {
    final ikm = await sharedSecretWith(remotePublicKeyBase64);
    final ownKey = await agreementPublicKeyBase64();
    final sortedKeys = [ownKey, remotePublicKeyBase64]..sort();
    final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: sessionKeyLength);
    final derived = await hkdf.deriveKey(
      secretKey: SecretKey(ikm),
      nonce: salt,
      info: utf8.encode('$hkdfInfoLabel|${sortedKeys[0]}|${sortedKeys[1]}'),
    );
    return Uint8List.fromList(await derived.extractBytes());
  }

  /// Deletes the persisted seeds and forgets the in-memory keypairs
  /// (account deletion). The next [initialize] mints a new identity.
  Future<void> reset() async {
    await _store.delete(storageKeyAgreementSeed);
    await _store.delete(storageKeySigningSeed);
    _agreementKeyPair = null;
    _signingKeyPair = null;
  }

  Future<List<int>> _loadOrCreateSeed(final String storageKey) async {
    final existing = await _store.read(storageKey);
    if (existing != null) {
      return base64Url.decode(existing);
    }
    final seed = List<int>.generate(seedLength, (_) => _random.nextInt(256));
    await _store.write(storageKey, base64UrlEncode(seed));
    return seed;
  }

  SimpleKeyPair _requireAgreementKeyPair() {
    final keyPair = _agreementKeyPair;
    if (keyPair == null) {
      throw StateError('EcdhKeyService.initialize() has not been awaited');
    }
    return keyPair;
  }

  SimpleKeyPair _requireSigningKeyPair() {
    final keyPair = _signingKeyPair;
    if (keyPair == null) {
      throw StateError('EcdhKeyService.initialize() has not been awaited');
    }
    return keyPair;
  }
}
