// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureConfig {
  // Private constructor to prevent instantiation
  SecureConfig._();

  static const _storage = FlutterSecureStorage();
  static const _keyPrefix = 'steady_yes_secure_config_';

  // Feature flags for sherpa_onnx experimentation
  static bool get sherpaExperimentEnabled => true;
  static bool get showExperimentalUi => true;

  // Encrypt and store a secret
  static Future<void> storeSecret(final String key, final String value) async {
    final encryptedKey = _hashKey(key);
    await _storage.write(key: _keyPrefix + encryptedKey, value: value);
  }

  // Retrieve and decrypt a secret
  static Future<String?> getSecret(final String key) async {
    final encryptedKey = _hashKey(key);
    return _storage.read(key: _keyPrefix + encryptedKey);
  }

  // Hash the key for storage
  static String _hashKey(final String key) {
    final bytes = utf8.encode(key);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // Clear all stored secrets
  static Future<void> clearAllSecrets() async {
    await _storage.deleteAll();
  }
}
