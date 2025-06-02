import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io' show Platform;
import 'package:saferyes/service/wakeword_manager.dart';
import 'package:permission_handler/permission_handler.dart';

class SafewordRefresherScreen extends StatefulWidget {
  final String consentMode;
  final bool practiceMode;
  const SafewordRefresherScreen({
    super.key,
    required this.consentMode,
    required this.practiceMode,
  });

  @override
  State<SafewordRefresherScreen> createState() =>
      _SafewordRefresherScreenState();
}

class _SafewordRefresherScreenState extends State<SafewordRefresherScreen> {
  bool _listening = false;
  bool _hasMicrophonePermission = false;
  bool _hasSystemAlertPermission = false;
  bool _hasRecordingPermission = false;
  bool _checkingPermissions = true;
  bool _hasShownRecordingConsent = false;
  final Set<String> _detectedSafewords = {};
  StreamSubscription<String>? _wakeWordSub;
  final Map<String, Map<String, dynamic>> _validSafewords = {
    'game_on': {'label': 'Game on!', 'color': Colors.green, 'type': 'positive'},
    'yes_yes': {'label': 'Yes Yes!', 'color': Colors.green.shade700, 'type': 'positive'},
    'yes_yes_yes': {'label': 'Yes Yes Yes!', 'color': Colors.green.shade900, 'type': 'positive'},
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
    'timeout': {'label': 'Timeout', 'color': Colors.amber, 'type': 'yellow'},
    'yellow_light': {
      'label': 'Yellow Light',
      'color': Colors.yellow.shade700,
      'type': 'yellow',
    },
    'red_light': {'label': 'Red Light', 'color': Colors.red, 'type': 'red'},
  //  'uag': {'label': 'UAG Stop', 'color': Colors.redAccent, 'type': 'red'},
    'red_flag': {
      'label': 'Red Flag',
      'color': Color(0xFFFF6347),
      'type': 'red',
    },
    'code_red': {
      'label': 'Code Red',
      'color': Color(0xFFFF6347),
      'type': 'red',
    },
    'drop_and_roll': {
      'label': 'Drop and Roll',
      'color': Color(0xFFFF6347),
      'type': 'red',
    },
  };

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    // Check microphone, system alert window, and recording permissions
    final microphoneStatus = await Permission.microphone.status;
    final systemAlertStatus = await Permission.systemAlertWindow.status;
    
    // On iOS, microphone permission covers recording. On Android, we need both.
    final recordingStatus = Platform.isIOS
        ? microphoneStatus 
        : await Permission.audio.status;
    
    bool micGranted = microphoneStatus.isGranted;
    bool alertGranted = systemAlertStatus.isGranted;
    bool recordGranted = recordingStatus.isGranted;
    
    // If permissions not granted, request them
    if (!micGranted) {
      final micResult = await Permission.microphone.request();
      micGranted = micResult.isGranted;
    }
    
    if (!alertGranted) {
      final alertResult = await Permission.systemAlertWindow.request();
      alertGranted = alertResult.isGranted;
    }
    
    if (!recordGranted && Platform.isAndroid) {
      final recordResult = await Permission.audio.request();
      recordGranted = recordResult.isGranted;
    } else if (Platform.isIOS) {
      // On iOS, recording permission is same as microphone
      recordGranted = micGranted;
    }
    
    setState(() {
      _hasMicrophonePermission = micGranted;
      _hasSystemAlertPermission = alertGranted;
      _hasRecordingPermission = recordGranted;
      _checkingPermissions = false;
    });
    
    // Check if all permissions are granted
    if (micGranted && alertGranted && recordGranted) {
      // For Instant Bystander mode, show recording consent dialog first
      if (widget.consentMode == "Instant Bystander" && !_hasShownRecordingConsent) {
        _showInstantBystanderRecordingConsent();
      } else {
        _startListening();
      }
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
      builder: (BuildContext context) {
        return AlertDialog(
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
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'SaferYes needs these permissions to:',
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
                        'Tap "Open Settings" and enable the permissions',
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
        );
      },
    );

    if (shouldOpenSettings == true) {
      await openAppSettings();
      // Re-check permissions after returning from settings
      _checkPermissions();
    } else {
      // User cancelled, navigate back
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _showInstantBystanderRecordingConsent() async {
    final bool? consent = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.favorite, color: Colors.pinkAccent, size: 28),
              SizedBox(width: 8),
              Expanded(
                child: Text('Your Safety Superhero is Ready! 🦸‍♀️'),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '✨ Welcome to Instant Bystander mode! ✨',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurpleAccent,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'We\'re here to keep your fun times fun and your boundaries respected! 🎉',
                  style: TextStyle(fontSize: 15),
                ),
                const SizedBox(height: 12),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('💛 ', style: TextStyle(fontSize: 18)),
                    Expanded(
                      child: Text(
                        'If things get a little "Yellow Light" or need a pause, your safety sidekick will start recording - like having a responsible friend who\'s got your back!',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🔒 ', style: TextStyle(fontSize: 18)),
                    Expanded(
                      child: Text(
                        'Everything stays super private - these recordings are your personal safety net, only there if you need them.',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🌟 ', style: TextStyle(fontSize: 18)),
                    Expanded(
                      child: Text(
                        'Think of it as consent O - everyone stays protected while having an amazing time!',
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.purple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '💜 Pro tip: This awesome safety feature is usually part of the Ground Rules chat, but since you\'re jumping straight into the action with Instant mode, we just need a quick "Yes!" from you!',
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.grey.shade600,
              ),
              child: const Text('Maybe Later'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Yes, I\'m In!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(width: 4),
                  Icon(Icons.check_circle, size: 20),
                ],
              ),
            ),
          ],
        );
      },
    );

    if (consent == true) {
      setState(() {
        _hasShownRecordingConsent = true;
      });
      _startListening();
    } else {
      // User didn't consent, navigate back
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  String _getPermissionMessage() {
    List<String> missing = [];
    
    if (!_hasMicrophonePermission) {
      missing.add('Microphone');
    }
    if (!_hasSystemAlertPermission) {
      missing.add('Display Over Other Apps');
    }
    if (!_hasRecordingPermission) {
      missing.add('Audio Recording');
    }
    
    if (missing.isEmpty) {
      return '';
    } else if (missing.length == 1) {
      return '${missing[0]} permission is required';
    } else if (missing.length == 2) {
      return '${missing[0]} and ${missing[1]} permissions are required';
    } else {
      return '${missing[0]}, ${missing[1]}, and ${missing[2]} permissions are required';
    }
  }

  void _startListening() async {
    setState(() {
      _listening = true;
      _detectedSafewords.clear();
    });
    _wakeWordSub = WakeWordManager().wakeWordStream.listen((wakeWord) {
      final normalized = wakeWord
          .trim()
          .toLowerCase()
          .replaceAll(' ', '_')
          .replaceAll('!', '')
          .replaceAll('"', '');
      if (_validSafewords.containsKey(normalized)) {
        if (!_detectedSafewords.contains(normalized)) {
          // Get the type of the new safeword
          final newType = _validSafewords[normalized]?['type'];
          // Get types of already detected safewords
          final detectedTypes = _detectedSafewords
              .map((s) => _validSafewords[s]?['type'])
              .where((t) => t != null)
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
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Safeword "${_validSafewords[normalized]?['label']}" detected!',
                ),
                duration: const Duration(seconds: 2),
              ),
            );
          } else {
            if (!mounted) {
              return;
            }
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Try a safeword of a different color',
                ),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _wakeWordSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Safeword Refresher'),
        backgroundColor: Colors.deepPurpleAccent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                _SafewordCard(
                  title: '“Yes Yes” & “Yes Yes Yes”',
                  subtitle: 'Enthusiastic and Orgasmic Yes',
                  description:
                      'Use “Yes Yes” for enthusiastic consent and “Yes Yes Yes” for orgasmic consent. Enthusiastic communication is sexy and clear!',
                  icon: Icons.favorite,
                  color: Colors.pinkAccent,
                ),
                _SafewordCard(
                  title: 'Safeword Stop Light',
                  subtitle: '“Green Light“, “Yellow Light“, “Red Light“',
                  description:
                      '“Green Light” = Go!\n“Yellow Light” = Slow down, check in.\n“Red Light” = Stop immediately.',
                  icon: Icons.traffic,
                  color: Colors.green,
                ),
                _SafewordCard(
                  title: '“Timeout“',
                  subtitle: 'Pause & Talk',
                  description:
                      'Say “Timeout“ to pause everything. There is no score change—just take your time to talk and reconnect.',
                  icon: Icons.pause_circle_filled,
                  color: Colors.amber,
                ),
                _SafewordCard(
                  title: '“Code Red“ or “Drop and Roll“',
                  subtitle: 'Emergency Stop',
                  description:
                      'Say “Code Red“ or “Drop and Roll“ for an emergency stop. All action must stop immediately, no questions asked. If you hear Drop and Roll, drop out of bed, get dressed, and get ready to go.',
                  icon: Icons.warning,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 24),
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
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
                                  (entry) => Chip(
                                    label: Text(
                                      entry.value['label'],
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    backgroundColor:
                                        (entry.value['color'] as Color)
                                            .withAlpha((0.18 * 255).round()),
                                    labelStyle: TextStyle(
                                      color: entry.value['color'],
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
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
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
                          : (!_hasMicrophonePermission || !_hasSystemAlertPermission || !_hasRecordingPermission)
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  !_hasMicrophonePermission ? Icons.mic_off : Icons.warning,
                                  color: Colors.grey,
                                  size: 28,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Waiting for permissions...',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            )
                          : _detectedSafewords.length >= 2
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 32,
                                ),
                                const SizedBox(width: 10),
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
                                Icon(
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
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(
                                  Icons.mic_off,
                                  color: Colors.grey,
                                  size: 28,
                                ),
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
                          vertical: 22.0,
                          horizontal: 12.0,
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
                    if (!_listening && _detectedSafewords.length < 2 && _hasMicrophonePermission && _hasSystemAlertPermission && _hasRecordingPermission)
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
                          (safewordKey) => Chip(
                            label: Text(
                              _validSafewords[safewordKey]?['label'] ??
                                  safewordKey,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            backgroundColor:
                                (_validSafewords[safewordKey]?['color']
                                        as Color?)
                                    ?.withAlpha((0.18 * 255).round()) ??
                                Colors.grey.shade100,
                            labelStyle: TextStyle(
                              color:
                                  _validSafewords[safewordKey]?['color'] ??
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
}

class _SafewordCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final Color color;

  const _SafewordCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.color,
    // super.key, // Removed unused key parameter
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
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
}
