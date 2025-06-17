// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/services.dart';

class MulticastLockManager {
  static const _channel = MethodChannel('multicast_lock');

  static Future<void> acquire() async {
    try {
      await _channel.invokeMethod('acquire');
      // print('📶 Multicast lock acquired.');
    } catch (e) {
      // print('⚠️ Failed to acquire multicast lock: $e');
    }
  }

  static Future<void> release() async {
    try {
      await _channel.invokeMethod('release');
      // print('📶 Multicast lock released.');
    } catch (e) {
      // print('⚠️ Failed to release multicast lock: $e');
    }
  }
}
