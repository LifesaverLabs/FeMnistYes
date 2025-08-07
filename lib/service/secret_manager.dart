// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// Project imports:
import 'package:safeword/secrets_dev.dart' show localSecrets;
import 'package:safeword/service/secure_config.dart';

class SecretManager {
  // Private constructor to prevent instantiation
  SecretManager._();

  static const _channel = MethodChannel(
    'com.getsafeword.healthyconsent/secrets',
  );

  static Future<String?> getSecret(final String key) async {
    try {
      final secureValue = await SecureConfig.getSecret(key);
      if (secureValue != null) {
        return secureValue;
      }

      try {
        final platformValue = await _channel.invokeMethod<String>('getSecret', {
          'key': key,
        });
        if (platformValue != null) {
          await SecureConfig.storeSecret(key, platformValue);
          return platformValue;
        }
      } catch (_) {
        // Native call failed — fallback
      }

      if (localSecrets.containsKey(key)) {
        debugPrint('Dev secret [$key] loaded from secrets_dev.dart');
        return localSecrets[key];
      }

      debugPrint('Secret for $key not found anywhere');
      return null;
    } catch (e) {
      debugPrint('Failed to get secret [$key]: $e');
      return null;
    }
  }
}
