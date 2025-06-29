// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/services.dart';

const _multicastLockChannel = MethodChannel('multicast_lock');

Future<void> acquireMulticastLock() async {
  try {
    await _multicastLockChannel.invokeMethod('acquire');
    // print('📶 Multicast lock acquired.');
  } catch (e) {
    // print('⚠️ Failed to acquire multicast lock: $e');
  }
}

Future<void> releaseMulticastLock() async {
  try {
    await _multicastLockChannel.invokeMethod('release');
    // print('📶 Multicast lock released.');
  } catch (e) {
    // print('⚠️ Failed to release multicast lock: $e');
  }
}
