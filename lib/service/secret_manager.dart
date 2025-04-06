import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:saferyes/service/secure_config.dart';

class SecretManager {
  static const _channel = MethodChannel('com.saferyes.healthyconsent/secrets');

  static Future<String?> getSecret(String key) async {
    try {
      final secureValue = await SecureConfig.getSecret(key);
      if (secureValue != null) return secureValue;

      try {
        final platformValue = await _channel.invokeMethod<String>('getSecret', {'key': key});
        if (platformValue != null) {
          await SecureConfig.storeSecret(key, platformValue);
          return platformValue;
        }
      } catch (_) {
        // fallback handled below
      }

      // 🔁 Fallback: try from dotenv for dev mode
      final envValue = dotenv.env[key];
      if (envValue != null) {
        debugPrint("Secret [$key] loaded from .env");
        return envValue;
      }

      debugPrint("Secret for $key not found in any storage");
      return null;
    } catch (e) {
      debugPrint('Failed to get secret [$key]: $e');
      return null;
    }
  }
}