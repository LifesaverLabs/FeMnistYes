// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:safeword/service/background_audio_service.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

/// A global service that listens for wake word detections across the entire app
/// and navigates to the listening screen when a safeword is detected.
///
/// This service ensures that safewords are recognized and acted upon regardless
/// of which screen the user is currently on, except for screens that handle
/// wake words directly (ListeningScreenHome, OnboardingSpeakerRegistrationScreen,
/// SafewordRefresherScreen).
class GlobalWakeWordService {
  factory GlobalWakeWordService() => _instance;
  GlobalWakeWordService._internal();

  static final GlobalWakeWordService _instance =
      GlobalWakeWordService._internal();

  /// The global navigator key used for navigation
  GlobalKey<NavigatorState>? _navigatorKey;

  /// Subscription to the Sherpa detection stream
  StreamSubscription<PhraseDetection>? _detectionSubscription;

  /// Background audio service for actual microphone recording (lazy-loaded)
  BackgroundAudioService? _backgroundAudioService;

  /// Whether the service is currently active
  bool _isActive = false;

  /// Current route name for exclusion checking
  String? _currentRouteName;

  /// Routes that should NOT trigger navigation on wake word detection
  /// because they handle wake words directly
  static const Set<String> _excludedRoutes = {
    '/listening',
    '/onboardingSpeakerRegistration',
    '/safewordRefresher',
  };

  /// Routes identified by their class names (for screens without named routes)
  static const Set<String> _excludedScreenClasses = {
    'ListeningScreenHome',
    'OnboardingSpeakerRegistrationScreen',
    'SafewordRefresherScreen',
  };

  /// Callback to get the current screen's class name
  /// This is set by the route observer
  String Function()? _getCurrentScreenName;

  /// Whether the service is active
  bool get isActive => _isActive;

  /// Initialize the global wake word service
  ///
  /// [navigatorKey] - The global navigator key for navigation
  /// [getCurrentScreenName] - Optional callback to get current screen class name
  void initialize({
    required final GlobalKey<NavigatorState> navigatorKey,
    final String Function()? getCurrentScreenName,
  }) {
    _navigatorKey = navigatorKey;
    _getCurrentScreenName = getCurrentScreenName;
    debugPrint('[GlobalWakeWordService] Initialized with navigator key');
  }

  /// Start listening for wake word detections
  Future<void> startListening() async {
    if (_isActive) {
      debugPrint('[GlobalWakeWordService] Already listening');
      return;
    }

    if (_navigatorKey == null) {
      debugPrint(
        '[GlobalWakeWordService] Cannot start - navigator key not set',
      );
      return;
    }

    final sherpaService = SherpaOnnxService();

    // Check if Sherpa service is enabled and initialized
    if (!sherpaService.isEnabled) {
      debugPrint(
        '[GlobalWakeWordService] Cannot start - Sherpa service is disabled',
      );
      return;
    }

    // Ensure Sherpa is initialized
    if (!sherpaService.isInitialized) {
      debugPrint('[GlobalWakeWordService] Initializing Sherpa service...');
      try {
        await sherpaService.initialize();
      } catch (e) {
        debugPrint(
          '[GlobalWakeWordService] Failed to initialize Sherpa service: $e',
        );
        return;
      }
    }

    // Subscribe to the detection stream for navigation handling
    _detectionSubscription = sherpaService.detectionStream.listen(
      _onPhraseDetected,
      onError: (final Object error) {
        debugPrint('[GlobalWakeWordService] Detection stream error: $error');
      },
    );

    // Start actual audio recording via BackgroundAudioService
    // This is what captures audio from the microphone and feeds it to Sherpa
    try {
      debugPrint('[GlobalWakeWordService] Starting background audio...');
      // Lazy-load BackgroundAudioService to avoid platform channel issues in tests
      _backgroundAudioService ??= BackgroundAudioService();
      await _backgroundAudioService!.initialize();
      await _backgroundAudioService!.startBackgroundListening(
        sessionId: 'global_wake_word_listening',
      );
      debugPrint('[GlobalWakeWordService] Background audio started');
    } catch (e) {
      debugPrint(
        '[GlobalWakeWordService] Failed to start background audio: $e',
      );
      // Cancel the detection subscription since we couldn't start audio
      await _detectionSubscription?.cancel();
      _detectionSubscription = null;
      return;
    }

    _isActive = true;
    debugPrint('[GlobalWakeWordService] Started listening for wake words');
  }

  /// Stop listening for wake word detections
  Future<void> stopListening() async {
    if (!_isActive) {
      return;
    }

    debugPrint('[GlobalWakeWordService] Stopping listening...');

    // Cancel detection subscription
    await _detectionSubscription?.cancel();
    _detectionSubscription = null;

    // Stop background audio recording
    await _backgroundAudioService?.stopBackgroundListening();

    _isActive = false;
    debugPrint('[GlobalWakeWordService] Stopped listening');
  }

  /// Update the current route name (called by route observer)
  void updateCurrentRoute(final String? routeName) {
    _currentRouteName = routeName;
    debugPrint('[GlobalWakeWordService] Current route: $routeName');
  }

  /// Check if the current screen should handle wake words directly
  bool _shouldExcludeCurrentScreen() {
    // Check by route name
    if (_currentRouteName != null &&
        _excludedRoutes.contains(_currentRouteName)) {
      debugPrint(
        '[GlobalWakeWordService] Excluded by route name: $_currentRouteName',
      );
      return true;
    }

    // Check by screen class name if callback is available
    if (_getCurrentScreenName != null) {
      final screenName = _getCurrentScreenName!();
      if (_excludedScreenClasses.contains(screenName)) {
        debugPrint(
          '[GlobalWakeWordService] Excluded by screen class: $screenName',
        );
        return true;
      }
    }

    return false;
  }

  /// Handle a detected phrase/wake word
  void _onPhraseDetected(final PhraseDetection detection) {
    debugPrint(
      '[GlobalWakeWordService] Phrase detected: "${detection.phrase}" '
      '(action: ${detection.action})',
    );

    // Check if we should ignore this detection on the current screen
    if (_shouldExcludeCurrentScreen()) {
      debugPrint(
        '[GlobalWakeWordService] Ignoring detection on excluded screen',
      );
      return;
    }

    // All actions from assets/phrases/default_phrases.json that should trigger navigation
    final validSafewordActions = {
      // Safety/emergency actions
      'emergency_stop', // red light, stop stop, no no, drop and roll
      'trial_emergency_stop', // break
      'stop', // stop
      'distress_alert', // you're hurting me
      'harassment_alert', // harass, harassment, harassing
      'warning_alert', // red flag
      'pause_request', // timeout
      'pause_warning', // yellow light
      // Consent/activity actions
      'start_activity', // game on
      'super_enthusiastic_consent', // yes yes yes
      'intensity_increase', // harder
      'enthusiastic_consent', // yes yes
      'continue_safe', // green light
      // Recording actions
      'start_recording', // start recording
      'stop_recording', // stop recording
      // Test mode
      'test_mode', // just testing
      // Legacy action names for backwards compatibility
      'escalate',
      'deescalate',
      'pause',
      'resume',
      'emergency',
    };

    if (!validSafewordActions.contains(detection.action.toLowerCase())) {
      debugPrint(
        '[GlobalWakeWordService] Ignoring unknown action: ${detection.action}',
      );
      return;
    }

    // Navigate to the listening screen with the detected safeword info
    _navigateToListeningScreen(detection);
  }

  /// Navigate to the listening screen with the detected safeword
  void _navigateToListeningScreen(final PhraseDetection detection) {
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      debugPrint('[GlobalWakeWordService] Navigator state is null');
      return;
    }

    debugPrint(
      '[GlobalWakeWordService] Navigating to listening screen with '
      'safeword: ${detection.phrase}',
    );

    // Navigate to listening screen and pass the detected safeword info
    // Using pushReplacementNamed to replace the current screen
    navigator.pushReplacementNamed(
      '/listening',
      arguments: {
        'consentMode': 'Fast Bystander',
        'practiceMode': false,
        'initialSafeword': detection.phrase,
        'initialSafewordAction': detection.action,
        'triggeredByGlobalDetection': true,
      },
    );
  }

  /// Dispose of the service
  Future<void> dispose() async {
    await stopListening();
    _navigatorKey = null;
    _getCurrentScreenName = null;
    debugPrint('[GlobalWakeWordService] Disposed');
  }
}

/// A NavigatorObserver that tracks the current route for the GlobalWakeWordService
class GlobalWakeWordRouteObserver extends NavigatorObserver {
  @override
  void didPush(
    final Route<dynamic> route,
    final Route<dynamic>? previousRoute,
  ) {
    super.didPush(route, previousRoute);
    _updateRoute(route);
  }

  @override
  void didPop(final Route<dynamic> route, final Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute != null) {
      _updateRoute(previousRoute);
    }
  }

  @override
  void didReplace({
    final Route<dynamic>? newRoute,
    final Route<dynamic>? oldRoute,
  }) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute != null) {
      _updateRoute(newRoute);
    }
  }

  void _updateRoute(final Route<dynamic> route) {
    final routeName = route.settings.name;
    GlobalWakeWordService().updateCurrentRoute(routeName);
  }
}
