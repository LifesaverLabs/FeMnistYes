// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';
import 'package:cryptography/cryptography.dart';

class EcdhKeyService {
  final algorithm = X25519();
  SimpleKeyPair? _keyPair;

  Future<void> generateKeyPair() async {
    _keyPair = await algorithm.newKeyPair();
  }

  Future<String> getPublicKeyBase64() async {
    final publicKey = await _keyPair!.extractPublicKey();
    return base64Encode(publicKey.bytes);
  }

  Future<SecretKey> deriveSharedSecret(SimplePublicKey remotePublicKey) async {
    return await algorithm.sharedSecretKey(
      keyPair: _keyPair!,
      remotePublicKey: remotePublicKey,
    );
  }
}
