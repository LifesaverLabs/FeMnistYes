// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/service/biometric_PIN_authentication.dart';
import 'package:steadyyes/service/secret_manager.dart';
import 'package:http/http.dart' as http;

class EmergencyHomeScreen extends StatefulWidget {
  final String consentMode;
  final bool practiceMode;
  final int initialScore;
  final int eventScore;

  const EmergencyHomeScreen({
    super.key,
    required this.consentMode,
    required this.practiceMode,
    required this.initialScore,
    required this.eventScore,
  });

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

  void _updateStatus(String status) {
    setState(() {
      emergencyStatus = status;
    });
  }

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
    _tts.setVolume(1.0);
    _tts.setPitch(1.0);
    _tts.speak(
      "We understand you're in a likely emergency. The score is $eventScore, which is too low. We'll call out to emergency services and start recording in 10 seconds. If you want to cancel the emergency, use your PIN code to mark this as safe.",
    );
    _startRecordingOnDelay(18);
    _scheduleEmergencyCall();
  }

  @override
  void dispose() async {
    _whatHappenedController.dispose();
    _tts.stop();
    await _stopRecording();
    record.dispose();
    super.dispose();
  }

  Future<void> _scheduleEmergencyCall() async {
    // Schedule the emergency call here
    // This is a placeholder for the actual implementation
    debugPrint('Scheduling emergency call');
    await Future.delayed(const Duration(seconds: 30));
    if (!incidentIsSafe) {
      _tts.speak("Emergency call started.");
      debugPrint('Emergency call started');
    }
  }

  Future<void> _startRecording() async {
    try {
      // Get the app's documents directory
      final directory = await getApplicationDocumentsDirectory();

      // Create the "SteadyYesEmergencyRecording" directory if it doesn't exist
      final recordingDirectory = Directory(
        '${directory.path}/SteadyYesEmergencyRecording',
      );
      if (!await recordingDirectory.exists()) {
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
        _tts.speak(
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

  Future<void> _startRecordingOnDelay(int delay) async {
    try {
      await Future.delayed(Duration(seconds: delay), () async {});
      _startRecording();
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
          exportRecordingToDownloads(filePath);
          debugPrint('Recording exported to downloads.');
        }
      }
      _tts.speak("Recording stopped.");
    } catch (error) {
      debugPrint('Error stopping recording: $error');
    }
  }

  Future<void> exportRecordingToDownloads(String filePath) async {
    final sourceFile = File(filePath);

    if (!await sourceFile.exists()) {
      debugPrint('File not found');
      return;
    }

    try {
      // Different approach based on platform
      if (Platform.isAndroid) {
        // Request multiple storage permissions for Android
        Map<Permission, PermissionStatus> statuses = await [
          Permission.storage,
          Permission.manageExternalStorage,
        ].request();

        debugPrint('Android permission statuses: $statuses');

        // Check if we have any of the storage permissions
        bool hasStoragePermission =
            statuses[Permission.storage]?.isGranted == true ||
            statuses[Permission.manageExternalStorage]?.isGranted == true;

        if (hasStoragePermission) {
          final downloadsDir = Directory('/storage/emulated/0/Download');
          // Ensure downloads directory exists
          if (!await downloadsDir.exists()) {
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
        var status = await Permission.photos.request();
        debugPrint('iOS files permission status: $status');

        if (status.isGranted) {
          // On iOS, we can save to the app's Documents directory which is accessible via Files app
          final documentsDir = await getApplicationDocumentsDirectory();
          final filename = filePath.split('/').last;
          final targetFile = File('${documentsDir.path}/Recordings/$filename');

          // Create Recordings directory if it doesn't exist
          final recordingsDir = Directory('${documentsDir.path}/Recordings');
          if (!await recordingsDir.exists()) {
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
      final secret = await SecretManager.getSecret("NOONLIGHT_SECRET");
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
        if (!mounted) return; // Check before setState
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

  Future<void> _promptForPin() async {
    final enteredPin = await showPinEntryDialog(context);
    final storedPrimaryPin = await secureStorage.read(
      key: 'steady_yes_primary_pin',
    );
    final storedDecoyPin = await secureStorage.read(
      key: 'steady_yes_decoy_pin',
    );

    if (!mounted)
      return; // Check after await showPinEntryDialog and secureStorage.read

    if (enteredPin == storedPrimaryPin) {
      _markIncidentAsSafe();
    } else if (enteredPin == storedDecoyPin) {
      _pretendIncidentAsSafeContinueSilentEmergencyResponse();
    } else {
      if (!mounted) return; // Check before ScaffoldMessenger
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Incorrect PIN")));
    }
  }

  void _markIncidentAsSafe() {
    setState(() {
      incidentIsSafe = true;
    });
    debugPrint("Incident marked as safe.");
    _tts.speak("Incident marked as safe. We won't call emergency services.");
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Incident marked as safe.")));
    _updateStatus("Resolved - Safe");
    // ! Stop the recording.
    // ! Cancel emergency response.
  }

  void _pretendIncidentAsSafeContinueSilentEmergencyResponse() {
    debugPrint(
      "Decoy PIN used. Continue silent alarm response. Calm and mislead alleged perpetrator that response is over for sake of innocenter's safety.",
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Incident marked as safe.")));
    _updateStatus("Resolved - Safe");
    // ! Continue the recording.
    // ! Continue emergency response, but with suppressed updates.
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: BaseScaffold(
        title: 'Emergency',
        canGoBack: false,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 64),
              SizedBox(height: 24),
              Text(
                'Are you in immediate danger?',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Press the button below to call 911, or choose not to call if you are safe.',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 36),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: ElevatedButton.icon(
                        onPressed: _onCall911Pressed,
                        icon: Icon(Icons.phone_in_talk_rounded, size: 32),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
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
                          minimumSize: Size(0, 64),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: ElevatedButton.icon(
                        onPressed: _onDontCallPressed,
                        icon: Icon(Icons.cancel_rounded, size: 32),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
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
                          minimumSize: Size(0, 64),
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
  }

  void _onCall911Pressed() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Call 911'),
        content: Text(
          'This will attempt to call emergency services (911). Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final Uri telUri = Uri(scheme: 'tel', path: '911');
              try {
                bool canLaunch = await canLaunchUrl(telUri);
                if (!mounted) return;

                if (canLaunch) {
                  await launchUrl(telUri);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not launch phone dialer.')),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Could not launch phone dialer.')),
                  );
                }
              } catch (e) {
                if (!mounted) return; // Check _EmergencyHomeScreenState.mounted
                // Use _EmergencyHomeScreenState.context (context) for SnackBar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to launch dialer:  $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Call 911'),
          ),
        ],
      ),
    );
  }

  void _onDontCallPressed() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text("Don't Call 911"),
        content: Text(
          'Are you sure you do NOT want to call emergency services?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('911 call canceled. Stay safe!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text("Don’t Call"),
          ),
        ],
      ),
    );
  }

  Future<void> _saveStoryToDatabase(String story) async {
    // TODO: Implement actual database save logic here
    // For now, show a SnackBar as confirmation
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Story saved!')));
    debugPrint('Saved story: $story');
  }

  Widget _buildEmergencyStatusSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emergency Response Status',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 8),
            Text(emergencyStatus),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () => _updateStatus('Active - Help Requested'),
                  child: Text('Request Help'),
                ),
                ElevatedButton(
                  onPressed: () => _promptForPin(),
                  child: Text('Mark Safe'),
                ),
                if (isRecording)
                  ElevatedButton(
                    onPressed: () => _stopRecording(),
                    child: Text('Stop Recording'),
                  ),
                if (!isRecording)
                  ElevatedButton(
                    onPressed: () => _startRecording(),
                    child: Text('Start Recording'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStorySection(
    String title,
    TextEditingController controller,
    ValueChanged<String> onChanged,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            SizedBox(height: 8),
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Enter your story here...',
                border: OutlineInputBorder(),
              ),
              onChanged: onChanged,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => _saveStoryToDatabase(controller.text),
                icon: const Icon(Icons.save),
                label: const Text('Save'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
