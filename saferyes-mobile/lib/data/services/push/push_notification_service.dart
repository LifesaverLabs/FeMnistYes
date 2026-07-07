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
/// single relay write fans out to both phones. Because a topic can't exclude the
/// publisher, BOTH members receive the wake, including the author. So we do NOT
/// show a notification on raw foreground receipt (that would notify the author
/// of their own action). Instead:
///   • Foreground: the couple-sync inbound path calls [showPartnerUpdate] only
///     when a *verified partner frame* is decoded — the author's own frames
///     never come back through inbound, so the author is never notified.
///   • Background/terminated: the app isn't running to decode, so the top-level
///     [firebaseMessagingBackgroundHandler] shows the generic wake. The backgrounded
///     recipient is the partner (the author is in the foreground when they act).
abstract interface class PushNotificationService {
  /// Ask the OS for notification permission and initialise messaging. Returns
  /// this device's FCM token, or `null` when unavailable / denied.
  Future<String?> initialize();

  /// Subscribe to the couple's wake topic so this phone receives relays.
  Future<void> subscribeToCouple(final String linkId);

  /// Stop receiving the couple's relays (on unlink / sign-out).
  Future<void> unsubscribeFromCouple(final String linkId);

  /// Surface the generic wake notification for a genuine partner update. Called
  /// from the couple-sync inbound path (foreground), never on raw FCM receipt,
  /// so it never fires for the author's own relayed frame.
  Future<void> showPartnerUpdate();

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
  Future<void> showPartnerUpdate() async {}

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

  @override
  Future<String?> initialize() async {
    try {
      // Deliberately NO requestPermission() here: this runs at cold launch
      // (before runApp), where an out-of-the-blue OS dialog has no context
      // and — worse — burns Android 13+'s two-strike prompt budget before
      // the onboarding permissions step ever gets to ask properly. The
      // onboarding step owns the notification prompt; the FCM token doesn't
      // need the permission (alerts simply stay hidden until granted).
      //
      // Deliberately NO onMessage → show handler either: a foreground wake
      // reaches the author too, and showing it there would notify them of
      // their own action. The couple-sync inbound path calls
      // showPartnerUpdate() for real partner frames only; a backgrounded
      // partner is covered by the background handler.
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
  Future<void> showPartnerUpdate() => _showWakeNotification(_notifications);

  @override
  Future<void> dispose() async {}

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
