// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';

class SecureConfig {
  static const _storage = FlutterSecureStorage();
  static const _keyPrefix = 'steady_yes_secure_config_';
  
  // Feature flags for sherpa_onnx experimentation
  static const bool sherpaExperimentEnabled = false;
  static const bool showExperimentalUi = false;
  
  // Encrypt and store a secret
  static Future<void> storeSecret(String key, String value) async {
    final encryptedKey = _hashKey(key);
    await _storage.write(key: _keyPrefix + encryptedKey, value: value);
  }

  // Retrieve and decrypt a secret
  static Future<String?> getSecret(String key) async {
    final encryptedKey = _hashKey(key);
    return await _storage.read(key: _keyPrefix + encryptedKey);
  }

  // Hash the key for storage
  static String _hashKey(String key) {
    final bytes = utf8.encode(key);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // Clear all stored secrets
  static Future<void> clearAllSecrets() async {
    await _storage.deleteAll();
  }
} 