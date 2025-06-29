// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/service/secret_manager.dart';

class EmergencyHomeScreen extends StatefulWidget {
  const EmergencyHomeScreen({
    required this.consentMode,
    required this.practiceMode,
    required this.initialScore,
    required this.eventScore,
    super.key,
  });
  final String consentMode;
  final bool practiceMode;
  final int initialScore;
  final int eventScore;

  @override
  State<EmergencyHomeScreen> createState() => _EmergencyHomeScreenState();
}

class _EmergencyHomeScreenState extends State<EmergencyHomeScreen> {
  late String consentMode;
  late bool practiceMode;
  late int initialScore;
  late int eventScore;

  String? noonLightSecret;
  String? responseBody;

  String whatHappened = '';
  String emergencyStatus = 'Active emergency - Reaching out for help';

  bool isRecording = false;
  bool incidentIsSafe = false;

  final FlutterTts _tts = FlutterTts();
  final record = AudioRecorder();

  final _whatHappenedController = TextEditingController();

  @override
  void initState() {
    super.initState();
    consentMode = widget.consentMode;
    practiceMode = widget.practiceMode;
    initialScore = widget.initialScore;
    eventScore = widget.eventScore;
    _loadSecretAndCallApi();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.5);
    _tts.setVolume(1);
    _tts.setPitch(1);
    _tts.speak(
      "We understand you're in a likely emergency. The score is $eventScore, which is too low. We'll call out to emergency services and start recording in 10 seconds. If you want to cancel the emergency, use your PIN code to mark this as safe.",
    );
    _startRecordingOnDelay(18);
    _scheduleEmergencyCall();
  }

  @override
  Future<void> dispose() async {
    _whatHappenedController.dispose();
    await _tts.stop();
    await _stopRecording();
    unawaited(record.dispose());
    super.dispose();
  }

  Future<void> _scheduleEmergencyCall() async {
    // Schedule the emergency call here
    // This is a placeholder for the actual implementation
    debugPrint('Scheduling emergency call');
    await Future<void>.delayed(const Duration(seconds: 30));
    if (!incidentIsSafe) {
      await _tts.speak('Emergency call started.');
      debugPrint('Emergency call started');
    }
  }

  Future<void> _startRecording() async {
    try {
      // Get the app's documents directory
      final directory = await getApplicationDocumentsDirectory();

      // Create the 'SteadyYesEmergencyRecording' directory if it doesn't exist
      final recordingDirectory = Directory(
        '${directory.path}/SteadyYesEmergencyRecording',
      );
      if (!recordingDirectory.existsSync()) {
        await recordingDirectory.create(recursive: true);
      }

      // Format the file name with the current date and time
      final dateTime = DateTime.now();
      final formattedDate =
          '${dateTime.year}-${dateTime.month}-${dateTime.day}-${dateTime.hour}:${dateTime.minute}:${dateTime.second}';
      final filePath = '${recordingDirectory.path}/$formattedDate.m4a';

      // Check for recording permission
      if (await record.hasPermission()) {
        await record.start(const RecordConfig(), path: filePath);
        setState(() {
          isRecording = true;
        });
        await _tts.speak(
          "Recording started. You'll be able to share this recording with emergency services if needed. Hit the recording stop button if you don't agree to this being recorded.",
        );
        debugPrint('Recording started at $filePath');
      } else {
        debugPrint('Permission denied');
      }
    } catch (e) {
      debugPrint('Error starting recording: $e');
    }
  }

  Future<void> _startRecordingOnDelay(final int delay) async {
    try {
      await Future<void>.delayed(Duration(seconds: delay), () async {});
      await _startRecording();
    } catch (e) {
      debugPrint('Error starting delayed recording: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      final filePath = await record.stop();
      setState(() {
        isRecording = false;
      });
      debugPrint(
        'Recording stopped. File path saved to internal storage: $filePath',
      );
      if (filePath != null) {
        // Only export recordings to downloads in debug mode
        if (kDebugMode) {
          await exportRecordingToDownloads(filePath);
          debugPrint('Recording exported to downloads.');
        }
      }
      await _tts.speak('Recording stopped.');
    } catch (error) {
      debugPrint('Error stopping recording: $error');
    }
  }

  Future<void> exportRecordingToDownloads(final String filePath) async {
    final sourceFile = File(filePath);

    if (!sourceFile.existsSync()) {
      debugPrint('File not found');
      return;
    }

    try {
      // Different approach based on platform
      if (Platform.isAndroid) {
        // Request multiple storage permissions for Android
        final Map<Permission, PermissionStatus> statuses = await [
          Permission.storage,
          Permission.manageExternalStorage,
        ].request();

        debugPrint('Android permission statuses: $statuses');

        // Check if we have any of the storage permissions
        final bool hasStoragePermission =
            (statuses[Permission.storage]?.isGranted ?? false) ||
            (statuses[Permission.manageExternalStorage]?.isGranted ?? false);

        if (hasStoragePermission) {
          final downloadsDir = Directory('/storage/emulated/0/Download');
          // Ensure downloads directory exists
          if (!downloadsDir.existsSync()) {
            await downloadsDir.create(recursive: true);
          }

          final filename = filePath.split('/').last;
          final targetFile = File('${downloadsDir.path}/$filename');
          await sourceFile.copy(targetFile.path);
          debugPrint('File copied to Android Downloads: ${targetFile.path}');
        } else {
          debugPrint('Android storage permission denied');
        }
      } else if (Platform.isIOS) {
        // For iOS, we need to use a different approach
        // Request files permission
        final status = await Permission.photos.request();
        debugPrint('iOS files permission status: $status');

        if (status.isGranted) {
          // On iOS, we can save to the app's Documents directory which is accessible via Files app
          final documentsDir = await getApplicationDocumentsDirectory();
          final filename = filePath.split('/').last;
          final targetFile = File('${documentsDir.path}/Recordings/$filename');

          // Create Recordings directory if it doesn't exist
          final recordingsDir = Directory('${documentsDir.path}/Recordings');
          if (!recordingsDir.existsSync()) {
            await recordingsDir.create(recursive: true);
          }

          await sourceFile.copy(targetFile.path);
          debugPrint(
            'File copied to iOS Documents/Recordings: ${targetFile.path}',
          );
          debugPrint('This file should be accessible via the Files app');
        } else {
          debugPrint('iOS files permission denied');
        }
      } else {
        debugPrint('Platform not supported for file export');
      }
    } catch (e) {
      debugPrint('Error exporting recording: $e');
    }
  }

  Future<void> _loadSecretAndCallApi() async {
    try {
      final secret = await SecretManager.getSecret('NOONLIGHT_SECRET');
      final url = Uri.https('example.com', 'whatsit/create');

      final response = await http.post(
        url,
        body: {
          'name': 'doodle',
          'color': 'blue',
          'secret': secret, // assuming you're sending it
        },
      );

      if (response.statusCode == 200) {
        debugPrint('Response status: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        if (!mounted) {
          return; // Check before setState
        }
        setState(() {
          noonLightSecret = secret;
          responseBody = response.body;
        });
      } else {
        debugPrint('Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Exception: $e');
    }
  }

  @override
  Widget build(final BuildContext context) => PopScope(
    canPop: false,
    child: BaseScaffold(
      title: 'Emergency',
      canGoBack: false,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 24),
            Text(
              'Are you in immediate danger?',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Press the button below to call 911, or choose not to call if you are safe.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 36),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: ElevatedButton.icon(
                      onPressed: _onCall911Pressed,
                      icon: const Icon(Icons.phone_in_talk_rounded, size: 32),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Call 911',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 64),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: ElevatedButton.icon(
                      onPressed: _onDontCallPressed,
                      icon: const Icon(Icons.cancel_rounded, size: 32),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          "Don't Call",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 64),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  void _onCall911Pressed() {
    showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: const Text('Call 911'),
        content: const Text(
          'This will attempt to call emergency services (911). Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final Uri telUri = Uri(scheme: 'tel', path: '911');
              try {
                final bool canLaunch = await canLaunchUrl(telUri);
                if (!mounted) {
                  return;
                }

                if (canLaunch) {
                  await launchUrl(telUri);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not launch phone dialer.'),
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not launch phone dialer.'),
                    ),
                  );
                }
              } catch (e) {
                if (!mounted) {
                  return;
                } // Check _EmergencyHomeScreenState.mounted
                // Use _EmergencyHomeScreenState.context (context) for SnackBar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to launch dialer:  $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Call 911'),
          ),
        ],
      ),
    );
  }

  void _onDontCallPressed() {
    showDialog<void>(
      context: context,
      builder: (final dialogContext) => AlertDialog(
        title: const Text("Don't Call 911"),
        content: const Text(
          'Are you sure you do NOT want to call emergency services?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('911 call canceled. Stay safe!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Don’t Call'),
          ),
        ],
      ),
    );
  }
}
