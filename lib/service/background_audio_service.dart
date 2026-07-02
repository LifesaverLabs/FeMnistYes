// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:record/record.dart';
import 'package:safeword/service/notification_service.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

/// Service for managing background audio processing and wake word detection
///
/// This service handles:
/// - Continuous audio recording while app is in background
/// - Wake word detection via SherpaOnnxService
/// - Platform-specific background audio session management
/// - Foreground app launching when safeword detected
///
/// Platform Implementation:
/// - iOS: Uses background audio mode with AVAudioSession
/// - Android: Uses Foreground Service with persistent notification
///   (Note: "Foreground Service" is Android terminology for high-priority
///   background services that show a notification to prevent being killed)
class BackgroundAudioService {
  factory BackgroundAudioService() => _instance;

  BackgroundAudioService._internal();

  static final BackgroundAudioService _instance =
      BackgroundAudioService._internal();

  static const MethodChannel _channel = MethodChannel(
    'com.healthyconsent.safeword/background_audio',
  );

  final SherpaOnnxService _sherpaService = SherpaOnnxService();
  // Lazy: constructing an AudioRecorder eagerly hits the native record
  // channel, which isn't available in unit tests (and isn't needed until
  // listening actually starts).
  late final AudioRecorder _audioRecorder = AudioRecorder();
  final NotificationService _notificationService = NotificationService();

  StreamSubscription<Uint8List>? _audioStreamSubscription;
  StreamSubscription<PhraseDetection>? _phraseSubscription;

  bool _isRunning = false;
  bool _isBackgrounded = false;

  static const int _sampleRate = 16000;

  bool get isRunning => _isRunning;
  bool get isBackgrounded => _isBackgrounded;

  /// Initialize the background audio service
  Future<void> initialize() async {
    debugPrint('[BackgroundAudio] Initializing service');

    // Setup platform-specific background audio capabilities
    if (Platform.isIOS) {
      await _setupIOSBackgroundAudio();
    } else if (Platform.isAndroid) {
      await _setupAndroidForegroundService();
    }

    // Initialize Sherpa service if not already initialized
    if (!_sherpaService.isInitialized) {
      await _sherpaService.initialize();
    }

    debugPrint('[BackgroundAudio] Service initialized');
  }

  /// Setup iOS background audio session
  ///
  /// Configures AVAudioSession to allow audio recording in background mode.
  /// Requires 'audio' background mode in Info.plist
  Future<void> _setupIOSBackgroundAudio() async {
    try {
      await _channel.invokeMethod('setupIOSBackgroundAudio');
      debugPrint('[BackgroundAudio] iOS background audio configured');
    } catch (e) {
      debugPrint('[BackgroundAudio] Error setting up iOS background audio: $e');
    }
  }

  /// Setup Android foreground service
  ///
  /// Note: On Android, a "Foreground Service" is the proper way to run background
  /// processing. It shows a persistent notification and runs with high priority
  /// to prevent the system from killing it. The "foreground" name refers to the
  /// service being visible to the user via notification, not the app being in foreground.
  Future<void> _setupAndroidForegroundService() async {
    try {
      await _channel.invokeMethod('setupAndroidForegroundService', {
        'title': 'Safeword Listening',
        'message': 'Monitoring for safewords in background',
      });
      debugPrint('[BackgroundAudio] Android foreground service configured');
    } catch (e) {
      debugPrint(
        '[BackgroundAudio] Error setting up Android foreground service: $e',
      );
    }
  }

  /// Start background audio processing
  Future<void> startBackgroundListening({
    required final String sessionId,
  }) async {
    if (_isRunning) {
      debugPrint('[BackgroundAudio] Already running');
      return;
    }

    debugPrint(
      '[BackgroundAudio] Starting background listening for session: $sessionId',
    );
    _isRunning = true;

    try {
      // Check microphone permission
      if (!await _audioRecorder.hasPermission()) {
        debugPrint('[BackgroundAudio] No microphone permission');
        throw Exception('Microphone permission required');
      }

      // Start Sherpa listening
      await _sherpaService.startListening();

      // Subscribe to phrase detections
      _phraseSubscription = _sherpaService.detectionStream.listen(
        _onPhraseDetected,
      );

      // Start audio recording
      const recordConfig = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: _sampleRate,
        numChannels: 1,
      );

      final stream = await _audioRecorder.startStream(recordConfig);

      // Process audio stream
      _audioStreamSubscription = stream.listen((final data) {
        if (_isRunning) {
          _sherpaService.processAudioBuffer(data, _sampleRate);
        }
      });

      // Start Android foreground service (shows notification)
      if (Platform.isAndroid) {
        await _channel.invokeMethod('startForegroundService');
      }

      debugPrint('[BackgroundAudio] Background listening started');
    } catch (e) {
      debugPrint('[BackgroundAudio] Error starting background listening: $e');
      _isRunning = false;
      await stopBackgroundListening();
      rethrow;
    }
  }

  /// Stop background audio processing
  Future<void> stopBackgroundListening() async {
    if (!_isRunning) {
      return;
    }

    debugPrint('[BackgroundAudio] Stopping background listening');
    _isRunning = false;

    try {
      // Cancel subscriptions
      await _audioStreamSubscription?.cancel();
      await _phraseSubscription?.cancel();
      _audioStreamSubscription = null;
      _phraseSubscription = null;

      // Stop audio recording
      await _audioRecorder.stop();

      // Stop Sherpa service
      await _sherpaService.stopListening();

      // Stop Android foreground service (removes notification)
      if (Platform.isAndroid) {
        await _channel.invokeMethod('stopForegroundService');
      }

      debugPrint('[BackgroundAudio] Background listening stopped');
    } catch (e) {
      debugPrint('[BackgroundAudio] Error stopping background listening: $e');
    }
  }

  /// Handle app going to background
  ///
  /// Called when app lifecycle changes to paused/inactive.
  /// Audio processing continues but notification is updated.
  Future<void> onAppBackgrounded() async {
    // The app is backgrounded whether or not we're listening — track the
    // flag unconditionally; only the notification update needs a running
    // foreground service to talk to.
    debugPrint('[BackgroundAudio] App backgrounded, maintaining audio session');
    _isBackgrounded = true;

    if (_isRunning && Platform.isAndroid) {
      await _channel.invokeMethod('updateNotification', {
        'title': 'Safeword Active',
        'message': 'Listening for safewords in background - Tap to return',
      });
    }
  }

  /// Handle app returning to foreground
  ///
  /// Called when app lifecycle changes to resumed.
  Future<void> onAppForegrounded() async {
    debugPrint('[BackgroundAudio] App foregrounded');
    _isBackgrounded = false;

    // Update Android notification
    if (Platform.isAndroid && _isRunning) {
      await _channel.invokeMethod('updateNotification', {
        'title': 'Safeword Listening',
        'message': 'Monitoring for safewords',
      });
    }
  }

  /// Handle phrase detection
  ///
  /// When a safeword is detected while app is backgrounded,
  /// brings the app to foreground automatically.
  void _onPhraseDetected(final PhraseDetection detection) {
    debugPrint('[BackgroundAudio] Phrase detected: ${detection.phrase}');

    // If app is backgrounded, bring it to foreground
    if (_isBackgrounded) {
      _bringAppToForeground();
    }

    // Trigger emergency/safeword handling
    // This will be handled by the listening screen's subscription
  }

  /// Bring app to foreground when safeword detected
  ///
  /// iOS: Shows notification (user must tap to return to app)
  /// Android: Programmatically brings app to foreground
  Future<void> _bringAppToForeground() async {
    try {
      debugPrint('[BackgroundAudio] Bringing app to foreground');

      if (Platform.isIOS) {
        // iOS limitation: Cannot programmatically bring app to foreground
        // Show notification instead - user must tap to return
        await _notificationService.showNotification(
          title: '⚠️ Safeword Detected!',
          body: 'Tap to return to Safeword app',
          payload: 'safeword_detected',
        );
        debugPrint(
          '[BackgroundAudio] iOS notification shown - user must tap to return',
        );
      } else {
        // Android can programmatically bring app to foreground
        await _channel.invokeMethod('bringToForeground');
        debugPrint('[BackgroundAudio] Android app brought to foreground');
      }
    } catch (e) {
      debugPrint('[BackgroundAudio] Error bringing app to foreground: $e');
    }
  }

  /// Dispose and cleanup
  Future<void> dispose() async {
    await stopBackgroundListening();
  }
}
