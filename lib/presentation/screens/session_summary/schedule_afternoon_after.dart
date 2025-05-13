import 'package:flutter/material.dart';
import 'package:saferyes/service/afternoon_after_service.dart';

/// Helper class to schedule the Afternoon After check-in notification
/// Call this when a consent session ends, typically from the session summary screen
import 'package:saferyes/service/notification_service.dart';

class AfternoonAfterScheduler {
  /// Schedule the Afternoon After check-in
  /// This should be called when a consent session ends
  static Future<void> scheduleCheckIn({
    required BuildContext context,
    required String consentSessionId,
    required DateTime eventEndTime,
    required int finalEventGrade,
  }) async {
    try {
      // Use the simpler AfternoonAfterService instead of notifications
      final afternoonAfterService = AfternoonAfterService();
      
      // Schedule the check-in
      await afternoonAfterService.scheduleCheckIn(
        consentSessionId: consentSessionId,
        eventEndTime: eventEndTime,
        finalEventGrade: finalEventGrade,
      );
      
      // Schedule the local notification for the check-in
      await NotificationService().scheduleAfternoonAfterNotification(
        consentSessionId: consentSessionId,
        eventEndTime: eventEndTime,
        finalEventGrade: finalEventGrade,
      );

      // Show a snackbar to inform the user
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Consent check-in scheduled for tomorrow'),
          duration: Duration(seconds: 3),
        ),
      );
      
      debugPrint('Afternoon After check-in scheduled for ${eventEndTime.add(const Duration(hours: 12))}');
    } catch (e) {
      debugPrint('Error scheduling Afternoon After check-in: $e');
    }
  }
}
