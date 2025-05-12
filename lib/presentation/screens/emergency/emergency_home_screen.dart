import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';
import 'package:saferyes/service/secret_manager.dart';
import 'package:http/http.dart' as http;

class EmergencyHomeScreen extends StatefulWidget {
  final String consentMode;
  final bool practiceMode;
  final int initialGrade;
  final int eventGrade;

  const EmergencyHomeScreen({super.key, required this.consentMode, required this.practiceMode, required this.initialGrade, required this.eventGrade});

  @override
  State<EmergencyHomeScreen> createState() => _EmergencyHomeScreenState();
}

class _EmergencyHomeScreenState extends State<EmergencyHomeScreen> {
  late String consentMode;
  late bool practiceMode;
  late int initialGrade;
  late int eventGrade;
  
  String? noonLightSecret;
  String? responseBody;

  String whatHappened = '';
  String emergencyStatus = 'Active emergency - Reaching out for help';

  bool isRecording = false;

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
    initialGrade = widget.initialGrade;
    eventGrade = widget.eventGrade;
    _loadSecretAndCallApi();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.5);
    _tts.setVolume(1.0);
    _tts.setPitch(1.0);
    _tts.speak(
      "We understand you're in a likely emergency. The grade is $eventGrade, which is too low. We'll call out to emergency services and start recording in 10 seconds. If you want to cancel the emergency, use your PIN code to mark this as safe.",
    );
    _startRecordingOnDelay(18);
    _scheduleEmergencyCall();

  }

  @override
  void dispose() {
    _whatHappenedController.dispose();
    super.dispose();
  }

  Future<void> _scheduleEmergencyCall() async {
    // Schedule the emergency call here
    // This is a placeholder for the actual implementation
    debugPrint('Scheduling emergency call');
    await Future.delayed(const Duration(seconds: 30));
    _tts.speak("Emergency call started.");
    debugPrint('Emergency call started');
  }

  Future<void> _startRecording() async {
    try {
      // Get the app's documents directory
      final directory = await getApplicationDocumentsDirectory();

      // Create the "SaferYesEmergencyRecording" directory if it doesn't exist
      final recordingDirectory = Directory(
        '${directory.path}/SaferYesEmergencyRecording',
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
        _tts.speak("Recording started.");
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

  void _stopRecording() {
    record.stop().then((_) {
      setState(() {
        isRecording = false;
      });
      debugPrint('Recording stopped');
      _tts.speak("Recording stopped.");
    }).catchError((error) {
      debugPrint('Error stopping recording: $error');
    });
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
    final storedPrimaryPin = await secureStorage.read(key: 'primaryPin');
    final storedDecoyPin = await secureStorage.read(key: 'decoyPin');

    if (enteredPin == storedPrimaryPin) {
      _markIncidentAsSafe();
    } else if (enteredPin == storedDecoyPin) { 
      _pretendIncidentAsSafeContinueSilentEmergencyResponse();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Incorrect PIN")),
      );
    } 
  }

  void _markIncidentAsSafe() {
    debugPrint("Incident marked as safe.");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Incident marked as safe.")),
    );
    _updateStatus("Resolved - Safe");
    // ! Stop the recording.
    // ! Cancel emergency response.
  }

  void _pretendIncidentAsSafeContinueSilentEmergencyResponse() {
    debugPrint("Decoy PIN used. Continue silent alarm response. Calm and mislead alleged perpetrator that response is over for sake of innocenter's safety.");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Incident marked as safe.")),
    );
    _updateStatus("Resolved - Safe");
    // ! Continue the recording.
    // ! Continue emergency response, but with suppressed updates.
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: BaseScaffold(
        title: 'Consent Emergency',
        canGoBack: false,
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              _buildEmergencyStatusSection(),
              SizedBox(height: 24),
              _buildStorySection('What happened?', _whatHappenedController, (value) {
                setState(() {
                  whatHappened = value;
                });
              }),
            ],
          ),
        ),
      ),
    );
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
                if (isRecording) ElevatedButton(
                  onPressed: () => _stopRecording(),
                  child: Text('Stop Recording'),
                ),
                if (!isRecording) ElevatedButton(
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
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveStoryToDatabase(String story) async {
    // TODO: Implement actual database save logic here
    // For now, show a SnackBar as confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Story saved!')),
    );
    debugPrint('Saved story: $story');
  }
}
