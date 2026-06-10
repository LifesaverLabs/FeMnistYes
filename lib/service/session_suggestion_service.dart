// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Project imports:
import 'package:safeword/models/proceptivity.dart';
import 'package:safeword/service/notification_service.dart';
import 'package:safeword/service/proceptivity_repository.dart';
import 'package:safeword/service/proceptivity_service.dart';
import 'package:safeword/service/proximity_estimator.dart';
import 'package:safeword/service/proximity_service.dart';

/// A session suggestion ready to show (PRD FR-3.1–FR-3.3).
class SessionSuggestion {
  const SessionSuggestion({
    required this.together,
    required this.bothDarkGreen,
  });

  /// Both apps alive and the phones sense each other close by.
  final bool together;

  /// Both partners are Dark Green — the warmest copy.
  final bool bothDarkGreen;

  String get title => together
      ? "You're together right now"
      : bothDarkGreen
      ? "You're both feeling Dark Green"
      : "You're both feeling Green";

  String get body => bothDarkGreen
      ? 'The interest is mutual and strong — start a consent session '
            'together?'
      : 'Sounds like you might both be open to it — start a consent '
            'session together?';
}

/// Decides when to suggest starting a consent session: both partners in a
/// Green band, at most once per [rateLimit], never during an active
/// session. The BLE proximity feed *enhances* the suggestion ("you're
/// together right now") but never gates it — statuses arrive via BLE or
/// the cloud relay, so this works with one app open (and via push wake-ups
/// with none).
class SessionSuggestionService {
  SessionSuggestionService({
    required final ProceptivityService proceptivity,
    required final ProceptivityRepository repository,
    final ValueListenable<ProximitySnapshot>? proximitySnapshot,
    final Future<bool> Function()? isSessionActive,
    final Future<void> Function(SessionSuggestion suggestion)? notify,
    final DateTime Function()? clock,
    this.rateLimit = const Duration(hours: 6),
  }) : _proceptivity = proceptivity,
       _repository = repository,
       _proximitySnapshot = proximitySnapshot,
       _isSessionActive = isSessionActive ?? (() async => false),
       _notify = notify ?? _defaultNotify,
       _clock = clock ?? DateTime.now;

  /// App-wide instance, created during startup; null during onboarding
  /// and in widget tests.
  static SessionSuggestionService? appInstance;

  final ProceptivityService _proceptivity;
  final ProceptivityRepository _repository;
  final ValueListenable<ProximitySnapshot>? _proximitySnapshot;
  final Future<bool> Function() _isSessionActive;
  final Future<void> Function(SessionSuggestion) _notify;
  final DateTime Function() _clock;
  final Duration rateLimit;

  final ValueNotifier<SessionSuggestion?> _current =
      ValueNotifier<SessionSuggestion?>(null);

  int? _partnerId;
  bool _evaluating = false;

  /// The suggestion to render in-app right now (dismissible), if any.
  ValueListenable<SessionSuggestion?> get current => _current;

  /// Subscribes to status and proximity changes for [partnerId].
  Future<void> start({required final int partnerId}) async {
    _partnerId = partnerId;
    _proceptivity.myStatus.addListener(_onInputChanged);
    _proceptivity.partnerStatus.addListener(_onInputChanged);
    _proximitySnapshot?.addListener(_onInputChanged);
    await evaluate();
  }

  Future<void> dispose() async {
    _proceptivity.myStatus.removeListener(_onInputChanged);
    _proceptivity.partnerStatus.removeListener(_onInputChanged);
    _proximitySnapshot?.removeListener(_onInputChanged);
    _current.dispose();
  }

  /// Hides the in-app card (the rate limiter already recorded the show).
  void dismiss() {
    _current.value = null;
  }

  void _onInputChanged() => unawaited(evaluate());

  /// Runs the trigger matrix; also invoked by the push wake-up path.
  Future<void> evaluate() async {
    final partnerId = _partnerId;
    if (partnerId == null || _evaluating) {
      return;
    }
    _evaluating = true;
    try {
      final mine = _proceptivity.myStatus.value;
      final theirs = _proceptivity.partnerStatus.value;
      if (!mine.isGreen || theirs == null || !theirs.isGreen) {
        _current.value = null;
        return;
      }
      if (await _isSessionActive()) {
        return; // Never interrupt a running session.
      }
      final state = await _repository.state(partnerId: partnerId);
      final last = state.lastSuggestionAt;
      if (last != null && _clock().difference(last) < rateLimit) {
        return;
      }

      final snapshot = _proximitySnapshot?.value;
      final together =
          snapshot != null &&
          snapshot.connected &&
          (snapshot.zone == ProximityZone.touching ||
              snapshot.zone == ProximityZone.sameRoom);
      final suggestion = SessionSuggestion(
        together: together,
        bothDarkGreen:
            mine == ProceptivityStatus.darkGreen &&
            theirs == ProceptivityStatus.darkGreen,
      );

      await _repository.recordSuggestionShown(partnerId: partnerId);
      _current.value = suggestion;
      await _notify(suggestion);
    } finally {
      _evaluating = false;
    }
  }

  static Future<void> _defaultNotify(final SessionSuggestion suggestion) async {
    try {
      await NotificationService().showNotification(
        id: 306,
        title: suggestion.title,
        body: suggestion.body,
        payload: '/consentHome',
      );
    } catch (e) {
      debugPrint('Session suggestion notification failed: $e');
    }
  }
}
