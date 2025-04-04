import 'package:flutter/services.dart';

class SecretManager {
  static const _channel = MethodChannel('com.healthyconsent/secrets');

  static Future<String?> getSecret(String key) async {
    try {
      final secret = await _channel.invokeMethod<String>('getSecret', {'key': key});
      return secret;
    } catch (e) {
      print('Failed to get secret [$key]: $e');
      return null;
    }
  }
}
