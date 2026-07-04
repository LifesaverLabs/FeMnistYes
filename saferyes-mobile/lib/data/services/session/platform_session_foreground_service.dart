// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/session/session_foreground_service.dart';

/// Real [SessionForegroundService] for device builds.
///
/// - **start/stop**: holds a wakelock and, over a platform channel, runs the
///   Android foreground **microphone** service (keeps mic capture alive when
///   backgrounded) / activates the iOS background audio session.
/// - **alert**: when the app is NOT in the foreground, shows a max-priority
///   notification. On Android it carries a **full-screen intent**, so the OS
///   launches Safer Yes over the lock screen and the in-app red/yellow reaction
///   runs; on iOS it is **time-sensitive** (iOS does not permit an app to
///   foreground itself — the closest is a notification that breaks through
///   Focus, which the user taps to open the app).
///
/// Every platform call is wrapped so a missing channel / plugin degrades to a
/// no-op rather than crashing a live session.
class PlatformSessionForegroundService implements SessionForegroundService {
  PlatformSessionForegroundService({
    final FlutterLocalNotificationsPlugin? notifications,
    final WidgetsBinding? binding,
  }) : _notifications = notifications ?? FlutterLocalNotificationsPlugin(),
       _binding = binding ?? WidgetsBinding.instance;

  static const MethodChannel _channel =
      MethodChannel('app.saferyes/session_service');
  static const String _androidChannelId = 'saferyes_safeword_alerts';
  static const int _alertNotificationId = 7001;

  final FlutterLocalNotificationsPlugin _notifications;
  final WidgetsBinding _binding;
  bool _notificationsReady = false;

  @override
  Future<void> start() async {
    await _guard(() => WakelockPlus.enable());
    await _invoke('start');
  }

  @override
  Future<void> stop() async {
    await _invoke('stop');
    await _guard(() => WakelockPlus.disable());
  }

  @override
  Future<void> alert(final SafewordKind kind) async {
    if (kind == SafewordKind.green) {
      return;
    }
    // The in-app flash already handles a safeword the user is looking at; only
    // interrupt when Safer Yes isn't in front.
    if (_binding.lifecycleState == AppLifecycleState.resumed) {
      return;
    }
    await _ensureNotifications();
    final bool red = kind == SafewordKind.red;
    await _guard(
      () => _notifications.show(
        id: _alertNotificationId,
        title: red ? 'Red — everything stops' : 'Yellow — time to pause',
        body: 'Tap to open Safer Yes',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannelId,
            'Safeword alerts',
            channelDescription:
                'Brings Safer Yes to the front when a safeword is heard.',
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.alarm,
            fullScreenIntent: true,
            autoCancel: true,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
            presentBanner: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        ),
      ),
    );
  }

  Future<void> _ensureNotifications() async {
    if (_notificationsReady) {
      return;
    }
    await _guard(
      () => _notifications.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: true,
            requestSoundPermission: true,
          ),
        ),
      ),
    );
    _notificationsReady = true;
  }

  Future<void> _invoke(final String method) async {
    try {
      await _channel.invokeMethod<void>(method);
    } on PlatformException {
      // Channel present but the call failed — keep the session running.
    } on MissingPluginException {
      // No native side (e.g. an unsupported platform) — degrade to no-op.
    }
  }

  Future<void> _guard(final Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      // Never let a notification / wakelock failure break a live session.
    }
  }
}
