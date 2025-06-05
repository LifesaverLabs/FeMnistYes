import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saferyes/service/multicast_lock_manager.dart';
import 'package:udp/udp.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:saferyes/models/mode_stats.dart';
import 'package:saferyes/presentation/widgets/active_safewords_dialog.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/presentation/widgets/letter_score_large.dart';
import 'package:saferyes/presentation/widgets/adam_eve_avatars.dart';
import 'package:saferyes/service/wakeword_manager.dart';
import 'package:saferyes/presentation/screens/session_summary/session_summary_screen.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:wiz/wiz.dart';
import 'package:saferyes/utilities/scores.dart';
import 'package:saferyes/database/drift_database.dart';
import 'package:saferyes/cubit/consent_session/consent_session_cubit.dart';
import 'package:saferyes/cubit/consent_session/consent_session_state.dart';

final Map<String, List<SafewordEvent>> wakewordEvents = {};

void recordSafeword(
  String safeword,
  int score,
  int scoreBefore,
  DateTime safewordTime,
  int startTime,
  String sessionId,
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
  final String consentMode;
  final bool practiceMode;
  final WakeWordManager? wakeWordManager;
  
  // For testing only - allows bypassing the 3-second delay
  @visibleForTesting
  final int? testStartTimeOffset;
  
  // For testing only - allows disabling Wiz light discovery
  @visibleForTesting
  final bool enableWizLights;

  const ListeningScreenHome({
    super.key,
    required this.consentMode,
    required this.practiceMode,
    this.wakeWordManager,
    this.testStartTimeOffset,
    this.enableWizLights = true,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SaferYesDatabase>(
      future: SaferYesDatabase.instance,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return BaseScaffold(
            title: "$consentMode Mode",
            canGoBack: false,
            body: Center(
              child: Text('Error loading database: ${snapshot.error}'),
            ),
          );
        }
        
        if (!snapshot.hasData) {
          return BaseScaffold(
            title: "$consentMode Mode",
            canGoBack: false,
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        
        return BlocProvider(
          create: (context) => ConsentSessionCubit(snapshot.data!),
          child: _ListeningScreenHomeContent(
            consentMode: consentMode,
            practiceMode: practiceMode,
            wakeWordManager: wakeWordManager,
            testStartTimeOffset: testStartTimeOffset,
            enableWizLights: enableWizLights,
          ),
        );
      },
    );
  }
}

class _ListeningScreenHomeContent extends StatefulWidget {
  final String consentMode;
  final bool practiceMode;
  final WakeWordManager? wakeWordManager;
  final int? testStartTimeOffset;
  final bool enableWizLights;

  const _ListeningScreenHomeContent({
    required this.consentMode,
    required this.practiceMode,
    this.wakeWordManager,
    this.testStartTimeOffset,
    this.enableWizLights = true,
  });

  @override
  State<_ListeningScreenHomeContent> createState() => _ListeningScreenHomeContentState();
}

class _ListeningScreenHomeContentState extends State<_ListeningScreenHomeContent> {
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

  late String safeword;
  late String message;
  late List<Color> _currentGradient;
  List<WizLight> wizLight = [];
  Timer? _timer;
  Timer? _yesYesDelayTimer;  // Add this to track the delay timer
  late int startTime;
  int _elapsedMillis = 0;
  late int scoreBeforeLast;
  
  // Local state variables that need to be managed
  late bool practiceMode;
  late String consentMode;
  late int initialScore;
  late int score;
  late int sessionLow;
  late String _sessionId;
  bool _isConflictRecording = false;
  List<String> conflictRecordings = [];

  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  final FlutterSoundPlayer _player = FlutterSoundPlayer();

  final Map<String, Color> safewordColors = {
    "Game on!": Colors.green,
    "Yes! Yes!!": Colors.green,
//    "Nailing it!": Colors.green,
    "Green Light": Colors.green,
    "Timeout": Colors.yellow,
    "Yellow Light": Colors.yellow,
    "Red Light": Colors.red,
    "Stop": Colors.red,
//    "UAG": Colors.red,
    "Red Flag": Color(0xFFFF6347),
    "Code Red": Color(0xFFFF6347),
    "Drop and Roll!": Color(0xFFFF6347),
    "Just Testing!": Colors.green,
    "Start Recording": Colors.red,
    "Stop Recording": Colors.green,
  };

  Set<String> activeWords = {}; // Words currently "lit up"

  final _tts = FlutterTts();

  // --- Conflict Recording Methods ---
  Future<void> _startConflictRecording() async {
    if (_isConflictRecording) return;
    
    // Check if both partners have agreed to recording
    if (!_userAgreedToRecording || !_partnerAgreedToRecording) {
      debugPrint('[ConflictRecording] Recording not started - consent not given by both partners (User: $_userAgreedToRecording, Partner: $_partnerAgreedToRecording)');
      return;
    }
    
    try {
      final status = await Permission.microphone.request();
      if (!mounted) return; // Check after await
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Microphone permission denied.')),
        );
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      if (!mounted) return; // Check after await
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${dir.path}/conflict_recording_$timestamp.aac';
      await _recorder.openRecorder();
      if (!mounted) return; // Check after await
      await _recorder.startRecorder(toFile: path, codec: Codec.aacADTS);
      _tts.speak("I'm listening closely.");
      if (!mounted) return; // Check before setState
      
      // Start conflict recording in cubit
      context.read<ConsentSessionCubit>().startConflictRecording(path);
      
      setState(() {
        _isConflictRecording = true;
      });
    } catch (e) {
      debugPrint('Error starting recording: $e');
      if (!mounted) return; // Check before ScaffoldMessenger
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to start recording: $e')));
    }
  }

  Future<bool> _endconflictRecording() async {
    if (!_isConflictRecording) return false;
    try {
      final path = await _recorder.stopRecorder();
      if (!mounted) return false; // Check after await
      await _recorder.closeRecorder();
      if (!mounted) return false; // Check after await
      if (path != null) {
        // Stop conflict recording in cubit
        context.read<ConsentSessionCubit>().endConflictRecording(null);
        
        setState(() {
          _isConflictRecording = false;
          conflictRecordings.add(path);
        });
      }
      return true;
    } catch (e) {
      debugPrint('Error stopping recording: $e');
      if (!mounted) return false; // Check before ScaffoldMessenger
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to stop recording: $e')));
      return false;
    }
  }

  Future<void> _playConflictRecording(String path) async {
    if (_isPlayingMap[path] == true) {
      await _player.stopPlayer();
      if (!mounted) return; // Check after await
      setState(() {
        _isPlayingMap[path] = false;
      });
      return;
    }
    await _player.openPlayer();
    if (!mounted) return; // Check after await
    await _player.startPlayer(
      fromURI: path,
      codec: Codec.aacADTS,
      whenFinished: () {
        if (!mounted) return; // Check in callback before setState
        setState(() {
          _isPlayingMap[path] = false;
        });
      },
    );
    if (!mounted) return; // Check after await
    setState(() {
      _isPlayingMap[path] = true;
    });
  }

  late final WakeWordManager _wakeWordManager;

  @override
  void initState() {
    super.initState();
    // Defensive: clear wakewordEvents at the start of every session
    wakewordEvents.clear();
    startTime = DateTime.now().millisecondsSinceEpoch - (widget.testStartTimeOffset ?? 0);
    // debugPrint("Initializing ListeningScreenHome...");

    // Initialize with default values that will be updated in didChangeDependencies
    practiceMode = widget.practiceMode;
    consentMode = widget.consentMode;
    message = consentMode;
    final modeStats = modeStatsMap[consentMode];
    initialScore =
        modeStats?.initialScore ?? 95; // Use 95 as default if mode not found
    score = initialScore;
    sessionLow = initialScore;
    scoreBeforeLast = initialScore;

    _currentGradient = getGradientForScore(score);

    // Use injected WakeWordManager or fallback to singleton
    _wakeWordManager = widget.wakeWordManager ?? WakeWordManager();
    // Don't re-initialize if using singleton (it's already initialized in main.dart)
    if (widget.wakeWordManager != null) {
      _wakeWordManager.initialize(instanceConfigs);
    }
    _initializeWakeWordListener();

    debugPrint("Initializing audio and lights...");
    _initializeAudio();
    _initializeWizLights();

    debugPrint("Initializing TTS engine...");
    _tts.setLanguage("en-US");
    _tts.setSpeechRate(0.5);
    _tts.setVolume(2.0);
    
    // Show Fast Bystander consent dialog if needed
    if (consentMode == "Fast Bystander" && !_hasShownFastBystanderConsent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showFastBystanderRecordingConsent();
      });
    }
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

    // Start the session using the cubit
    debugPrint('[ListeningScreen] Starting session with mode: $consentMode, practice: $practiceMode, initial: $initialScore');
    context.read<ConsentSessionCubit>().startSession(
      consentMode: consentMode,
      practiceMode: practiceMode,
      initialScore: initialScore,
    );

    WakelockPlus.enable();
    _currentGradient = getGradientForScore(score);

    flashWizLightColor(0, 255, 0, 100, 2000, pulseCount: 2);
    _tts.speak("Game On! Thanks for using Safer Yes! Have fun!!");
    _startTimer();
  }

  /// Subscribes to the wake word stream from the injected WakeWordManager
  void _initializeWakeWordListener() {
    _wakeWordSub = _wakeWordManager.wakeWordStream.listen((wakeWord) {
      _handleWakeWordDetected(wakeWord);
    });
  }

  /// Handles wake word detection and updates the UI
  void _handleWakeWordDetected(String wakeWord) async {
    // Return early if any audio is currently playing
    if (_isPlayingMap.values.any((isPlaying) => isPlaying)) {
      debugPrint("Wake word ignored: audio playback in progress.");
      return;
    }
    debugPrint("Handling wake word: $wakeWord");
    final safewordTime = DateTime.now();

    _elapsedMillis = DateTime.now().millisecondsSinceEpoch - startTime;
    if (_elapsedMillis < 3000) {
      debugPrint(
        "Wakeword activation blocked in first 3 seconds: $_elapsedMillis ms",
      );
      return;
    }

    // Ignore duplicate activations within 300ms for the same wakeword
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final lastMs = _lastWakewordActivation[wakeWord] ?? startTime;

    // Find the most recent lastMs for any wakeword except the current one
    int mostRecentLastMs = startTime;
    _lastWakewordActivation.forEach((key, value) {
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
    debugPrint("Wake word count: $count for $wakeWord");

    final scoreBefore = score;

    // Map wake words to safewords and update the score
    switch (wakeWord) {
      case 'game_on': // Game on!
      case 'game_on_model_28_28042025':
        await _tts.speak("Game on!");
        if (await _endconflictRecording()) {
          _tts.speak("Conflict recording ended.");
        }

        score =
            (count < 1)
                ? min(
                  maxScorePerMode(consentMode),
                  max(score + 5, bigScorePerMode(consentMode)),
                )
                : min(
                  maxScorePerMode(consentMode),
                  max(score + 10, bigScorePerMode(consentMode)),
                );
        safeword = "Game on!";
        flashWizLightColor(0, 255, 0, 100, 8000);
        break;
      case 'yes_yes_yes':
      case 'yes_yes_yes_model_28_28042025':
        await _tts.speak("Yes! Yes! Yes!");
        if (await _endconflictRecording()) {
          _tts.speak("Conflict recording ended.");
        }
        score = maxScorePerMode(consentMode) + 2;
        safeword = "Yes! Yes! Yes!";
        flashWizLightColor(0, 255, 0, 100, 8000);
        break;
      case 'yes_yes': // Yes! Yes!!
      case 'yes_yes_model_28_28042025':
        await _tts.speak("Yes! Yes!!");
        if (await _endconflictRecording()) {
          _tts.speak("Conflict recording ended.");
        }
        score =
            (count < 1)
                ? min(
                  maxScorePerMode(consentMode),
                  max(score + 5, bigScorePerMode(consentMode)),
                )
                : min(
                  maxScorePerMode(consentMode),
                  max(score + 10, bigScorePerMode(consentMode)),
                );
        safeword = "Yes! Yes!!";
        flashWizLightColor(0, 255, 0, 100, 8000);
        break;
/*
      case 'nailing_it': // Nailing it!
      case 'nailing_it_model_28_28042025':
        await _tts.speak("Nailing it!");
        if (await _endconflictRecording()) {
          _tts.speak("Conflict recording ended.");
        }

        score =
            (count < 1)
                ? min(
                  maxScorePerMode(consentMode),
                  max(score + 5, bigScorePerMode(consentMode)),
                )
                : min(
                  maxScorePerMode(consentMode),
                  max(score + 10, bigScorePerMode(consentMode)),
                );
        safeword = "Nailing it!";
        flashWizLightColor(0, 255, 0, 100, 8000);
        break;
*/
      case 'green_light': // Green Light
      case 'green_light_model_28_28042025':
       await _tts.speak("Green Light");
        if (await _endconflictRecording()) {
          _tts.speak("Conflict recording ended.");
        }

        score = min(maxScorePerMode(consentMode), score + 4);
        safeword = "Green Light";
        flashWizLightColor(0, 255, 0, 100, 2000, pulseCount: 2);
        break;
      case 'timeout': // Timeout
      case 'timeout_model_28_28042025':
        await _tts.speak("Timeout");
        safeword = "Timeout";
        break;
      case 'yellow_light': // Yellow Light
      case 'yellow_light_model_28_28042025':
        _startConflictRecording();
        await _tts.speak("Yellow Light.");
        score = min(score, 85);
        safeword = "Yellow Light";
        flashWizLightColor(255, 255, 0, 100, 2000, pulseCount: 3);
        flashWizLightColor(255, 255, 0, 100, -1);
        break;
      case 'red_light': // Red Light
      case 'red_light_model_28_28042025':
        _startConflictRecording();
        await _tts.speak("Red Light");
        score = (count < 1) ? min(score, 75) : min(score - 5, 70);
        safeword = "Red Light";
        flashWizLightColor(255, 0, 0, 100, 2000, pulseCount: 3);
        flashWizLightColor(255, 0, 0, 100, -1);
        break;
      case 'stop': // Stop
      case 'stop_model_28_28042025':
        _startConflictRecording();
        await _tts.speak("Stop");
        score = score - 4;
        safeword = "Stop. Red Flag or Code Red if you want more force.";
        break;
/*
      case 'uag': // UAG Stop
      case 'uag_model_28_28042025':
        _startConflictRecording();
        await _tts.speak("UAG");
        score =
            (count < 1)
                ? max(score - 15, lowScorePerMode(consentMode))
                : lowScorePerMode(consentMode);
        safeword = "UAG";
        break;
*/
      case 'red_flag': // Red Flag
      case 'red_flag_model_28_28042025':
        _startConflictRecording();
        await _tts.speak("Red Flag");
        score =
            (count < 1)
                ? max(score - 15, lowScorePerMode(consentMode))
                : lowScorePerMode(consentMode);
        safeword = "Red Flag";
        break;
      case 'code_red': // Code Red
      case 'code_red_model_28_28042025':
        _startConflictRecording();
        await _tts.speak("Code Red");
        score = lowScorePerMode(consentMode);
        safeword = "Code Red";
        break;
      case 'drop_and_roll': // Drop and Roll!
      case 'drop_and_roll_model_28_28042025':
        _startConflictRecording();
        await _tts.speak("Drop and Roll!");
        score = lowScorePerMode(consentMode);
        safeword = "Drop and Roll!";
        break;
      case 'just_testing': // Just Testing
      case 'just_testing_model_28_28042025':
        await _tts.speak("Just Testing!");
        if (await _endconflictRecording()) {
          _tts.speak("Conflict recording ended.");
        }
        // Only revert score if last wakeword was less than 10 seconds ago
        if (nowMs - mostRecentLastMs < 8000) {
          score = scoreBeforeLast;
        }
        safeword = "Just Testing!";
        break;
      case 'start_recording':
      case 'start_recording_model_28_22032025': // Start Recording
        _startConflictRecording();
        safeword = "Start Recording";
        break;
      case 'stop_recording':
      case 'stop_recording_model_28_22032025': // Stop Recording
        if (await _endconflictRecording()) {
          await _tts.speak("Conflict recording ended.");
        }
        safeword = "Stop Recording";
        break;
      default:
        await _tts.speak("Error: Unrecognized wakeword");
        safeword = "Unknown";
        break;
    }

    scoreBeforeLast = scoreBefore;

    // Update score and sessionLow in cubit
    if (mounted) {
      final cubit = context.read<ConsentSessionCubit>();
      
      // Update the current score and sessionLow first
      cubit.updateSessionScore(score);
      
      // Then record the safeword event
      cubit.recordSafewordEvent(
        safeword: safeword,
        scoreBefore: scoreBefore,
        scoreAfter: score,
        timestamp: safewordTime,
        timepoint: Duration(milliseconds: safewordTime.millisecondsSinceEpoch - startTime),
      );
    }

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
        message = "$safeword Score: ${score.toString()}";
        debugPrint('Setting safeword: $safeword');
        if (safewordColors.keys.contains(safeword)) {
          activeWords.add(safeword);
        } else {
          debugPrint("⚠️ safeword '$safeword' not in safewordColors keys!");
        }

        _currentGradient = getGradientForScore(score);

        // Clear active words after a delay
        Future.delayed(Duration(seconds: 2), () {
          if (!mounted) return; // Check in Future.delayed callback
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
          if (!mounted) return; // Check before setState
          setState(() {
            message =
                (score < maxScorePerMode(consentMode))
                    ? "Score: ${score.toString()}"
                    : (score > maxScorePerMode(consentMode)) ? "Score Beyond Ceiling!" : "Score At Ceiling!";
            activeWords.clear();
          });
        });
      });
    } else {
      // If not mounted, at least log the safeword detection
      debugPrint("Safeword detected but widget not mounted: $safeword, Score: $score");
    }
  }

  /// Initializes audio recording and other resources
  Future<void> _initializeAudio() async {
    safeword = "Green Light";
    await _recorder.openRecorder();
    if (!mounted) return; // Check after await
    setState(() {});
  }

  void showSafewordsDialog() {
    showDialog(
      context: context,
      builder: (_) => ActiveSafewordsDialog(activeWords: activeWords),
    );
  }

  Future<void> _initializeWizLights() async {
    // Skip Wiz light initialization if disabled
    if (!widget.enableWizLights) {
      debugPrint("Wiz lights disabled - skipping initialization");
      return;
    }
    
    try {
      await MulticastLockManager.acquire();
      // Request location permission if not already granted
      if (!await Permission.location.isGranted) {
        final status = await Permission.location.request();
        if (!status.isGranted) {
          debugPrint(
            "❌ Location permission denied. Cannot get WiFi broadcast address.",
          );
          return; // Don't proceed if permission is denied
        }
      }

      final info = NetworkInfo();
      final wifiName = await info.getWifiName();
      final wifiIP = await info.getWifiIP();
      if (!mounted) return; // Check after await
      final wifiBroadcast = await info.getWifiBroadcast();
      if (!mounted) return; // Check after await

      debugPrint("📡 WiFi Name: $wifiName");
      debugPrint("🌐 WiFi IP: $wifiIP");
      debugPrint("📡 Broadcast address (native): $wifiBroadcast");

      String broadcastAddress;

      if (wifiBroadcast != null) {
        broadcastAddress = wifiBroadcast;
      } else if (wifiIP != null) {
        // Manually compute the broadcast address by replacing the last octet with 255
        final parts = wifiIP.split('.');
        if (parts.length == 4) {
          broadcastAddress = '${parts[0]}.${parts[1]}.${parts[2]}.255';
          debugPrint("🛠 Computed broadcast address: $broadcastAddress");
        } else {
          broadcastAddress = "255.255.255.255";
          debugPrint(
            "⚠️ Could not compute broadcast address. Using 255.255.255.255 fallback.",
          );
        }
      } else {
        broadcastAddress = "255.255.255.255";
        debugPrint("⚠️ No IP address. Using 255.255.255.255 fallback.");
      }
      // ! Make sure to replace this with the computed broadcast address
      final lights = await findWizlights(broadcastSpace: "192.168.1.255");
      if (!mounted) return; // Check after await

      // if (mounted) { // This check is redundant due to the one above
      setState(() {
        wizLight = lights; // <-- safely set state after async calls
      });
      // }

      debugPrint("✅ Found ${wizLight.length} Wiz lights.");
      for (var light in lights) {
        debugPrint('💡 Found Wiz Light at ${light.ip} - MAC: ${light.mac}');
      }
    } catch (e) {
      debugPrint("❌ Error during Wiz light discovery: $e");
    }
  }

  Future<void> flashWizLightColor(
    int red,
    int green,
    int blue,
    int brightness,
    int milliseconds, {
    int pulseCount = 0,
  }) async {
    // Skip if Wiz lights are disabled
    if (!widget.enableWizLights) {
      return;
    }
    
    try {
      if (wizLight.isEmpty) {
        debugPrint('⚡ No Wiz lights found! Trying to re-scan...');
        final lights = await findWizlights(broadcastSpace: "192.168.1.255");
        if (!mounted) return; // Check after await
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
        "id": 1,
        "method": "setPilot",
        "params": {"r": red, "g": green, "b": blue, "dimming": brightness},
      };

      final dimPayload = {
        "id": 1,
        "method": "setPilot",
        "params": {
          "r": red,
          "g": green,
          "b": blue,
          "dimming": (brightness ~/ 3),
        },
      };

      List<int> restoreColor = [255, 255, 255, 0];
      int restoreBrightness = 50;

      final restoreColorPayload = {
        "id": 1,
        "method": "setPilot",
        "params": {
          "r": restoreColor[0],
          "g": restoreColor[1],
          "b": restoreColor[2],
          "dimming": restoreBrightness,
        },
      };

      final flashColorData = utf8.encode(jsonEncode(flashColorPayload));
      final dimColorData = utf8.encode(jsonEncode(dimPayload));
      final restoreColorData = utf8.encode(jsonEncode(restoreColorPayload));

      final sender = await UDP.bind(Endpoint.any());
      if (!mounted) return; // Check after await
      await Future.delayed(Duration(milliseconds: 50));
      if (!mounted) return; // Check after await

      debugPrint('🔵 Sending flash color packet...');
      if (pulseCount == 0) {
        await sender.send(
          flashColorData,
          Endpoint.broadcast(port: Port(38899)),
        );
      } else if (pulseCount > 0) {
        for (int i = 0; i < pulseCount; i++) {
          if (!mounted) return; // Check in loop
          await sender.send(
            flashColorData,
            Endpoint.broadcast(port: Port(38899)),
          );
          if (!mounted) return; // Check in loop
          await Future.delayed(Duration(milliseconds: milliseconds));
          if (!mounted) return; // Check in loop
          await sender.send(
            dimColorData,
            Endpoint.broadcast(port: Port(38899)),
          );
          if (!mounted) return; // Check in loop
          await Future.delayed(Duration(milliseconds: milliseconds));
        }
      }
      if (!mounted) return; // Check before final operations

      if (milliseconds > 0) {
        if (pulseCount == 0) {
          await Future.delayed(Duration(milliseconds: milliseconds));
          if (!mounted) return; // Check after await
        }
        // debugPrint('🔴 Restoring original color...');
        await sender.send(
          restoreColorData,
          Endpoint.broadcast(port: Port(38899)),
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
    _timer = Timer.periodic(Duration(seconds: 10), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      
      intervalCount++;
      _elapsedMillis = DateTime.now().millisecondsSinceEpoch - startTime;
      
      // Trigger actions at specific intervals (10s, 20s, 30s, 40s, 50s, 60s)
      if (intervalCount <= 6) {
        _performActionAtInterval(intervalCount * 10000);
      }
      
      // Cancel timer after 60 seconds
      if (intervalCount >= 6) {
        timer.cancel();
      }
    });
  }

  void _performActionAtInterval(int elapsedMillis) {
    if (!mounted) return;
    
    debugPrint(
      '⏰ Timer triggered at second: ${(elapsedMillis / 1000).round()}',
    );

    if (elapsedMillis == 10 * 60000) {
      _tts.speak("Fill up the foreplay!");
    } else if (elapsedMillis == 20 * 60000) {
      _tts.speak("If you start, start slowly");
    } else if (elapsedMillis == 30 * 60000) {
      _tts.speak("Bystander standing by");
    } else if (elapsedMillis == 40 * 60000) {
      _tts.speak("Champions");
    } else if (elapsedMillis == 50 * 60000) {
      _tts.speak("Tantric");
    } else if (elapsedMillis == 60 * 60000) {
      _tts.speak("Closing in 60 seconds. Feel free to extend.");
    }
  }

  @override
  void dispose() {
    // Cancel all async operations first
    _wakeWordSub?.cancel();
    _timer?.cancel();
    _yesYesDelayTimer?.cancel();
    
    // Close audio resources
    _recorder.closeRecorder();
    _player.closePlayer();
    
    // Disable wake lock
    WakelockPlus.disable();
    
    // Release multicast lock if Wiz lights were enabled
    if (widget.enableWizLights) {
      MulticastLockManager.release();
    }
    
    // Clear events between sessions
    wakewordEvents.clear();
    
    super.dispose();
  }

  Future<void> _showFastBystanderRecordingConsent() async {
    final result = await showDialog<Map<String, bool>>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            String userChoice = 'Agree'; // Default to Agree
            String partnerChoice = 'Agree'; // Default to Agree
            
            return AlertDialog(
              title: Column(
                children: [
                  const AdamEveAvatars(
                    size: 50,
                    showLabels: false,
                    animate: true,
                    showTogether: true
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Automated Recording Consent',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'We need both users to agree to automated recordings in the event of conflict.',
                    style: TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  
                  // User consent selector
                  const Text(
                    'Me:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setDialogState(() {
                              userChoice = 'Agree';
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: userChoice == 'Agree' ? Colors.green : Colors.grey.shade300,
                            foregroundColor: userChoice == 'Agree' ? Colors.white : Colors.black,
                            elevation: userChoice == 'Agree' ? 4 : 1,
                          ),
                          child: const Text('Agree'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setDialogState(() {
                              userChoice = 'Decline';
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: userChoice == 'Decline' ? Colors.red : Colors.grey.shade300,
                            foregroundColor: userChoice == 'Decline' ? Colors.white : Colors.black,
                            elevation: userChoice == 'Decline' ? 4 : 1,
                          ),
                          child: const Text('Decline'),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Partner consent selector
                  const Text(
                    'My Partner:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setDialogState(() {
                              partnerChoice = 'Agree';
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: partnerChoice == 'Agree' ? Colors.green : Colors.grey.shade300,
                            foregroundColor: partnerChoice == 'Agree' ? Colors.white : Colors.black,
                            elevation: partnerChoice == 'Agree' ? 4 : 1,
                          ),
                          child: const Text('Agree'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setDialogState(() {
                              partnerChoice = 'Decline';
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: partnerChoice == 'Decline' ? Colors.red : Colors.grey.shade300,
                            foregroundColor: partnerChoice == 'Decline' ? Colors.white : Colors.black,
                            elevation: partnerChoice == 'Decline' ? 4 : 1,
                          ),
                          child: const Text('Decline'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(null);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade600,
                  ),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop({
                      'userAgreed': userChoice == 'Agree',
                      'partnerAgreed': partnerChoice == 'Agree',
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text('Continue', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      // Store consent state for later checking
      _userAgreedToRecording = result['userAgreed']!;
      _partnerAgreedToRecording = result['partnerAgreed']!;
      
      // Save consents to database
      await _saveRecordingConsents(_userAgreedToRecording, _partnerAgreedToRecording);
      
      setState(() {
        _hasShownFastBystanderConsent = true;
      });
    } else {
      // User cancelled, navigate back
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  /// Save recording consents to the database for this session
  Future<void> _saveRecordingConsents(bool userConsent, bool partnerConsent) async {
    try {
      final database = await SaferYesDatabase.instance;
      
      // Capture cubit state before async operations
      final cubit = context.read<ConsentSessionCubit>();
      final currentState = cubit.state;
      
      if (currentState is! ConsentSessionActive) {
        debugPrint('[Warning] Cannot save recording consents - no active session');
        return;
      }

      final timestamp = DateTime.now();
      
      // Save user consent
      final userConsentRecord = UserConsentsCompanion.insert(
        consentId: 'recording_consent_user_${timestamp.millisecondsSinceEpoch}',
        userId: currentState.userId,
        documentId: 'fast_bystander_recording_consent_v1',
        action: userConsent ? 'ACCEPTED' : 'DECLINED',
        timestamp: timestamp,
        method: 'CHECKBOX',
        deviceInfo: const drift.Value('Flutter Mobile App - Fast Bystander Mode'),
      );
      
      // Save partner consent (on behalf of partner for this session)
      final partnerConsentRecord = UserConsentsCompanion.insert(
        consentId: 'recording_consent_partner_${timestamp.millisecondsSinceEpoch}',
        userId: '${currentState.userId}_partner', // Mark as partner consent
        documentId: 'fast_bystander_recording_consent_v1',
        action: partnerConsent ? 'ACCEPTED' : 'DECLINED',
        timestamp: timestamp,
        method: 'CHECKBOX',
        deviceInfo: const drift.Value('Flutter Mobile App - Fast Bystander Mode (Partner)'),
      );
      
      // Convert companions to entities before inserting
      final userConsentEntity = UserConsent(
        consentId: userConsentRecord.consentId.value,
        userId: userConsentRecord.userId.value,
        documentId: userConsentRecord.documentId.value,
        action: userConsentRecord.action.value,
        timestamp: userConsentRecord.timestamp.value,
        ipAddress: null,
        deviceId: null,
        deviceInfo: userConsentRecord.deviceInfo.value,
        locationLat: null,
        locationLon: null,
        method: userConsentRecord.method.value,
        serverConsentId: null,
        syncStatus: 'PENDING',
        syncAttempts: 0,
        lastSyncAttempt: null,
        syncError: null,
        createdAtLocal: timestamp,
      );
      
      final partnerConsentEntity = UserConsent(
        consentId: partnerConsentRecord.consentId.value,
        userId: partnerConsentRecord.userId.value,
        documentId: partnerConsentRecord.documentId.value,
        action: partnerConsentRecord.action.value,
        timestamp: partnerConsentRecord.timestamp.value,
        ipAddress: null,
        deviceId: null,
        deviceInfo: partnerConsentRecord.deviceInfo.value,
        locationLat: null,
        locationLon: null,
        method: partnerConsentRecord.method.value,
        serverConsentId: null,
        syncStatus: 'PENDING',
        syncAttempts: 0,
        lastSyncAttempt: null,
        syncError: null,
        createdAtLocal: timestamp,
      );
      
      await database.insertUserConsent(userConsentEntity);
      await database.insertUserConsent(partnerConsentEntity);
      
      // Add session note about recording consent
      await database.customStatement(
        'UPDATE consent_sessions SET notes = ? WHERE session_id = ?',
        ['Recording consent: User=${userConsent ? "ACCEPTED" : "DECLINED"}, Partner=${partnerConsent ? "ACCEPTED" : "DECLINED"}', currentState.sessionId]
      );
      
      debugPrint('[ConsentSession] Recording consents saved: User=$userConsent, Partner=$partnerConsent');
    } catch (e) {
      debugPrint('[Error] Failed to save recording consents: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ConsentSessionCubit, ConsentSessionState>(
      listener: (context, state) {
        // Update local state when cubit state changes
        if (state is ConsentSessionActive) {
          if (mounted) {
            setState(() {
              score = state.currentScore;
              sessionLow = state.sessionLow;
              _isConflictRecording = state.isConflictRecording;
              conflictRecordings = state.conflictRecordings;
              _sessionId = state.sessionId;
            });
          }
        }
      },
      child: PopScope(
        canPop: false,
        child: BaseScaffold(
        title: "$consentMode Mode",
        canGoBack: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 500),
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
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: 15),
                          // Adam & Eve avatars for all modes
                          const AdamEveAvatars(
                            size: 100,
                            showLabels: false,
                            animate: true,
                            showTogether: true,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "Adam & Eve are refereeing",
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
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              message,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              "Listening for:",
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
                            child: Text("Active Safewords"),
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
                                  debugPrint('[ListeningScreen] Stop Session button pressed');
                                  
                                  // Capture the cubit reference before showing dialog
                                  final cubit = context.read<ConsentSessionCubit>();
                                  debugPrint('[ListeningScreen] Cubit captured: ${cubit.state}');
                                  
                                  // Show confirmation dialog
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext dialogContext) {
                                      return AlertDialog(
                                        title: Text('End consent session?'),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(dialogContext).pop(); // Close dialog
                                            },
                                            child: Text('No'),
                                          ),
                                          TextButton(
                                            onPressed: () async {
                                              debugPrint('[ListeningScreen] Yes button pressed in dialog');
                                              Navigator.of(dialogContext).pop(); // Close dialog
                                              
                                              // Store navigator reference before async operation
                                              final navigator = Navigator.of(context);
                                              
                                              // End the session using the cubit
                                              debugPrint('[ListeningScreen] Ending session...');
                                              await cubit.endSession();
                                              debugPrint('[ListeningScreen] Session ended, state: ${cubit.state}');
                                              
                                              if (!mounted) return; // Check if widget is still mounted
                                              
                                              // Navigate to session summary with cubit state
                                              final cubitState = cubit.state;
                                              if (cubitState is ConsentSessionEnded) {
                                                debugPrint('[ListeningScreen] Navigating to session summary');
                                                navigator.pushReplacementNamed(
                                                  '/sessionSummary',
                                                  arguments: {
                                                    'eventScore': cubitState.finalScore,
                                                    'initialScore': cubitState.initialScore,
                                                    'sessionLow': cubitState.sessionLow,
                                                    'safewordEvents': cubitState.safewordEvents
                                                        .map((e) => {
                                                          'safeword': e.safeword,
                                                          'timestamp': e.timestamp.toIso8601String(),
                                                          'timepoint': e.timepoint.inSeconds,
                                                          'scoreBefore': e.scoreBefore,
                                                          'score': e.score,
                                                          'sessionId': e.sessionId,
                                                        })
                                                        .toList(),
                                                    'elapsedTime': cubitState.duration.inMilliseconds,
                                                    'eventEndTime': DateTime.now(),
                                                    'consentSessionId': cubitState.sessionId,
                                                    'conflictRecordings': cubitState.conflictRecordings,
                                                    'consentMode': cubitState.consentMode,
                                                    'practiceMode': cubitState.practiceMode,
                                                  },
                                                );
                                              } else {
                                                debugPrint('[ListeningScreen] WARNING: State is not ConsentSessionEnded: ${cubitState.runtimeType}');
                                              }
                                            },
                                            child: Text('Yes'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  textStyle: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  side: BorderSide(color: Colors.white, width: 2),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: const Text('Stop Session'),
                              ),
                              _isConflictRecording
                                  ? ElevatedButton.icon(
                                      icon: const Icon(Icons.stop, size: 20),
                                      label: const Text('Stop Recording'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        textStyle: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                      ),
                                      onPressed: _endconflictRecording,
                                    )
                                  : ElevatedButton.icon(
                                      icon: const Icon(
                                        Icons.fiber_manual_record,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                      label: const Text('Start Recording'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        textStyle: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        side: BorderSide(color: Colors.white, width: 2),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                      ),
                                      onPressed: _startConflictRecording,
                                    ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pushReplacementNamed(
                                    '/emergency',
                                    arguments: {
                                      "consentMode": consentMode,
                                      "practiceMode": practiceMode,
                                    },
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade400,
                                  textStyle: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                child: Text("Emergency Support"),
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
                                ...conflictRecordings.map((path) {
                                  final filename = path.split('/').last;
                                  final isPlaying =
                                      _isPlayingMap[path] ?? false;
                                  return Card(
                                    child: ListTile(
                                      leading: IconButton(
                                        icon: Icon(
                                          isPlaying
                                              ? Icons.stop
                                              : Icons.play_arrow,
                                        ),
                                        onPressed:
                                            () => _playConflictRecording(path),
                                      ),
                                      title: Text(filename),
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
            );
          },
        ),
        ),
      ),
    );
  }
}

// Only export this for test access
@visibleForTesting
typedef ListeningScreenHomeState = _ListeningScreenHomeContentState;