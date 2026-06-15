// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// Project imports:
import 'package:safeword/main.dart' show navigatorKey;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  factory NotificationService() => _instance;

  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Ensures the service is initialized before use (lazy initialization)
  Future<void> _ensureInitialized() async {
    if (_isInitialized) {
      return;
    }
    await initialize();
  }

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    debugPrint('NotificationService: Initializing (lazy)...');

    // Initialize timezone
    tz_data.initializeTimeZones();

    // Initialize notification settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse:
          (final NotificationResponse response) async {
            // Handle notification tap
            debugPrint('Notification tapped with payload: ${response.payload}');
            if (response.payload != null) {
              // Parse the payload and navigate to the appropriate screen
              _handleNotificationTap(response.payload!);
            }
          },
    );

    _isInitialized = true;
    debugPrint('NotificationService: Initialized successfully.');
    // Note: iOS permissions are now requested in permissions_screen.dart
    // This initialization no longer auto-requests permissions
  }

  /// Request iOS notification permissions (called from permissions_screen.dart)
  Future<bool> requestIOSPermissions() async {
    await _ensureInitialized();
    final result = await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    return result ?? false;
  }

  void _handleNotificationTap(final String payload) {
    // Parse the payload
    final Map<String, dynamic> data = _parsePayload(payload);

    // Navigate to the afternoon after screen
    navigatorKey.currentState?.pushNamed('/afternoonAfter', arguments: data);
  }

  Map<String, dynamic> _parsePayload(final String payload) {
    // Parse the JSON payload
    // This is a simple implementation, you might want to use json.decode
    final parts = payload.split('|');
    final Map<String, dynamic> data = {};

    for (final part in parts) {
      final keyValue = part.split(':');
      if (keyValue.length == 2) {
        data[keyValue[0]] = keyValue[1];
      }
    }

    return data;
  }

  Future<void> scheduleAfternoonAfterNotification({
    required final String consentSessionId,
    required final DateTime eventEndTime,
    required final int finalEventScore,
  }) async {
    await _ensureInitialized();
    try {
      /*
      await _flutterLocalNotificationsPlugin.show(
        0,
        'Test Immediate Notification',
        'If you see this, notifications are working!',
        NotificationDetails(
          android: AndroidNotificationDetails(
            'test_channel',
            'Test Channel',
            channelDescription: 'Channel for testing',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
      */

      // Schedule notification for 12 hours after event end (1 minute for testing)
      final notificationTime = eventEndTime.add(const Duration(seconds: 12));

      // Create a basic notification without BigPictureStyle to avoid the conflict
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'afternoon_after_channel',
            'Afternoon After Notifications',
            channelDescription:
                'Notifications for consent check-ins after events',
            importance: Importance.high,
            priority: Priority.high,
            // Avoid using styles that might cause conflicts
            styleInformation: DefaultStyleInformation(true, true),
          );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Create a payload with the necessary data
      final String payload =
          'consentSessionId:$consentSessionId|eventEndTime:${eventEndTime.toIso8601String()}|finalEventScore:$finalEventScore';

      // Schedule the notification
      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id: consentSessionId
            .hashCode, // Use a unique ID based on the session ID
        title: 'Consent Check-In Reminder',
        body: 'Please complete your consent check-in within the next 12 hours.',
        scheduledDate: tz.TZDateTime.from(notificationTime, tz.local),
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );

      debugPrint(
        'Scheduled afternoon after notification for $notificationTime',
      );

      // Also schedule a reminder notification at 22 hours after event end (2 hours before deadline)
      // For testing, schedule it 2 minutes after the first notification
      final reminderTime = eventEndTime.add(const Duration(seconds: 90));

      await _flutterLocalNotificationsPlugin.zonedSchedule(
        id: '${consentSessionId}reminder'
            .hashCode, // Different ID for the reminder
        title: 'Consent Check-In Due Soon',
        body:
            'Your consent check-in is due in 2 hours. Please complete it now.',
        scheduledDate: tz.TZDateTime.from(reminderTime, tz.local),
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: payload,
      );

      debugPrint('Scheduled reminder notification for $reminderTime');
    } catch (e) {
      debugPrint('Error scheduling notification: $e');
      // If notification scheduling fails, we'll show a dialog instead
      // This is a fallback mechanism
    }
  }

  Future<void> cancelNotification(final int id) async {
    await _ensureInitialized();
    await _flutterLocalNotificationsPlugin.cancel(id: id);
  }

  Future<void> cancelAllNotifications() async {
    await _ensureInitialized();
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  /// Show an immediate notification
  Future<void> showNotification({
    required final String title,
    required final String body,
    final String? payload,
    final int? id,
  }) async {
    await _ensureInitialized();
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'general_channel',
          'General Notifications',
          channelDescription: 'General app notifications',
          importance: Importance.high,
          priority: Priority.high,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      id: id ?? DateTime.now().millisecondsSinceEpoch % 100000,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
      payload: payload,
    );
  }
}
