// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/service/afternoon_after_service.dart';

/// Helper class to schedule the Afternoon After check-in notification
/// Call this when a consent session ends, typically from the session summary screen
import 'package:steadyyes/service/notification_service.dart';

class AfternoonAfterScheduler {
  /// Schedule the Afternoon After check-in.
  /// Returns true if scheduling was successful, false otherwise.
  /// This should be called when a consent session ends.
  static Future<bool> scheduleCheckIn({
    required final String consentSessionId,
    required final DateTime eventEndTime,
    required final int finalEventScore,
  }) async {
    try {
      // Use the simpler AfternoonAfterService instead of notifications
      final afternoonAfterService = AfternoonAfterService();

      // Schedule the check-in
      await afternoonAfterService.scheduleCheckIn(
        consentSessionId: consentSessionId,
        eventEndTime: eventEndTime,
        finalEventScore: finalEventScore,
      );

      // Schedule the local notification for the check-in
      await NotificationService().scheduleAfternoonAfterNotification(
        consentSessionId: consentSessionId,
        eventEndTime: eventEndTime,
        finalEventScore: finalEventScore,
      );

      debugPrint(
        'Afternoon After check-in scheduled for ${eventEndTime.add(const Duration(hours: 12))}',
      );
      return true; // Indicate success
    } catch (e) {
      debugPrint('Error scheduling Afternoon After check-in: $e');
      return false; // Indicate failure
    }
  }
}
