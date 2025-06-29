// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:cryptography/cryptography.dart';

class EcdhKeyService {
  final algorithm = X25519();
  late SimpleKeyPair _keyPair;

  Future<void> generateKeyPair() async {
    _keyPair = await algorithm.newKeyPair();
  }

  Future<String> getPublicKeyBase64() async {
    final publicKey = await _keyPair.extractPublicKey();
    return base64Encode(publicKey.bytes);
  }

  Future<SecretKey> deriveSharedSecret(
    final SimplePublicKey remotePublicKey,
  ) async => algorithm.sharedSecretKey(
    keyPair: _keyPair,
    remotePublicKey: remotePublicKey,
  );
}
