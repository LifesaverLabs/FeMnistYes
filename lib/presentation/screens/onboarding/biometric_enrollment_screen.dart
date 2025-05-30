import 'package:flutter/material.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';
import 'package:record/record.dart' as audio_record;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:saferyes/service/sherpa_speaker_identification_service.dart';

class BiometricEnrollmentScreen extends StatefulWidget {
  const BiometricEnrollmentScreen({super.key});

  @override
  State<BiometricEnrollmentScreen> createState() =>
      _BiometricEnrollmentScreenState();
}

class _BiometricEnrollmentScreenState extends State<BiometricEnrollmentScreen> {
  bool areBiometricsEnrolled = false;
  bool isVoiceRegistered = false;
  bool isRecording = false;
  String? voiceStatusMsg;
  File? recordedFile;

  final audio_record.AudioRecorder _recorder = audio_record.AudioRecorder();
  final audio_record.RecordConfig _recordConfig = audio_record.RecordConfig(
    sampleRate: 16000,
    numChannels: 1,
    bitRate: 16000,
    encoder: audio_record.AudioEncoder.wav,
  );

  Future<void> _startRecording() async {
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/voice_enroll.wav';
    await _recorder.start(
      _recordConfig,
      path: filePath,
    );
    setState(() {
      isRecording = true;
      voiceStatusMsg = null;
    });
  }

  Future<void> _stopRecording() async {
    final path = await _recorder.stop();
    setState(() {
      isRecording = false;
      recordedFile = path != null ? File(path) : null;
    });
  }

  Future<void> _registerVoice() async {
    if (recordedFile == null) {
      setState(() {
        voiceStatusMsg = 'No recording found.';
      });
      return;
    }
    try {
      // You may want to get the service via Provider or pass as argument
      final service = SherpaSpeakerIdentificationService(modelPath: 'assets/models/nemo_en_titanet_small.onnx');
      await service.init();
      final success = await service.registerSpeaker('owner', recordedFile!);
      setState(() {
        isVoiceRegistered = success;
        voiceStatusMsg = success ? 'Voice registered successfully!' : 'Failed to register voice.';
      });
      service.dispose();
    } catch (e) {
      setState(() {
        voiceStatusMsg = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enroll Biometrics')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!areBiometricsEnrolled)
              const Text(
                'Enroll Your Biometrics',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            if (areBiometricsEnrolled && !isVoiceRegistered)
              const Text(
                'Biometrics Enrolled',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            if (areBiometricsEnrolled && isVoiceRegistered)
              const Text(
                'Voice Registered',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 20),
            if (!areBiometricsEnrolled)
              const Text(
                'Use your fingerprint or face to secure your account.',
                textAlign: TextAlign.center,
              ),
            if (areBiometricsEnrolled && !isVoiceRegistered) ...[
              const Text(
                'Now, record your voice to secure your account.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Please speak the following sentence clearly while recording:',
                style: TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                '"Green light, yellow light, code red. I will do my best to use, react, and cooperate really well to all your safewords."',
                style: TextStyle(fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            ],
            if (areBiometricsEnrolled && isVoiceRegistered)
              const Text(
                'Your voice has been successfully registered.',
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 40),
            if (!areBiometricsEnrolled)
              ElevatedButton(
                onPressed: () async {
                  final status = await registerBiometrics(context);
                  areBiometricsEnrolled =
                      status ==
                      BiometricRegistrationStatus.strongBiometricsEnabled;
                  setState(() {});
                },
                child: const Text('Enroll Biometrics'),
              ),
            if (areBiometricsEnrolled && !isVoiceRegistered)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: isRecording ? null : _startRecording,
                    child: const Text('Start Recording'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: isRecording ? _stopRecording : null,
                    child: const Text('Stop Recording'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: recordedFile != null ? _registerVoice : null,
                    child: const Text('Register Voice'),
                  ),
                ],
              ),
            if (voiceStatusMsg != null)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Text(voiceStatusMsg!, style: const TextStyle(color: Colors.blue)),
              ),
            if (areBiometricsEnrolled && isVoiceRegistered)
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/permissions');
                },
                child: const Text('Next'),
              ),
          ],
        ),
      ),
    );
  }
}
