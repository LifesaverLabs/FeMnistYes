// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:io' show Platform;

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

// Project imports:
import 'package:steadyyes/presentation/widgets/adam_eve_avatars.dart';
import 'package:steadyyes/service/sherpa_onnx_service.dart';

class SafewordRefresherScreen extends StatefulWidget {
  const SafewordRefresherScreen({
    required this.consentMode,
    required this.practiceMode,
    super.key,
  });
  final String consentMode;
  final bool practiceMode;

  @override
  State<SafewordRefresherScreen> createState() =>
      _SafewordRefresherScreenState();
}

class _SafewordRefresherScreenState extends State<SafewordRefresherScreen> {
  bool _listening = false;
  bool _hasMicrophonePermission = false;
  bool _hasSystemAlertPermission = false;
  bool _checkingPermissions = true;
  final Set<String> _detectedSafewords = {};
  StreamSubscription<String>? _wakeWordSub;

  // Sherpa integration
  final SherpaOnnxService _sherpaService = SherpaOnnxService();
  StreamSubscription<PhraseDetection>? _phraseSub;
  bool _usingSherpa = false;

  // Audio recorder for Sherpa
  final AudioRecorder _audioRecorder = AudioRecorder();

  final Map<String, Map<String, dynamic>> _validSafewords = {
    'game_on': {'label': 'Game on!', 'color': Colors.green, 'type': 'positive'},
    'yes_yes': {
      'label': 'Yes Yes!',
      'color': Colors.green.shade700,
      'type': 'positive',
    },
    'yes_yes_yes': {
      'label': 'Yes Yes Yes!',
      'color': Colors.green.shade900,
      'type': 'positive',
    },
    /*
    'nailing_it': {
      'label': 'Nailing it!',
      'color': Colors.green.shade900,
      'type': 'positive',
    },
*/
    'green_light': {
      'label': 'Green Light',
      'color': Colors.green,
      'type': 'positive',
    },
    //    'timeout': {'label': 'Timeout', 'color': Colors.amber, 'type': 'yellow'},
    'yellow_light': {
      'label': 'Yellow Light',
      'color': Colors.yellow.shade700,
      'type': 'yellow',
    },
    'red_light': {'label': 'Red Light', 'color': Colors.red, 'type': 'red'},
    //  'uag': {'label': 'UAG Stop', 'color': Colors.redAccent, 'type': 'red'},
    'red_flag': {
      'label': 'Red Flag',
      'color': const Color(0xFFFF6347),
      'type': 'red',
    },
    'code_red': {
      'label': 'Code Red',
      'color': const Color(0xFFFF6347),
      'type': 'red',
    },
    /*
    'drop_and_roll': {
      'label': 'Drop and Roll',
      'color': Color(0xFFFF6347),
      'type': 'red',
    },
*/
  };

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    // Check microphone permission
    final microphoneStatus = await Permission.microphone.status;
    bool micGranted = microphoneStatus.isGranted;

    // Only check system alert window permission on Android
    bool alertGranted = true; // Default to true for iOS
    if (Platform.isAndroid) {
      final systemAlertStatus = await Permission.systemAlertWindow.status;
      alertGranted = systemAlertStatus.isGranted;
    }

    // If permissions not granted, request them
    if (!micGranted) {
      final micResult = await Permission.microphone.request();
      micGranted = micResult.isGranted;
    }

    if (Platform.isAndroid && !alertGranted) {
      final alertResult = await Permission.systemAlertWindow.request();
      alertGranted = alertResult.isGranted;
    }

    setState(() {
      _hasMicrophonePermission = micGranted;
      _hasSystemAlertPermission = alertGranted;
      _checkingPermissions = false;
    });

    // Check if all permissions are granted
    if (micGranted && alertGranted) {
      unawaited(_startListening());
    } else {
      // Show permissions dialog if any permission is missing
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showPermissionsDialog();
      });
    }
  }

  Future<void> _showPermissionsDialog() async {
    final String message = _getPermissionMessage();

    final bool? shouldOpenSettings = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (final BuildContext context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock_open, color: Colors.deepPurpleAccent, size: 24),
            SizedBox(width: 8),
            Text('Permission Check'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 16),
            const Text(
              'Steady Yes needs these permissions to:',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.mic, size: 18, color: Colors.deepPurpleAccent),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Listen for safewords to keep everyone safe',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield, size: 18, color: Colors.deepPurpleAccent),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Provide protection when you need it most',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Tap 'Open Settings' and enable the permissions",
                      style: TextStyle(fontSize: 13, color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(false);
            },
            child: const Text('Maybe Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(true);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurpleAccent,
            ),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );

    if (shouldOpenSettings ?? false) {
      await openAppSettings();
      // Re-check permissions after returning from settings
      unawaited(_checkPermissions());
    } else {
      // User cancelled, navigate back
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  String _getPermissionMessage() {
    final List<String> missing = [];

    if (!_hasMicrophonePermission) {
      missing.add('Microphone');
    }
    if (Platform.isAndroid && !_hasSystemAlertPermission) {
      missing.add('Display Over Other Apps');
    }

    if (missing.isEmpty) {
      return '';
    } else if (missing.length == 1) {
      return '${missing[0]} permission is required';
    } else {
      return '${missing[0]} and ${missing[1]} permissions are required';
    }
  }

  Future<void> _startListening() async {
    setState(() {
      _listening = true;
      _detectedSafewords.clear();
    });

    // Wait for Sherpa service to initialize if needed
    if (!_sherpaService.isInitialized) {
      debugPrint(
        '[SafewordRefresher] Waiting for SherpaOnnxService to initialize...',
      );

      // Show loading state while waiting
      setState(() {
        _listening = false; // Temporarily set to false to show loading
      });

      // Poll for initialization (max 10 seconds)
      int attempts = 0;
      while (!_sherpaService.isInitialized && attempts < 20) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        attempts++;
      }

      if (!_sherpaService.isInitialized) {
        debugPrint(
          '[SafewordRefresher] SherpaOnnxService failed to initialize',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "We'll be ready momentarily! Give us just a sec to warm up.",
              ),
              duration: Duration(seconds: 3),
            ),
          );
          Navigator.of(context).pop();
        }
        return;
      }

      setState(() {
        _listening = true; // Re-enable now that service is ready
      });
    }

    debugPrint('[SafewordRefresher] Using SherpaOnnxService for detection');
    _usingSherpa = true;

    try {
      // Start listening with Sherpa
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
        debugPrint('[SafewordRefresher] Audio chunk: ${data.length} bytes');
        _sherpaService.processAudioBuffer(data, 16000);
      });

      // Subscribe to phrase detections
      _phraseSub = _sherpaService.detectionStream.listen((final detection) {
        _handlePhraseDetection(detection.phrase, detection.speakerId);
      });
    } catch (e) {
      debugPrint('[SafewordRefresher] Error starting audio: $e');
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

  void _handlePhraseDetection(final String phrase, final String? speakerId) {
    final normalized = phrase
        .trim()
        .toLowerCase()
        .replaceAll(' ', '_')
        .replaceAll('!', '')
        .replaceAll('"', '');

    _processDetectedSafeword(normalized, speakerId: speakerId);
  }

  void _processDetectedSafeword(
    final String normalized, {
    final String? speakerId,
  }) {
    if (_validSafewords.containsKey(normalized)) {
      if (!_detectedSafewords.contains(normalized)) {
        // Get the type of the new safeword
        final newType = _validSafewords[normalized]?['type'];
        // Get types of already detected safewords
        final detectedTypes = _detectedSafewords
            .map((final s) => _validSafewords[s]?['type'])
            .where((final t) => t != null)
            .toSet();
        // Only add if no existing safeword has the same type
        if (!detectedTypes.contains(newType)) {
          setState(() {
            _detectedSafewords.add(normalized);
            if (_detectedSafewords.length >= 2) {
              _listening = false;
            }
          });
          if (!mounted) {
            return;
          }

          final speakerInfo = speakerId != null ? ' (Speaker: $speakerId)' : '';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Safeword "${_validSafewords[normalized]?['label']}" detected!$speakerInfo',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        } else {
          if (!mounted) {
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Try a safeword of a different color'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _wakeWordSub?.cancel();
    _phraseSub?.cancel();
    if (_usingSherpa && _sherpaService.isListening) {
      _audioRecorder.stop();
      _sherpaService.stopListening();
    }
    // Clear transcription buffer to prevent stale data on next visit
    _sherpaService.clearTranscriptionBuffer();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    appBar: AppBar(
      title: const Text('Safeword Refresher'),
      backgroundColor: Colors.deepPurpleAccent,
      elevation: 0,
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Adam & Eve Header
              if (widget.consentMode == 'Fast Bystander') ...[
                const AdamEveAvatars(size: 80, showLabels: true),
                const SizedBox(height: 16),
                Text(
                  'Adam & Eve are ready to help!',
                  style: GoogleFonts.rubik(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.deepPurple,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
              ],
              const Text(
                'The Most Important Safewords',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const _SafewordCard(
                title: '“Yes Yes” & “Yes Yes Yes”',
                subtitle: 'Enthusiastic and Orgasmic Yes',
                description:
                    'Use “Yes Yes” for enthusiastic consent and “Yes Yes Yes” for orgasmic consent. Enthusiastic communication is sexy and clear!',
                icon: Icons.favorite,
                color: Colors.pinkAccent,
              ),
              const _SafewordCard(
                title: 'Green Light',
                subtitle: 'Stop Light Safewords',
                description:
                    '“Green Light” = Go!\n“Yellow Light” = Slow down, stop, check in.\n“Red Light” = Stop immediately.',
                icon: Icons.traffic,
                color: Colors.green,
              ),
              const _SafewordCard(
                title: '“Yellow Light“',
                subtitle: 'Pause & Talk',
                description:
                    'Say “Yellow Light“ to pause everything. Out of an abundance of caution, we will start a conflict recording; if you want to resume, say “Green Light and the recording will automatically stop“.',
                icon: Icons.pause_circle_filled,
                color: Colors.amber,
              ),
              const _SafewordCard(
                title: '"Red Light", "Code Red", or "Red Flag"',
                subtitle: 'Emergency Stop Safewords',
                description:
                    'Say these safewords for an emergency stop. All action must stop immediately, no questions asked.',
                icon: Icons.warning,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 24),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Say two different types of safewords to continue:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.deepPurpleAccent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _validSafewords.entries
                              .map(
                                (final entry) => Chip(
                                  label: Text(
                                    entry.value['label'] as String,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  backgroundColor:
                                      (entry.value['color'] as Color).withAlpha(
                                        (0.18 * 255).round(),
                                      ),
                                  labelStyle: TextStyle(
                                    color: entry.value['color'] as Color,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: _checkingPermissions
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(width: 10),
                              Text(
                                'Checking permissions...',
                                style: TextStyle(
                                  color: Colors.deepPurpleAccent,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          )
                        : (!_hasMicrophonePermission ||
                              (Platform.isAndroid &&
                                  !_hasSystemAlertPermission))
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                !_hasMicrophonePermission
                                    ? Icons.mic_off
                                    : Icons.warning,
                                color: Colors.grey,
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Waiting for permissions...',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          )
                        : _detectedSafewords.length >= 2
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 32,
                              ),
                              SizedBox(width: 10),
                              Wrap(
                                children: [
                                  Text(
                                    'Two different safewords detected!',
                                    style: TextStyle(
                                      color: Colors.green,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : _listening
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.mic,
                                color: Colors.deepPurpleAccent,
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                _detectedSafewords.isEmpty
                                    ? 'Listening for a safeword...'
                                    : _detectedSafewords.length == 1
                                    ? 'Say a second type of safeword...'
                                    : '',
                                style: const TextStyle(
                                  color: Colors.deepPurpleAccent,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.mic_off, color: Colors.grey, size: 28),
                              SizedBox(width: 10),
                              Text(
                                'Tap to retry listening',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _detectedSafewords.length >= 2
                          ? Colors.deepPurpleAccent
                          : Colors.grey,
                      padding: const EdgeInsets.symmetric(
                        vertical: 22,
                        horizontal: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: _detectedSafewords.length >= 2
                        ? () {
                            Navigator.of(context).pushReplacementNamed(
                              '/listening',
                              arguments: {
                                'consentMode': widget.consentMode,
                                'practiceMode': widget.practiceMode,
                              },
                            );
                          }
                        : null,
                    child: Text(
                      _detectedSafewords.length >= 2
                          ? 'Continue'
                          : _detectedSafewords.length == 1
                          ? 'Say a second safeword of a different type...'
                          : 'Say two safewords of different types to continue',
                    ),
                  ),
                  if (!_listening &&
                      _detectedSafewords.length < 2 &&
                      _hasMicrophonePermission &&
                      (Platform.isIOS || _hasSystemAlertPermission))
                    TextButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry Listening'),
                      onPressed: _startListening,
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _detectedSafewords
                      .map(
                        (final safewordKey) => Chip(
                          label: Text(
                            (_validSafewords[safewordKey]?['label']
                                    as String?) ??
                                safewordKey,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          backgroundColor:
                              (_validSafewords[safewordKey]?['color'] as Color?)
                                  ?.withAlpha((0.18 * 255).round()) ??
                              Colors.grey.shade100,
                          labelStyle: TextStyle(
                            color:
                                (_validSafewords[safewordKey]?['color']
                                    as Color?) ??
                                Colors.black,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SafewordCard extends StatelessWidget {
  const _SafewordCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.color,
    // super.key, // Removed unused key parameter
  });
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color color;

  @override
  Widget build(final BuildContext context) => Card(
    elevation: 4,
    margin: const EdgeInsets.symmetric(vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withAlpha((0.15 * 255).round()),
            child: Icon(icon, color: color, size: 36),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: color.withAlpha((0.7 * 255).round()),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(fontSize: 15, color: Colors.black87),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
