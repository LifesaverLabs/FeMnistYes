// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureConfig {
  // Private constructor to prevent instantiation
  SecureConfig._();

  static const _storage = FlutterSecureStorage();
  static const _keyPrefix = 'safeword_secure_config_';

  // Feature flags for sherpa_onnx experimentation
  static bool get sherpaExperimentEnabled => true;
  static bool get showExperimentalUi => true;

  /// Bump-to-pair + cheating-aware disconnection (APP-308).
  ///
  /// A compile-time build gate, not a runtime toggle: only builds run with
  /// `--dart-define=BUMP_TO_PAIR=true` contain the bump pairing entry
  /// points, unpair notices, and recent-disconnection disclosures. Store
  /// builds without the define keep today's behavior bit-for-bit (the
  /// const lets the compiler eliminate the gated branches entirely).
  static const bool bumpToPairEnabled = bool.fromEnvironment('BUMP_TO_PAIR');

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
