// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Real cross-distance push: wakes the partner's phone when a couple event is
/// relayed through the cloud (spec 06 §2, APP-316). The message itself is
/// content-free — it only names an event `type`; the actual (encrypted) data
/// arrives over the couple-sync relay and is shown once decrypted. This seam is
/// mockable so cubits/tests never touch Firebase.
///
/// Delivery topic is `pairing_<linkId>` — the couple's symmetric link id — so a
/// single relay write fans out to both phones (the writer ignores its own echo).
abstract interface class PushNotificationService {
  /// Ask the OS for notification permission and initialise messaging. Returns
  /// this device's FCM token, or `null` when unavailable / denied.
  Future<String?> initialize();

  /// Subscribe to the couple's wake topic so this phone receives relays.
  Future<void> subscribeToCouple(final String linkId);

  /// Stop receiving the couple's relays (on unlink / sign-out).
  Future<void> unsubscribeFromCouple(final String linkId);

  Future<void> dispose();
}

/// No-op default for demo / tests — never touches Firebase or the OS.
class NoopPushNotificationService implements PushNotificationService {
  const NoopPushNotificationService();

  @override
  Future<String?> initialize() async => null;

  @override
  Future<void> subscribeToCouple(final String linkId) async {}

  @override
  Future<void> unsubscribeFromCouple(final String linkId) async {}

  @override
  Future<void> dispose() async {}
}

/// The Android notification channel a relayed wake surfaces on.
const String kPushChannelId = 'saferyes_partner_updates';
const String _pushChannelName = 'Partner updates';
const String _pushChannelDescription =
    'Wakes Safer Yes when your partner shares an update while you are apart.';
const int _pushNotificationId = 7101;

/// The (deliberately generic, content-free) copy a relayed wake shows.
const String _pushTitle = 'Safer Yes';
const String _pushBody = 'Your partner shared an update — open to see it.';

/// Background isolate handler — MUST be a top-level / static function and is
/// registered from `main` before `runApp`. Shows the generic wake notification;
/// the app decrypts + renders the real content when next opened/synced.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
  final RemoteMessage message,
) async {
  await _showWakeNotification(FlutterLocalNotificationsPlugin());
}

Future<void> _showWakeNotification(
  final FlutterLocalNotificationsPlugin plugin,
) async {
  try {
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await plugin.show(
      id: _pushNotificationId,
      title: _pushTitle,
      body: _pushBody,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          kPushChannelId,
          _pushChannelName,
          channelDescription: _pushChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentBanner: true),
      ),
    );
  } on Object catch (e) {
    debugPrint('[Push] failed to show wake notification: $e');
  }
}

/// Real implementation over `firebase_messaging`. Device-only; requires the
/// Firebase project to have FCM enabled (+ an APNs key for iOS) — see
/// MANDATORY_INTEGRATION_SETUP. Firebase must already be initialised (main).
class FirebasePushNotificationService implements PushNotificationService {
  FirebasePushNotificationService({
    final FirebaseMessaging? messaging,
    final FlutterLocalNotificationsPlugin? notifications,
  }) : _messaging = messaging ?? FirebaseMessaging.instance,
       _notifications = notifications ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _notifications;
  StreamSubscription<RemoteMessage>? _foregroundSub;

  @override
  Future<String?> initialize() async {
    try {
      await _messaging.requestPermission();
      // A foreground message doesn't surface a notification on its own — show
      // the same generic wake the OS shows when backgrounded.
      _foregroundSub ??= FirebaseMessaging.onMessage.listen((final _) {
        unawaited(_showWakeNotification(_notifications));
      });
      return await _messaging.getToken();
    } on Object catch (e) {
      debugPrint('[Push] initialize failed: $e');
      return null;
    }
  }

  @override
  Future<void> subscribeToCouple(final String linkId) async {
    await _guard(() => _messaging.subscribeToTopic(_topic(linkId)));
  }

  @override
  Future<void> unsubscribeFromCouple(final String linkId) async {
    await _guard(() => _messaging.unsubscribeFromTopic(_topic(linkId)));
  }

  @override
  Future<void> dispose() async {
    await _foregroundSub?.cancel();
    _foregroundSub = null;
  }

  /// The couple's fan-out topic. FCM topic names allow `[a-zA-Z0-9-_.~%]`; the
  /// linkId is hex, so it is already safe.
  static String _topic(final String linkId) => 'pairing_$linkId';

  Future<void> _guard(final Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (e) {
      debugPrint('[Push] topic op failed: $e');
    }
  }
}
