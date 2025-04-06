import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:saferyes/service/secure_config.dart';

class SecretManager {
  static const _channel = MethodChannel('com.saferyes.healthyconsent/secrets');

  static Future<String?> getSecret(String key) async {
    try {
      // First try to get from secure storage
      final secureValue = await SecureConfig.getSecret(key);
      if (secureValue != null) {
        return secureValue;
      }

      // If not in secure storage, try platform-specific implementation
      final platformValue = await _channel.invokeMethod<String>('getSecret', {'key': key});
      if (platformValue != null) {
        // Store in secure storage for future use
        await SecureConfig.storeSecret(key, platformValue);
        return platformValue;
      }
      
      debugPrint("Secret for $key not found in any storage");
      return null;
    } catch (e) {
      debugPrint('Failed to get secret [$key]: $e');
      return null;
    }
  }

  static Future<void> storeSecret(String key, String value) async {
    try {
      // Store in secure storage
      await SecureConfig.storeSecret(key, value);
      
      // Also store in platform-specific storage if available
      await _channel.invokeMethod('storeSecret', {
        'key': key,
        'value': value,
      });
    } catch (e) {
      debugPrint('Failed to store secret [$key]: $e');
    }
  }

  static Future<void> clearSecrets() async {
    try {
      await SecureConfig.clearAllSecrets();
      await _channel.invokeMethod('clearSecrets', null);
    } catch (e) {
      debugPrint('Failed to clear secrets: $e');
    }
  }
}
