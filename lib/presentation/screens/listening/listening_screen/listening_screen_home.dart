// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

// Flutter imports:
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

// Project imports:
import 'package:safeword/cubit/consent_session/consent_session_cubit.dart';
import 'package:safeword/cubit/consent_session/consent_session_state.dart';
import 'package:safeword/cubit/location/location_cubit.dart';
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/mode_stats.dart';
import 'package:safeword/presentation/screens/session_summary/session_summary_screen.dart';
import 'package:safeword/presentation/widgets/active_safewords_dialog.dart';
import 'package:safeword/presentation/widgets/adam_eve_avatars.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/letter_score_large.dart';
import 'package:safeword/presentation/widgets/recording_indicator.dart';
import 'package:safeword/service/background_audio_service.dart';
import 'package:safeword/service/multicast_lock_manager.dart';
import 'package:safeword/service/recording_compliance.dart';
import 'package:safeword/service/sherpa_fast_init.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';
import 'package:safeword/utilities/scores.dart';
import 'package:udp/udp.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:wiz/wiz.dart';

final Map<String, List<SafewordEvent>> wakewordEvents = {};

/// Data class to hold conflict recording information
class ConflictRecordingInfo {
  const ConflictRecordingInfo({
    required this.filePath,
    required this.humanReadableName,
  });
  final String filePath;
  final String humanReadableName;
}

void recordSafeword(
  final String safeword,
  final int score,
  final int scoreBefore,
  final DateTime safewordTime,
  final int startTime,
  final String sessionId,
) {
  final millis = safewordTime.millisecondsSinceEpoch - startTime;
  if (millis < 0) {
    debugPrint(
      '[WARN] SafewordEvent timepoint is negative: safeword=$safeword, millis=$millis, startTime=$startTime, eventTime=${safewordTime.toIso8601String()}, sessionId=$sessionId',
    );
    // Optionally, ignore or clamp to zero:
    // return;
  }
  final timepoint = Duration(milliseconds: millis < 0 ? 0 : millis);
  final event = SafewordEvent(
    safeword: safeword,
    timestamp: safewordTime,
    timepoint: timepoint,
    scoreBefore: scoreBefore,
    score: score,
    sessionId: sessionId,
  );
  debugPrint('[DEBUG] Creating SafewordEvent: $event');
  wakewordEvents.putIfAbsent(safeword, () => []);
  wakewordEvents[safeword]!.add(event);
}

class ListeningScreenHome extends StatelessWidget {
  const ListeningScreenHome({
    required this.consentMode,
    required this.practiceMode,
    super.key,
    this.silentMode = false,
    this.testStartTimeOffset,
    this.enableWizLights = true,
    this.initialSafeword,
    this.initialSafewordAction,
    this.triggeredByGlobalDetection = false,
    this.emergencyLatitude,
    this.emergencyLongitude,
    this.emergencyAddress,
    this.emergencyLabel,
    this.emergencyFloor,
    this.emergencyRoom,
    this.emergencyGateCode,
    this.emergencyAccuracyMeters,
    this.emergencyIsBedroom,
  });
  final String consentMode;
  final bool practiceMode;
  final bool silentMode;

  // For testing only - allows bypassing the 3-second delay
  @visibleForTesting
  final int? testStartTimeOffset;

  // For testing only - allows disabling Wiz light discovery
  @visibleForTesting
  final bool enableWizLights;

  // Initial safeword from global wake word detection (all optional)
  // When the app detects a safeword while on another screen, it navigates here
  // with the detected safeword so it can be processed immediately
  final String? initialSafeword;
  final String? initialSafewordAction;
  final bool triggeredByGlobalDetection;

  // Emergency location from deep link (all optional)
  final double? emergencyLatitude;
  final double? emergencyLongitude;
  final String? emergencyAddress;
  final String? emergencyLabel;
  final String? emergencyFloor;
  final String? emergencyRoom;
  final String? emergencyGateCode;
  final double? emergencyAccuracyMeters;
  final bool? emergencyIsBedroom;

  @override
  Widget build(final BuildContext context) => FutureBuilder<SafewordDatabase>(
    future: SafewordDatabase.instance,
    builder: (final context, final snapshot) {
      if (snapshot.hasError) {
        return BaseScaffold(
          title: '$consentMode Mode',
          canGoBack: false,
          body: Center(
            child: Text('Error loading database: ${snapshot.error}'),
          ),
        );
      }

      if (!snapshot.hasData) {
        return BaseScaffold(
          title: '$consentMode Mode',
          canGoBack: false,
          body: const Center(child: CircularProgressIndicator()),
        );
      }

      return BlocProvider(
        create: (final context) => ConsentSessionCubit(snapshot.data!),
        child: _ListeningScreenHomeContent(
          consentMode: consentMode,
          practiceMode: practiceMode,
          silentMode: silentMode,
          testStartTimeOffset: testStartTimeOffset,
          enableWizLights: enableWizLights,
          initialSafeword: initialSafeword,
          initialSafewordAction: initialSafewordAction,
          triggeredByGlobalDetection: triggeredByGlobalDetection,
          emergencyLatitude: emergencyLatitude,
          emergencyLongitude: emergencyLongitude,
          emergencyAddress: emergencyAddress,
          emergencyLabel: emergencyLabel,
          emergencyFloor: emergencyFloor,
          emergencyRoom: emergencyRoom,
          emergencyGateCode: emergencyGateCode,
          emergencyAccuracyMeters: emergencyAccuracyMeters,
          emergencyIsBedroom: emergencyIsBedroom,
        ),
      );
    },
  );
}

class _ListeningScreenHomeContent extends StatefulWidget {
  const _ListeningScreenHomeContent({
    required this.consentMode,
    required this.practiceMode,
    required this.silentMode,
    this.testStartTimeOffset,
    this.enableWizLights = true,
    this.initialSafeword,
    this.initialSafewordAction,
    this.triggeredByGlobalDetection = false,
    this.emergencyLatitude,
    this.emergencyLongitude,
    this.emergencyAddress,
    this.emergencyLabel,
    this.emergencyFloor,
    this.emergencyRoom,
    this.emergencyGateCode,
    this.emergencyAccuracyMeters,
    this.emergencyIsBedroom,
  });
  final String consentMode;
  final bool practiceMode;
  final bool silentMode;
  final int? testStartTimeOffset;
  final bool enableWizLights;

  // Initial safeword from global wake word detection
  final String? initialSafeword;
  final String? initialSafewordAction;
  final bool triggeredByGlobalDetection;

  // Emergency location parameters from deep link
  final double? emergencyLatitude;
  final double? emergencyLongitude;
  final String? emergencyAddress;
  final String? emergencyLabel;
  final String? emergencyFloor;
  final String? emergencyRoom;
  final String? emergencyGateCode;
  final double? emergencyAccuracyMeters;
  final bool? emergencyIsBedroom;

  @override
  State<_ListeningScreenHomeContent> createState() =>
      _ListeningScreenHomeContentState();
}

class _ListeningScreenHomeContentState
    extends State<_ListeningScreenHomeContent> {
  StreamSubscription<String>? _wakeWordSub;
  // --- Conflict Recording State ---
  final Map<String, bool> _isPlayingMap =
      {}; // Track playback state for each recording

  // Track last activation time for each wakeword
  final Map<String, int> _lastWakewordActivation = {};

  // Track if we've shown the Fast Bystander consent dialog
  bool _hasShownFastBystanderConsent = false;

  // Track recording consent status
  bool _userAgreedToRecording = false;
  bool _partnerAgreedToRecording = false;

  // Track TTS playback status
  bool _isTTSSpeaking = false;
  Timer? _ttsTimeoutTimer;

  late String safeword;
  late String message;
  late List<Color> _currentGradient;
  List<WizLight> wizLight = [];
  Timer? _timer;
  Timer? _yesYesDelayTimer; // Add this to track the delay timer
  late int startTime;
  int _elapsedMillis = 0;
  late int scoreBeforeLast;

  // Local state variables that need to be managed
  late bool practiceMode;
  late bool silentMode;
  late String consentMode;
  late int initialScore;
  late int score;
  late int sessionLow;
  late String _sessionId;
  bool _isConflictRecording = false;
  List<ConflictRecordingInfo> conflictRecordings = [];

  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final FlutterSoundPlayer _player = FlutterSoundPlayer();

  final Map<String, Color> safewordColors = {
    'Game on!': Colors.green,
    'Yes! Yes!!': Colors.green,
    //    'Nailing it!': Colors.green,
    'Green Light': Colors.green,
    'Timeout': Colors.yellow,
    'Yellow Light': Colors.yellow,
    'Red Light': Colors.red,
    'Stop': Colors.red,
    //    'UAG': Colors.red,
    'Red Flag': const Color(0xFFFF6347),
    'Drop and Roll!': const Color(0xFFFF6347),
    'Just Testing!': Colors.green,
    'Start Recording': Colors.red,
    'Stop Recording': Colors.green,
  };

  Set<String> activeWords = {}; // Words currently 'lit up'

  final _tts = FlutterTts();

  // Voice alternation tracking
  int _speakCallCount = 0;
  bool _isUsingFemaleVoice = false;

  /// Speaks the given utterance with voice alternation, returns false if silentMode is true
  Future<bool> speak(
    final String utterance, {
    final bool silentModeOverride = false,
    final String? forceVoiceGender,
  }) async {
    // Return immediately if in silent mode (unless overridden)
    if (silentMode && !silentModeOverride) {
      return false;
    }

    // Set TTS speaking flag to prevent wake word detection
    debugPrint(
      '[TTS] Setting speaking flag to true for: ${utterance.substring(0, utterance.length > 50 ? 50 : utterance.length)}...',
    );
    setState(() {
      _isTTSSpeaking = true;
    });

    // Cancel any existing timeout timer
    _ttsTimeoutTimer?.cancel();

    // Set a timeout to clear the speaking flag if completion handler doesn't fire
    // This prevents the app from getting stuck if TTS completion fails
    _ttsTimeoutTimer = Timer(const Duration(seconds: 5), () {
      if (mounted && _isTTSSpeaking) {
        debugPrint('[TTS] Timeout reached - clearing speaking flag');
        setState(() {
          _isTTSSpeaking = false;
        });
      }
    });

    bool tempVoiceUsed = false;
    final bool originalVoiceState = _isUsingFemaleVoice;

    // Handle forced voice gender
    if (forceVoiceGender != null &&
        (forceVoiceGender.toLowerCase() == 'female' ||
            forceVoiceGender.toLowerCase() == 'male')) {
      if (forceVoiceGender.toLowerCase() == 'female') {
        await _setVoice(true);
        tempVoiceUsed = true;
      } else if (forceVoiceGender.toLowerCase() == 'male') {
        await _setVoice(false);
        tempVoiceUsed = true;
      }
    } else {
      // Normal voice alternation logic (used when forceVoiceGender is null, empty, or invalid)
      _speakCallCount++;
      if (_speakCallCount.isOdd) {
        // Switch voice every two calls
        _isUsingFemaleVoice = !_isUsingFemaleVoice;
        await _setVoice(_isUsingFemaleVoice);
      }
    }

    // Speak the utterance
    await _tts.speak(utterance);

    // Restore original voice if we temporarily switched
    if (tempVoiceUsed) {
      await _setVoice(originalVoiceState);
    }

    return true;
  }

  /// Sets TTS voice to male or female with platform-appropriate voices
  Future<void> _setVoice(final bool useFemaleVoice) async {
    try {
      if (useFemaleVoice) {
        // Female voice settings for both iOS and Android
        if (Platform.isIOS) {
          await _tts.setVoice({
            'name': 'com.apple.ttsbundle.Samantha-compact', // iOS
            'locale': 'en-US',
          });
        } else if (Platform.isAndroid) {
          // Fallback for Android
          await _tts.setVoice({
            'name': 'en-us-x-sfg#female_1-local', // Android
            'locale': 'en-US',
          });
        }
      } else {
        // Male voice settings for both iOS and Android
        if (Platform.isIOS) {
          await _tts.setVoice({
            'name': 'com.apple.ttsbundle.Alex-compact', // iOS
            'locale': 'en-US',
          });
        } else if (Platform.isAndroid) {
          // Fallback for Android
          await _tts.setVoice({
            'name': 'en-us-x-iom#male_1-local', // Android
            'locale': 'en-US',
          });
        }
      }
    } catch (e) {
      debugPrint('Error setting TTS voice: $e');
      // Fallback to default voice if specific voice setting fails
    }
  }

  // --- Conflict Recording Methods ---
  Future<void> _startConflictRecording([
    final String? triggeringSafeword,
  ]) async {
    debugPrint(
      '[_startConflictRecording] Called with safeword: $triggeringSafeword. _isConflictRecording = $_isConflictRecording',
    );
    if (_isConflictRecording) {
      debugPrint('[_startConflictRecording] Already recording, returning');
      return;
    }

    // Check if both partners have agreed to recording
    if (!_userAgreedToRecording || !_partnerAgreedToRecording) {
      debugPrint(
        '[ConflictRecording] Recording not started - consent not given by both partners (User: $_userAgreedToRecording, Partner: $_partnerAgreedToRecording)',
      );
      return;
    }
    debugPrint(
      '[_startConflictRecording] Recording consent verified, proceeding...',
    );

    try {
      final status = await Permission.microphone.request();
      if (!mounted) {
        return; // Check after await
      }
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission denied.')),
        );
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      if (!mounted) {
        return; // Check after await
      }
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${dir.path}/conflict_recording_$timestamp.aac';
      await _recorder.openRecorder();
      if (!mounted) {
        return; // Check after await
      }
      await _recorder.startRecorder(toFile: path, codec: Codec.aacADTS);
      await speak("I'm listening closely.");
      if (!mounted) {
        return; // Check before setState
      }

      // Start conflict recording in cubit with display name including timestamp
      final now = DateTime.now();
      final timestampStr = now.toIso8601String();
      final displayName = triggeringSafeword != null
          ? '$triggeringSafeword Conflict Recording - $timestampStr'
          : 'Conflict Recording - $timestampStr';
      unawaited(
        context.read<ConsentSessionCubit>().startConflictRecording(
          path,
          displayName: displayName,
        ),
      );

      setState(() {
        _isConflictRecording = true;
      });
    } catch (e) {
      debugPrint('Error starting recording: $e');
      if (!mounted) {
        return; // Check before ScaffoldMessenger
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to start recording: $e')));
    }
  }

  Future<bool> _endconflictRecording() async {
    debugPrint(
      '[_endconflictRecording] Called. _isConflictRecording = $_isConflictRecording',
    );
    if (!_isConflictRecording) {
      debugPrint('[_endconflictRecording] No active recording to end');
      return false;
    }
    try {
      final path = await _recorder.stopRecorder();
      debugPrint('[_endconflictRecording] Stopped recorder, path = $path');
      if (!mounted) {
        return false; // Check after await
      }
      await _recorder.closeRecorder();
      if (!mounted) {
        return false; // Check after await
      }
      if (path != null) {
        // Stop conflict recording in cubit
        debugPrint(
          '[_endconflictRecording] Calling cubit.endConflictRecording',
        );
        unawaited(
          context.read<ConsentSessionCubit>().endConflictRecording(null),
        );

        setState(() {
          _isConflictRecording = false;
        });
        debugPrint('[_endconflictRecording] Recording ended successfully');
      }
      return true;
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      if (!mounted) {
        return false; // Check before ScaffoldMessenger
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to stop recording: $e')));
      return false;
    }
  }

  Future<void> _playConflictRecording(
    final ConflictRecordingInfo recordingInfo,
  ) async {
    final path = recordingInfo.filePath;
    if (_isPlayingMap[path] ?? false) {
      await _player.stopPlayer();
      if (!mounted) {
        return; // Check after await
      }
      setState(() {
        _isPlayingMap[path] = false;
      });
      return;
    }
    await _player.openPlayer();
    if (!mounted) {
      return; // Check after await
    }
    await _player.startPlayer(
      fromURI: path,
      whenFinished: () {
        if (!mounted) {
          return; // Check in callback before setState
        }
        setState(() {
          _isPlayingMap[path] = false;
        });
      },
    );
    if (!mounted) {
      return; // Check after await
    }
    setState(() {
      _isPlayingMap[path] = true;
    });
  }

  // Sherpa integration
  final SherpaOnnxService _sherpaService = SherpaOnnxService();
  StreamSubscription<PhraseDetection>? _phraseSub;
  bool _usingSherpa = false;

  // Audio recorder for Sherpa
  final AudioRecorder _audioRecorder = AudioRecorder();

  // Background audio service for continuous listening
  final BackgroundAudioService _backgroundAudioService =
      BackgroundAudioService();

  @override
  void initState() {
    super.initState();
    // Defensive: clear wakewordEvents at the start of every session
    wakewordEvents.clear();
    startTime =
        DateTime.now().millisecondsSinceEpoch -
        (widget.testStartTimeOffset ?? 0);
    // debugPrint('Initializing ListeningScreenHome...');

    // Initialize with default values that will be updated in didChangeDependencies
    practiceMode = widget.practiceMode;
    silentMode = widget.silentMode;
    consentMode = widget.consentMode;
    message = consentMode;
    final modeStats = modeStatsMap[consentMode];
    initialScore =
        modeStats?.initialScore ?? 95; // Use 95 as default if mode not found
    score = initialScore;
    sessionLow = initialScore;
    scoreBeforeLast = initialScore;

    _currentGradient = getGradientForScore(score);

    // Initialize wake word listener
    _initializeWakeWordListener();

    debugPrint('Initializing audio and lights...');
    _initializeAudio();
    _initializeWizLights();

    debugPrint('Initializing TTS engine...');
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.5);
    _tts.setVolume(0.7);

    // Set up TTS completion handler to clear speaking flag
    _tts.setCompletionHandler(() {
      debugPrint('[TTS] Completion handler called');
      if (mounted) {
        // Cancel the timeout timer since TTS completed successfully
        _ttsTimeoutTimer?.cancel();
        debugPrint('[TTS] Clearing speaking flag via completion handler');
        setState(() {
          _isTTSSpeaking = false;
        });
      }
    });

    // Fast Bystander consent dialog will be shown after session starts in didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Only reset session start time if not already set with test offset in initState
    if (widget.testStartTimeOffset == null) {
      startTime = DateTime.now().millisecondsSinceEpoch;
    }
    // For tests, the startTime was already set in initState with the offset
    wakewordEvents.clear();
    _sessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
    debugPrint(
      '[DEBUG] New session started: sessionId=$_sessionId, startTime=$startTime',
    );

    // Save emergency location if provided via deep link
    _saveEmergencyLocationIfProvided();

    WakelockPlus.enable();
    _currentGradient = getGradientForScore(score);

    unawaited(flashWizLightColor(0, 255, 0, 100, 2000, pulseCount: 2));
    // Welcome message moved to after recording consent dialog
    _startTimer();

    // Process initial safeword if triggered by global wake word detection
    // This must be done after session setup is complete
    if (widget.triggeredByGlobalDetection && widget.initialSafeword != null) {
      _processInitialSafeword();
    }

    // Fast Bystander consent dialog will be shown by BlocListener when session becomes active
  }

  /// Process the initial safeword that triggered navigation from another screen.
  /// This bypasses the normal 3-second delay since the user already said the safeword.
  void _processInitialSafeword() {
    debugPrint(
      '[ListeningScreen] Processing initial safeword from global detection: '
      '${widget.initialSafeword} (action: ${widget.initialSafewordAction})',
    );

    // Map the phrase back to our internal safeword format
    // The global service detects phrases like "break" which map to safewords
    final mappedSafeword = _mapPhraseToSafeword(widget.initialSafeword!);

    // Use a short delay to ensure the UI is fully built before processing
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        // Reset the start time to allow immediate processing
        // (bypasses the normal 3-second delay)
        startTime = DateTime.now().millisecondsSinceEpoch - 5000;

        // Process the safeword
        _handleWakeWordDetected(mappedSafeword);
      }
    });
  }

  /// Maps a detected phrase to its corresponding internal wake word format.
  /// The format must match the switch cases in _handleWakeWordDetected (snake_case).
  String _mapPhraseToSafeword(final String phrase) {
    // Normalize the phrase
    final normalized = phrase.toLowerCase().trim();

    // Map common phrases to their internal wake word format (snake_case)
    // These must match the switch cases in _handleWakeWordDetected
    const phraseMap = {
      'break': 'break',
      'brake': 'break',
      'time out': 'timeout',
      'timeout': 'timeout',
      'yellow light': 'yellow_light',
      'yellow': 'yellow_light',
      'stop': 'stop',
      'red light': 'red_light',
      'red': 'red_light',
      'red flag': 'red_flag',
      'drop and roll': 'drop_and_roll',
      'harass': 'harass',
      'harassing': 'harass',
      'harassment': 'harass',
      'harassed': 'harass',
      'harasses': 'harass',
      'game on': 'game_on',
      'yes yes yes': 'yes_yes_yes',
      'yes yes': 'yes_yes',
      'yes_yes': 'yes_yes',
      'green light': 'green_light',
      'green': 'green_light',
      'just testing': 'just_testing',
      'start recording': 'start_recording',
      'stop recording': 'stop_recording',
    };

    return phraseMap[normalized] ?? phrase;
  }

  /// Saves emergency location from deep link and starts session with locationId
  Future<void> _saveEmergencyLocationIfProvided() async {
    // Check if emergency location data was provided via deep link
    if (widget.emergencyLatitude != null && widget.emergencyLongitude != null) {
      try {
        debugPrint(
          '[ListeningScreen] Emergency location provided: ${widget.emergencyLabel ?? 'Unknown'} (${widget.emergencyLatitude}, ${widget.emergencyLongitude})',
        );

        // Save location using LocationCubit
        final locationCubit = context.read<LocationCubit>();
        await locationCubit.saveLocation(
          latitude: widget.emergencyLatitude!,
          longitude: widget.emergencyLongitude!,
          label: widget.emergencyLabel ?? 'Emergency Location',
          address: widget.emergencyAddress ?? 'Unknown Address',
          floor: widget.emergencyFloor,
          room: widget.emergencyRoom,
          gateCode: widget.emergencyGateCode,
          accuracyMeters: widget.emergencyAccuracyMeters,
          isBedroom: widget.emergencyIsBedroom ?? false,
        );

        // Get the saved location ID from the state
        final state = locationCubit.state;
        int? locationId;
        if (state is LocationSaved) {
          locationId = state.locationId;
          debugPrint(
            '[ListeningScreen] Emergency location saved with ID: $locationId',
          );
        }

        // Start the session using the cubit with location ID
        debugPrint(
          '[ListeningScreen] Starting session with mode: $consentMode, practice: $practiceMode, initial: $initialScore, locationId: $locationId',
        );
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().startSession(
              consentMode: consentMode,
              practiceMode: practiceMode,
              initialScore: initialScore,
              locationId: locationId,
            ),
          );
        }
      } catch (e) {
        debugPrint('[ListeningScreen] Error saving emergency location: $e');
        // Still start session even if location save fails
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().startSession(
              consentMode: consentMode,
              practiceMode: practiceMode,
              initialScore: initialScore,
            ),
          );
        }
      }
    } else {
      // No emergency location provided - start session normally
      debugPrint(
        '[ListeningScreen] Starting session with mode: $consentMode, practice: $practiceMode, initial: $initialScore',
      );
      unawaited(
        context.read<ConsentSessionCubit>().startSession(
          consentMode: consentMode,
          practiceMode: practiceMode,
          initialScore: initialScore,
        ),
      );
    }
  }

  /// Subscribes to the wake word stream from SherpaOnnxService
  Future<void> _initializeWakeWordListener() async {
    // Ensure Sherpa service is initialized (may trigger model extraction on first use)
    debugPrint(
      '[ListeningScreen] Ensuring SherpaOnnxService is initialized...',
    );

    // Show loading indicator if models need to be extracted
    bool showedLoadingMessage = false;
    if (!_sherpaService.isInitialized) {
      // Check if models need extraction
      final modelsReady = await SherpaFastInit.areModelsReady();
      if (!modelsReady && mounted) {
        showedLoadingMessage = true;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Preparing voice detection for first use. This may take a moment...',
            ),
            duration: Duration(seconds: 10),
          ),
        );
      }
    }

    // Ensure initialization (will extract models if needed)
    final initialized = await SherpaFastInit.ensureInitialized();

    if (!initialized) {
      debugPrint('[ListeningScreen] SherpaOnnxService failed to initialize');
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Voice detection is temporarily unavailable. Please try again.',
            ),
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.of(context).pop();
      }
      return;
    }

    // Hide loading message if shown
    if (showedLoadingMessage && mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    }

    debugPrint('[ListeningScreen] Using SherpaOnnxService for detection');
    _usingSherpa = true;

    // Initialize background audio service for continuous listening
    try {
      await _backgroundAudioService.initialize();
      debugPrint('[ListeningScreen] Background audio service initialized');
    } catch (error) {
      debugPrint('[ListeningScreen] Background audio init failed: $error');
      // Continue anyway - foreground listening will still work
    }

    // Start listening with Sherpa
    try {
      // Try to start background listening service (handles audio recording and Sherpa internally)
      bool backgroundListeningStarted = false;
      try {
        await _backgroundAudioService.startBackgroundListening(
          sessionId: _sessionId,
        );
        backgroundListeningStarted = true;
        debugPrint(
          '[ListeningScreen] Background listening started for session: $_sessionId',
        );
      } catch (error) {
        debugPrint(
          '[ListeningScreen] Failed to start background listening: $error',
        );
        debugPrint(
          '[ListeningScreen] Falling back to foreground-only listening',
        );
      }

      // Only start local audio recording if background service failed
      if (!backgroundListeningStarted) {
        debugPrint('[ListeningScreen] Starting foreground audio recording');

        // Stop any previous listening session to ensure clean state
        await _sherpaService.stopListening();
        // Now start fresh
        await _sherpaService.startListening();

        // Start audio recording and feed to Sherpa
        final stream = await _audioRecorder.startStream(
          const RecordConfig(
            encoder: AudioEncoder.pcm16bits,
            sampleRate: 16000,
            numChannels: 1,
          ),
        );

        // Process audio chunks
        stream.listen((final data) {
          debugPrint('[ListeningScreen] Audio chunk: ${data.length} bytes');
          _sherpaService.processAudioBuffer(data, 16000);
        });
      }

      // Subscribe to phrase detections (works for both background and foreground)
      _phraseSub = _sherpaService.detectionStream.listen((final detection) {
        // Map Sherpa phrase detections to wake words
        final wakeWord = detection.phrase
            .toLowerCase()
            .replaceAll(' ', '_')
            .replaceAll('!', '');

        debugPrint(
          '[ListeningScreen] Sherpa detected: ${detection.phrase} (mapped to: $wakeWord)',
        );
        if (detection.speakerId != null) {
          debugPrint('[ListeningScreen] Speaker: ${detection.speakerId}');
        }

        _handleWakeWordDetected(wakeWord);
      });
    } catch (error) {
      debugPrint('[ListeningScreen] Error starting Sherpa listening: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Having trouble with voice detection. Please try again.',
            ),
            duration: Duration(seconds: 3),
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  /// Handles wake word detection and updates the UI
  Future<void> _handleWakeWordDetected(final String wakeWord) async {
    // Return early if any audio is currently playing
    if (_isPlayingMap.values.any((final isPlaying) => isPlaying)) {
      debugPrint('Wake word ignored: audio playback in progress.');
      return;
    }

    /*
    // Return early if TTS is currently speaking
    if (_isTTSSpeaking) {
      debugPrint(
        "Wake word '$wakeWord' ignored: TTS is speaking. Flag value: $_isTTSSpeaking",
      );
      debugPrint(
        '[DEBUG] Current time: ${DateTime.now().millisecondsSinceEpoch}, startTime: $startTime, elapsed: $_elapsedMillis ms',
      );
      return;
    }
    */

    debugPrint('Handling wake word: $wakeWord');
    final safewordTime = DateTime.now();

    _elapsedMillis = DateTime.now().millisecondsSinceEpoch - startTime;
    if (_elapsedMillis < 3000) {
      debugPrint(
        'Wakeword activation blocked in first 3 seconds: $_elapsedMillis ms',
      );
      return;
    }

    // Ignore duplicate activations within 300ms for the same wakeword
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final lastMs = _lastWakewordActivation[wakeWord] ?? startTime;

    // Find the most recent lastMs for any wakeword except the current one
    int mostRecentLastMs = startTime;
    _lastWakewordActivation.forEach((final key, final value) {
      if (key != wakeWord && value > mostRecentLastMs) {
        mostRecentLastMs = value;
      }
    });

    if (nowMs - lastMs < 300) {
      debugPrint(
        "Duplicate wakeword '$wakeWord' ignored: ${nowMs - lastMs} ms since last",
      );
      return;
    }
    _lastWakewordActivation[wakeWord] = nowMs;

    final count = wakewordEvents[wakeWord]?.length ?? 0;
    debugPrint('Wake word count: $count for $wakeWord');

    final scoreBefore = score;

    // Map wake words to safewords and update the score
    switch (wakeWord) {
      case 'game_on': // Game on!
        await speak('Game on!');

        final calculatedScore = (count < 1)
            ? min(
                maxScorePerMode(consentMode),
                max(score + 5, bigScorePerMode(consentMode)),
              )
            : min(
                maxScorePerMode(consentMode),
                max(score + 10, bigScorePerMode(consentMode)),
              );
        debugPrint(
          '[Game On] Score calculation: before=$score, calculated=$calculatedScore, count=$count, maxScore=${maxScorePerMode(consentMode)}, bigScore=${bigScorePerMode(consentMode)}',
        );
        score = calculatedScore;
        safeword = 'Game on!';

        // Update cubit with new score BEFORE ending conflict recording
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

        if (await _endconflictRecording()) {
          await speak('Conflict recording ended.');
        }

        unawaited(flashWizLightColor(0, 255, 0, 100, 8000));
      case 'yes_yes_yes':
        await speak('Yes! Yes! Yes!');
        score = maxScorePerMode(consentMode);
        safeword = 'Yes! Yes! Yes!';

        // Update cubit with new score BEFORE ending conflict recording
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

        if (await _endconflictRecording()) {
          await speak('Conflict recording ended.');
        }

        unawaited(flashWizLightColor(0, 255, 0, 100, 8000));
      case 'yes_yes': // Yes! Yes!!
        await speak('Yes! Yes!!');
        score = (count < 1)
            ? min(
                maxScorePerMode(consentMode),
                max(score + 5, bigScorePerMode(consentMode)),
              )
            : min(
                maxScorePerMode(consentMode),
                max(score + 10, bigScorePerMode(consentMode)),
              );
        safeword = 'Yes! Yes!!';

        // Update cubit with new score BEFORE ending conflict recording
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

        if (await _endconflictRecording()) {
          await speak('Conflict recording ended.');
        }

        unawaited(flashWizLightColor(0, 255, 0, 100, 8000));

      case 'green_light': // Green Light
        await speak('Green Light');
        score = min(min(maxScorePerMode(consentMode), score + 4), 90);
        safeword = 'Green Light';

        // Update cubit with new score BEFORE ending conflict recording
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

        if (await _endconflictRecording()) {
          await speak('Conflict recording ended.');
        }

        unawaited(flashWizLightColor(0, 255, 0, 100, 2000, pulseCount: 2));
      case 'timeout': // Timeout
        await speak('Timeout');
        safeword = 'Timeout';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }
      case 'yellow_light': // Yellow Light
        await _startConflictRecording('Yellow Light');
        await speak('Yellow Light.');
        score = min(score, 85);
        safeword = 'Yellow Light';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

        unawaited(flashWizLightColor(255, 255, 0, 100, 2000, pulseCount: 3));
        unawaited(flashWizLightColor(255, 255, 0, 100, -1));
      case 'red_light': // Red Light
        await _startConflictRecording('Red Light');
        await speak('Red Light');
        score = (count < 1) ? min(score, 75) : min(score - 5, 70);
        safeword = 'Red Light';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

        unawaited(flashWizLightColor(255, 0, 0, 100, 2000, pulseCount: 3));
        unawaited(flashWizLightColor(255, 0, 0, 100, -1));
      case 'stop': // Stop
        await _startConflictRecording('Stop');
        await speak('Stop');
        score = score - 4;
        safeword = 'Stop. Red Flag if you want more force.';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

      case 'red_flag': // Red Flag
        await _startConflictRecording('Red Flag');
        await speak('Red Flag');
        score = (count < 1)
            ? max(score - 15, lowScorePerMode(consentMode))
            : lowScorePerMode(consentMode);
        safeword = 'Red Flag';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

      case 'harass': // Harassment detected
        await _startConflictRecording('Harassment');
        await speak('Harassment detected. Recording started.');
        score = (count < 1)
            ? max(score - 20, lowScorePerMode(consentMode))
            : lowScorePerMode(consentMode);
        safeword = 'Harassment Alert';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

        unawaited(flashWizLightColor(255, 0, 0, 100, 2000, pulseCount: 4));
        unawaited(flashWizLightColor(255, 0, 0, 100, -1));

      case 'break': // Break!
        await _startConflictRecording('Break!');
        score = lowScorePerMode(consentMode);
        safeword = 'Break! Brake! Brakeword!';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

      case 'drop_and_roll': // Drop and Roll!
        await _startConflictRecording('Drop and Roll!');
        await speak('Drop and Roll!');
        score = lowScorePerMode(consentMode);
        safeword = 'Drop and Roll!';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }
      case 'just_testing': // Just Testing
        await speak('Just Testing!');
        // Only revert score if last wakeword was less than 10 seconds ago
        if (nowMs - mostRecentLastMs < 8000) {
          score = scoreBeforeLast;
        }
        safeword = 'Just Testing!';

        // Update cubit with new score BEFORE ending conflict recording
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

        if (await _endconflictRecording()) {
          await speak('Conflict recording ended.');
        }
      case 'start_recording':
        await _startConflictRecording('Start Recording');
        safeword = 'Start Recording';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }
      case 'stop_recording':
        safeword = 'Stop Recording';

        // Update cubit with new score BEFORE ending conflict recording
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }

        if (await _endconflictRecording()) {
          await speak('Conflict recording ended.');
        }
      default:
        await speak('Error: Unrecognized wakeword');
        safeword = 'Unknown';

        // Update cubit with new score
        if (mounted) {
          unawaited(
            context.read<ConsentSessionCubit>().recordSafewordEvent(
              safeword: safeword,
              scoreBefore: scoreBefore,
              scoreAfter: score,
              timestamp: safewordTime,
              timepoint: Duration(
                milliseconds: safewordTime.millisecondsSinceEpoch - startTime,
              ),
            ),
          );
        }
    }

    scoreBeforeLast = scoreBefore;

    // Score and sessionLow updates are now handled in individual switch cases above
    // to ensure proper timing before ending conflict recordings

    // Update local sessionLow for immediate UI updates (will be synced by BlocListener)
    if (score < sessionLow) {
      sessionLow = score;
    }

    // Keep the global tracking for backwards compatibility
    recordSafeword(
      safeword,
      score,
      scoreBefore,
      safewordTime,
      startTime,
      _sessionId,
    );

    // Update the UI
    if (mounted) {
      setState(() {
        message = '$safeword Score: $score';
        debugPrint('Setting safeword: $safeword');
        if (safewordColors.keys.contains(safeword)) {
          activeWords.add(safeword);
        } else {
          debugPrint("⚠️ safeword '$safeword' not in safewordColors keys!");
        }

        _currentGradient = getGradientForScore(score);

        // Clear active words after a delay
        Future<void>.delayed(const Duration(seconds: 2), () {
          if (!mounted) {
            return; // Check in Future.delayed callback
          }
          if (score <= 72) {
            Navigator.of(context).pushReplacementNamed(
              '/emergency',
              arguments: {
                'consentMode': consentMode,
                'practiceMode': practiceMode,
                'initialScore': initialScore,
                'eventScore': score,
                'sessionLow': sessionLow,
              },
            );
          }
          if (!mounted) {
            return; // Check before setState
          }
          setState(() {
            message = (score < maxScorePerMode(consentMode))
                ? 'Score: $score'
                : (score > maxScorePerMode(consentMode))
                ? 'Score Beyond Ceiling!'
                : 'Score At Ceiling!';
            activeWords.clear();
          });
        });
      });
    } else {
      // If not mounted, at least log the safeword detection
      debugPrint(
        'Safeword detected but widget not mounted: $safeword, Score: $score',
      );
    }
  }

  /// Initializes audio recording and other resources
  Future<void> _initializeAudio() async {
    safeword = 'Green Light';
    await _recorder.openRecorder();
    if (!mounted) {
      return; // Check after await
    }
    setState(() {});
  }

  void showSafewordsDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => ActiveSafewordsDialog(activeWords: activeWords),
    );
  }

  Future<void> _initializeWizLights() async {
    // Skip Wiz light initialization if disabled
    if (!widget.enableWizLights) {
      debugPrint('Wiz lights disabled - skipping initialization');
      return;
    }

    try {
      await acquireMulticastLock();
      // Request location permission if not already granted
      if (!await Permission.location.isGranted) {
        final status = await Permission.location.request();
        if (!status.isGranted) {
          debugPrint(
            '❌ Location permission denied. Cannot get WiFi broadcast address.',
          );
          return; // Don't proceed if permission is denied
        }
      }

      final info = NetworkInfo();
      final wifiName = await info.getWifiName();
      final wifiIP = await info.getWifiIP();
      if (!mounted) {
        return; // Check after await
      }
      final wifiBroadcast = await info.getWifiBroadcast();
      if (!mounted) {
        return; // Check after await
      }

      debugPrint('📡 WiFi Name: $wifiName');
      debugPrint('🌐 WiFi IP: $wifiIP');
      debugPrint('📡 Broadcast address (native): $wifiBroadcast');

      String broadcastAddress;

      if (wifiBroadcast != null) {
        broadcastAddress = wifiBroadcast;
      } else if (wifiIP != null) {
        // Manually compute the broadcast address by replacing the last octet with 255
        final parts = wifiIP.split('.');
        if (parts.length == 4) {
          broadcastAddress = '${parts[0]}.${parts[1]}.${parts[2]}.255';
          debugPrint('🛠 Computed broadcast address: $broadcastAddress');
        } else {
          broadcastAddress = '255.255.255.255';
          debugPrint(
            '⚠️ Could not compute broadcast address. Using 255.255.255.255 fallback.',
          );
        }
      } else {
        broadcastAddress = '255.255.255.255';
        debugPrint('⚠️ No IP address. Using 255.255.255.255 fallback.');
      }
      // ! Make sure to replace this with the computed broadcast address
      final lights = await findWizlights(broadcastSpace: '192.168.1.255');
      if (!mounted) {
        return; // Check after await
      }

      // if (mounted) { // This check is redundant due to the one above
      setState(() {
        wizLight = lights; // <-- safely set state after async calls
      });
      // }

      debugPrint('✅ Found ${wizLight.length} Wiz lights.');
      for (final light in lights) {
        debugPrint('💡 Found Wiz Light at ${light.ip} - MAC: ${light.mac}');
      }
    } catch (e) {
      debugPrint('❌ Error during Wiz light discovery: $e');
    }
  }

  Future<void> flashWizLightColor(
    final int red,
    final int green,
    final int blue,
    final int brightness,
    final int milliseconds, {
    final int pulseCount = 0,
  }) async {
    // Skip if Wiz lights are disabled
    if (!widget.enableWizLights) {
      return;
    }

    try {
      if (wizLight.isEmpty) {
        debugPrint('⚡ No Wiz lights found! Trying to re-scan...');
        final lights = await findWizlights(broadcastSpace: '192.168.1.255');
        if (!mounted) {
          return; // Check after await
        }
        // if (mounted) { // This check is redundant
        setState(() {
          wizLight = lights;
        });
        // }
        if (wizLight.isEmpty) {
          debugPrint('❌ Still no lights found after re-scan!');
          return;
        }
      }

      final flashColorPayload = {
        'id': 1,
        'method': 'setPilot',
        'params': {'r': red, 'g': green, 'b': blue, 'dimming': brightness},
      };

      final dimPayload = {
        'id': 1,
        'method': 'setPilot',
        'params': {
          'r': red,
          'g': green,
          'b': blue,
          'dimming': (brightness ~/ 3),
        },
      };

      final List<int> restoreColor = [255, 255, 255, 0];
      const int restoreBrightness = 50;

      final restoreColorPayload = {
        'id': 1,
        'method': 'setPilot',
        'params': {
          'r': restoreColor[0],
          'g': restoreColor[1],
          'b': restoreColor[2],
          'dimming': restoreBrightness,
        },
      };

      final flashColorData = utf8.encode(jsonEncode(flashColorPayload));
      final dimColorData = utf8.encode(jsonEncode(dimPayload));
      final restoreColorData = utf8.encode(jsonEncode(restoreColorPayload));

      final sender = await UDP.bind(Endpoint.any());
      if (!mounted) {
        return; // Check after await
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (!mounted) {
        return; // Check after await
      }

      debugPrint('🔵 Sending flash color packet...');
      if (pulseCount == 0) {
        await sender.send(
          flashColorData,
          Endpoint.broadcast(port: const Port(38899)),
        );
      } else if (pulseCount > 0) {
        for (int i = 0; i < pulseCount; i++) {
          if (!mounted) {
            return; // Check in loop
          }
          await sender.send(
            flashColorData,
            Endpoint.broadcast(port: const Port(38899)),
          );
          if (!mounted) {
            return; // Check in loop
          }
          await Future<void>.delayed(Duration(milliseconds: milliseconds));
          if (!mounted) {
            return; // Check in loop
          }
          await sender.send(
            dimColorData,
            Endpoint.broadcast(port: const Port(38899)),
          );
          if (!mounted) {
            return; // Check in loop
          }
          await Future<void>.delayed(Duration(milliseconds: milliseconds));
        }
      }
      if (!mounted) {
        return; // Check before final operations
      }

      if (milliseconds > 0) {
        if (pulseCount == 0) {
          await Future<void>.delayed(Duration(milliseconds: milliseconds));
          if (!mounted) {
            return; // Check after await
          }
        }
        // debugPrint('🔴 Restoring original color...');
        await sender.send(
          restoreColorData,
          Endpoint.broadcast(port: const Port(38899)),
        );
        sender.close();
        // debugPrint('✅ Done flashing Wiz lights.');
      } else {
        sender.close();
        // debugPrint('✅ Done changing Wiz lights.');
      }
    } catch (e) {
      debugPrint('⚠️ Error flashing or changing Wiz lights: $e');
    }
  }

  /// Starts a timer that triggers actions at specific intervals
  void _startTimer() {
    // Cancel any existing timer first
    _timer?.cancel();

    // Create a single timer that manages all intervals
    int intervalCount = 0;
    _timer = Timer.periodic(const Duration(minutes: 10), (final timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      intervalCount++;
      _elapsedMillis = DateTime.now().millisecondsSinceEpoch - startTime;

      // Trigger actions at specific intervals (10m, 20m, 30m, 40m, 50m, 60m)
      if (intervalCount <= 6) {
        _performActionAtInterval(
          intervalCount * 10 * 60 * 1000,
        ); // every 10 minutes
      }

      // Cancel timer after 60 minutes
      if (intervalCount >= 6) {
        timer.cancel();
      }
    });
  }

  void _performActionAtInterval(final int elapsedMillis) {
    if (!mounted) {
      return;
    }

    debugPrint(
      '⏰ Timer triggered at minute: ${(elapsedMillis / (60 * 1000)).round()}',
    );

    if (elapsedMillis == 10 * 60000) {
      speak('Fill up the foreplay!');
    } else if (elapsedMillis == 20 * 60000) {
      speak('If you start, start slowly');
    } else if (elapsedMillis == 30 * 60000) {
      speak('Bystander standing by');
    } else if (elapsedMillis == 40 * 60000) {
      speak('Champions');
    } else if (elapsedMillis == 50 * 60000) {
      speak('Tantric');
    } else if (elapsedMillis == 60 * 60000) {
      speak('Closing in 60 seconds. Feel free to extend.');
    }
  }

  @override
  void dispose() {
    // Cancel all async operations first
    _wakeWordSub?.cancel();
    _phraseSub?.cancel();
    _timer?.cancel();
    _yesYesDelayTimer?.cancel();
    _ttsTimeoutTimer?.cancel();

    // Stop background listening service
    _backgroundAudioService
        .stopBackgroundListening()
        .then((_) {
          debugPrint('[ListeningScreen] Background listening stopped');
        })
        .catchError((final Object error) {
          debugPrint(
            '[ListeningScreen] Error stopping background listening: $error',
          );
        });

    // Stop Sherpa listening if active
    if (_usingSherpa && _sherpaService.isListening) {
      _audioRecorder.stop();
      _sherpaService.stopListening();
    }

    // Clear transcription buffer to prevent stale data on next visit
    _sherpaService.clearTranscriptionBuffer();

    // Close audio resources
    _recorder.closeRecorder();
    _player.closePlayer();

    // Disable wake lock
    WakelockPlus.disable();

    // Release multicast lock if Wiz lights were enabled
    if (widget.enableWizLights) {
      releaseMulticastLock();
    }

    // Clear events between sessions
    wakewordEvents.clear();

    // Services are cleaned up automatically

    super.dispose();
  }

  Future<void> _showFastBystanderRecordingConsent() async {
    debugPrint('[ListeningScreen] _showFastBystanderRecordingConsent called');

    // Capture cubit reference before showing dialog
    final cubit = context.read<ConsentSessionCubit>();
    debugPrint(
      '[ListeningScreen] Cubit state when showing dialog: ${cubit.state.runtimeType}',
    );

    // Check recording compliance based on location
    final complianceResult =
        await RecordingComplianceService.getRecordingRequirements();

    // Unrecognized location (outside the US, or undeterminable): the
    // session proceeds with conflict recording deactivated — recording is
    // the only jurisdiction-gated feature, never the whole app.
    if (!complianceResult.recordingAvailable) {
      debugPrint(
        '[ListeningScreen] Recording unavailable here '
        '(${complianceResult.countryName ?? 'location unknown'}) - '
        'continuing without conflict recording',
      );
      _userAgreedToRecording = false;
      _partnerAgreedToRecording = false;
      if (cubit.state is ConsentSessionActive) {
        await cubit.saveRecordingConsents(
          userConsent: false,
          partnerConsent: false,
        );
      }
      if (mounted) {
        setState(() {
          _hasShownFastBystanderConsent = true;
        });
        await _showRecordingUnavailableDialog(complianceResult);
      }
      return;
    }

    // In one-party consent states, auto-approve recording without dialog
    // Only the user's consent is legally required in these states
    if (!complianceResult.requiresTwoPartyConsent) {
      debugPrint(
        '[ListeningScreen] One-party consent state (${complianceResult.stateName}) - auto-enabling recording',
      );
      _userAgreedToRecording = true;
      _partnerAgreedToRecording =
          true; // Legally not required in one-party state

      // Save consents via cubit
      if (cubit.state is ConsentSessionActive) {
        await cubit.saveRecordingConsents(
          userConsent: true,
          partnerConsent: true,
        );
        debugPrint(
          '[ListeningScreen] Recording consents auto-saved for one-party state',
        );
      }

      if (mounted) {
        setState(() {
          _hasShownFastBystanderConsent = true;
        });
      }
      return;
    }

    Map<String, bool>? result;
    if (mounted) {
      result = await showDialog<Map<String, bool>>(
        context: context,
        barrierDismissible: false,
        builder: (final BuildContext context) {
          int userChoice = 1; // 1 = Agree, 0 = Decline - Default to Agree
          int partnerChoice = 1; // 1 = Agree, 0 = Decline - Default to Agree

          return StatefulBuilder(
            builder: (final context, final setDialogState) => AlertDialog(
              title: const Column(
                children: [
                  AdamEveAvatars(size: 50, showTogether: true),
                  SizedBox(height: 12),
                  Text(
                    'Conflict Recording Consent',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    complianceResult.requiresTwoPartyConsent
                        ? 'In ${complianceResult.stateName ?? 'your state'}, two-party consent is required by law. Both parties must agree to automated recordings.'
                        : 'We need both of you to agree to automated recordings in the event of conflict.',
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // User consent selector
                  const Text(
                    'Me:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  CupertinoSlidingSegmentedControl<int>(
                    groupValue: userChoice,
                    thumbColor: userChoice == 1 ? Colors.green : Colors.red,
                    backgroundColor: Colors.grey.shade200,
                    children: {
                      0: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        child: Text(
                          'Decline',
                          style: TextStyle(
                            color: userChoice == 0
                                ? Colors.white
                                : Colors.black,
                            fontWeight: userChoice == 0
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      1: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        child: Text(
                          'Agree',
                          style: TextStyle(
                            color: userChoice == 1
                                ? Colors.white
                                : Colors.black,
                            fontWeight: userChoice == 1
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    },
                    onValueChanged: (final int? value) {
                      if (value != null) {
                        setDialogState(() {
                          userChoice = value;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 20),

                  // Partner consent selector
                  const Text(
                    'My Partner:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  CupertinoSlidingSegmentedControl<int>(
                    groupValue: partnerChoice,
                    thumbColor: partnerChoice == 1 ? Colors.green : Colors.red,
                    backgroundColor: Colors.grey.shade200,
                    children: {
                      0: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        child: Text(
                          'Decline',
                          style: TextStyle(
                            color: partnerChoice == 0
                                ? Colors.white
                                : Colors.black,
                            fontWeight: partnerChoice == 0
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      1: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        child: Text(
                          'Agree',
                          style: TextStyle(
                            color: partnerChoice == 1
                                ? Colors.white
                                : Colors.black,
                            fontWeight: partnerChoice == 1
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    },
                    onValueChanged: (final int? value) {
                      if (value != null) {
                        setDialogState(() {
                          partnerChoice = value;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade600,
                  ),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop({
                      'userAgreed': userChoice == 1,
                      'partnerAgreed': partnerChoice == 1,
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    if (result != null) {
      // Store consent state for later checking
      _userAgreedToRecording = result['userAgreed']!;
      _partnerAgreedToRecording = result['partnerAgreed']!;

      // Save consents via cubit
      if (mounted) {
        debugPrint(
          '[ListeningScreen] About to save recording consents - cubit state: ${cubit.state.runtimeType}',
        );
        await cubit.saveRecordingConsents(
          userConsent: _userAgreedToRecording,
          partnerConsent: _partnerAgreedToRecording,
        );
        debugPrint('[ListeningScreen] Recording consents saved');
      }

      if (mounted) {
        setState(() {
          _hasShownFastBystanderConsent = true;
        });

        // Play welcome message after recording consent is complete
        await speak('Game On! Thanks for using Safeword Have fun!!');

        // Force clear TTS flag after a delay to ensure wake words work
        Future<void>.delayed(const Duration(seconds: 6), () {
          if (mounted && _isTTSSpeaking) {
            debugPrint(
              '[TTS] Force clearing speaking flag after consent dialog',
            );
            setState(() {
              _isTTSSpeaking = false;
            });
          }
        });
      }
    } else {
      // User cancelled, navigate back
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  /// Informational notice when the location is unrecognized (outside the
  /// US or undeterminable): the session continues normally — only the
  /// conflict-recording feature is deactivated here.
  Future<void> _showRecordingUnavailableDialog(
    final RecordingComplianceResult complianceResult,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (final BuildContext context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.mic_off, color: Colors.orange, size: 24),
            SizedBox(width: 8),
            Expanded(child: Text('Conflict Recording Unavailable')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!complianceResult.isInUnitedStates &&
                complianceResult.countryName != null) ...[
              const Text(
                'We don’t recognize the recording-consent laws here, so '
                'conflict recording is turned off for this session.',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              Text(
                'Current location: ${complianceResult.countryName}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ] else ...[
              const Text(
                'We couldn’t determine your location, so conflict '
                'recording is turned off for this session.',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 12),
              const Text(
                'Recording consent laws vary by place; without a location '
                'we can’t verify them, so recording stays off to be safe.',
                style: TextStyle(fontSize: 14),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Everything else in Safeword keeps working normally.',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            // Dismiss only — the session continues without recording.
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(final BuildContext context) {
    debugPrint(
      '[Build] conflictRecordings.length = ${conflictRecordings.length}',
    );
    return BlocListener<ConsentSessionCubit, ConsentSessionState>(
      listener: (final context, final state) {
        // Update local state when cubit state changes
        if (state is ConsentSessionActive) {
          if (mounted) {
            debugPrint(
              '[BlocListener] State update - currentScore: ${state.currentScore}, sessionLow: ${state.sessionLow}, local score before: $score, local sessionLow before: $sessionLow',
            );
            setState(() {
              score = state.currentScore;
              sessionLow = state.sessionLow;
              _isConflictRecording = state.isConflictRecording;
              // Convert cubit's ConflictRecordingData to local ConflictRecordingInfo
              conflictRecordings = state.conflictRecordings
                  .map(
                    (final recordingData) => ConflictRecordingInfo(
                      filePath: recordingData.filePath,
                      humanReadableName: recordingData.displayName,
                    ),
                  )
                  .toList();
              debugPrint(
                '[BlocListener] Conflict recordings updated: ${conflictRecordings.length} recordings',
              );
              _sessionId = state.sessionId;
            });
            debugPrint(
              '[BlocListener] State updated - local score after: $score, local sessionLow after: $sessionLow',
            );

            // Show Fast Bystander consent dialog when session becomes active
            if (consentMode == 'Fast Bystander' &&
                !_hasShownFastBystanderConsent) {
              debugPrint(
                '[ListeningScreen] Session is now active, showing Fast Bystander consent dialog',
              );
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  _showFastBystanderRecordingConsent();
                }
              });
            } else {
              debugPrint(
                '[ListeningScreen] Not showing Fast Bystander dialog - mode: $consentMode, hasShown: $_hasShownFastBystanderConsent',
              );
            }
          }
        } else if (state is ConsentSessionEnded) {
          // Handle session end navigation through listener
          debugPrint(
            '[ListeningScreen] Session ended via BlocListener, navigating to summary',
          );
          if (mounted) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                try {
                  Navigator.of(context).pushReplacementNamed(
                    '/sessionSummary',
                    arguments: {
                      'eventScore': state.finalScore,
                      'initialScore': state.initialScore,
                      'sessionLow': state.sessionLow,
                      'safewordEvents': state.safewordEvents
                          .map(
                            (final e) => {
                              'safeword': e.safeword,
                              'timestamp': e.timestamp.toIso8601String(),
                              'timepoint': e.timepoint.inSeconds,
                              'scoreBefore': e.scoreBefore,
                              'score': e.score,
                              'sessionId': e.sessionId,
                            },
                          )
                          .toList(),
                      'elapsedTime': state.duration.inMilliseconds,
                      'eventEndTime': DateTime.now(),
                      'consentSessionId': state.sessionId,
                      'conflictRecordings': state.conflictRecordings,
                      'consentMode': state.consentMode,
                      'practiceMode': state.practiceMode,
                      'locationId': state.locationId,
                    },
                  );
                  debugPrint(
                    '[ListeningScreen] BlocListener navigation completed',
                  );
                } catch (e) {
                  debugPrint(
                    '[ListeningScreen] BlocListener navigation failed: $e',
                  );
                }
              }
            });
          }
        }
      },
      child: PopScope(
        canPop: false,
        child: BaseScaffold(
          title: '$consentMode Mode',
          canGoBack: false,
          body: LayoutBuilder(
            builder: (final context, final constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _currentGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // "Am I being recorded?" must never be ambiguous
                          // (APP-309): a persistent pill whenever a
                          // conflict recording is live.
                          if (_isConflictRecording) ...[
                            const SizedBox(height: 4),
                            const RecordingIndicator(),
                          ],
                          const SizedBox(height: 15),
                          // Adam & Eve avatars for all modes
                          const AdamEveAvatars(size: 100, showTogether: true),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Adam & Eve are refereeing',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.deepPurple,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          LetterScoreLarge(score: score),
                          Container(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              message,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.all(8),
                            child: Text(
                              'Listening for:',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          ElevatedButton(
                            onPressed: showSafewordsDialog,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade400,
                            ),
                            child: const Text('Active Safewords'),
                          ),
                          const SizedBox(height: 20),
                          // Action buttons in a wrappable row
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  debugPrint(
                                    '[ListeningScreen] End Session button pressed',
                                  );

                                  // Capture the cubit reference before showing dialog
                                  final cubit = context
                                      .read<ConsentSessionCubit>();
                                  debugPrint(
                                    '[ListeningScreen] Cubit captured: ${cubit.state}',
                                  );

                                  // Show confirmation dialog
                                  showDialog<void>(
                                    context: context,
                                    builder: (final BuildContext dialogContext) => AlertDialog(
                                      title: const Text('End consent session?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(
                                              dialogContext,
                                            ).pop(); // Close dialog
                                          },
                                          child: const Text('No'),
                                        ),
                                        TextButton(
                                          onPressed: () async {
                                            debugPrint(
                                              '[ListeningScreen] Yes button pressed in dialog',
                                            );
                                            Navigator.of(
                                              dialogContext,
                                            ).pop(); // Close dialog

                                            // End the session using the cubit
                                            debugPrint(
                                              '[ListeningScreen] Ending session...',
                                            );
                                            try {
                                              await cubit.endSession();
                                              debugPrint(
                                                '[ListeningScreen] Session ended, state: ${cubit.state}',
                                              );
                                            } catch (e) {
                                              debugPrint(
                                                '[ListeningScreen] Error ending session: $e',
                                              );
                                              return;
                                            }

                                            debugPrint(
                                              '[ListeningScreen] Session end requested, navigation will be handled by BlocListener',
                                            );
                                            // Navigation will be handled by BlocListener when state changes to ConsentSessionEnded
                                          },
                                          child: const Text('Yes'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  side: const BorderSide(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: const Text('End Session'),
                              ),
                              if (_isConflictRecording)
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.stop, size: 20),
                                  label: const Text('Stop Recording'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    textStyle: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: _endconflictRecording,
                                )
                              else
                                ElevatedButton.icon(
                                  icon: const Icon(
                                    Icons.fiber_manual_record,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  label: const Text('Start Recording'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    textStyle: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    side: const BorderSide(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  onPressed: () =>
                                      _startConflictRecording('Manual'),
                                ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pushReplacementNamed(
                                    '/emergency',
                                    arguments: {
                                      'consentMode': consentMode,
                                      'practiceMode': practiceMode,
                                    },
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade400,
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: const Text('Emergency Support'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          if (conflictRecordings.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Conflict Recordings:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                ...conflictRecordings.map((
                                  final recordingInfo,
                                ) {
                                  final isPlaying =
                                      _isPlayingMap[recordingInfo.filePath] ??
                                      false;
                                  return Card(
                                    child: ListTile(
                                      leading: IconButton(
                                        icon: Icon(
                                          isPlaying
                                              ? Icons.stop
                                              : Icons.play_arrow,
                                        ),
                                        onPressed: () => _playConflictRecording(
                                          recordingInfo,
                                        ),
                                      ),
                                      title: Text(
                                        recordingInfo.humanReadableName,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          // --- End Conflict Recording UI ---
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Only export this for test access
@visibleForTesting
typedef ListeningScreenHomeState = _ListeningScreenHomeContentState;
