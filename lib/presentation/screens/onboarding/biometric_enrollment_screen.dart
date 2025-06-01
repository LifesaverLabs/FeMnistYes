import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:saferyes/cubit/onboarding/onboarding_cubit.dart';
import 'package:saferyes/service/biometric_pin_authentication.dart';
import 'package:record/record.dart' as audio_record;
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:saferyes/service/simple_speaker_identification_service.dart';
import 'package:saferyes/service/wakeword_manager.dart';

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
  
  // TFLite speaker identification service
  final SimpleSpeakerIdentificationService _speakerService = SimpleSpeakerIdentificationService();
  bool _isServiceInitialized = false;
  
  // Debug state
  String? _debugInfo;
  final bool _showDebugButtons = kDebugMode; // Only show in debug mode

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
    
    setState(() {
      voiceStatusMsg = 'Processing voice registration...';
    });
    
    try {
      // Initialize the service if not already done
      if (!_isServiceInitialized) {
        setState(() {
          voiceStatusMsg = 'Initializing speaker identification service...';
        });
        
        await _speakerService.initialize();
        _isServiceInitialized = true;
      }
      
      setState(() {
        voiceStatusMsg = 'Converting audio to samples...';
      });
      
      // Read audio file and convert to samples for simple fingerprinting
      final audioSamples = await _convertAudioFileToSamples(recordedFile!);
      
      setState(() {
        voiceStatusMsg = 'Registering voice profile...';
      });
      
      // Register the speaker with name 'owner'
      final success = await _speakerService.registerSpeaker('owner', audioSamples);
      
      setState(() {
        isVoiceRegistered = success;
        voiceStatusMsg = success 
            ? 'Voice registered successfully!' 
            : 'Failed to register voice. Please try again.';
      });
      
      // List registered speakers for debugging
      if (success) {
        final speakers = _speakerService.getRegisteredSpeakers();
        debugPrint('Registered speakers: $speakers');
      }
      
    } catch (e) {
      setState(() {
        voiceStatusMsg = 'Error: ${e.toString()}';
      });
      debugPrint('Voice registration error: $e');
    }
  }

  // Debug methods
  Future<void> _checkSpeakerDatabase() async {
    try {
      // Check both WakeWordManager and SimpleSpeakerIdentificationService databases
      final wakeWordManager = WakeWordManager();
      await wakeWordManager.refreshSpeakersFromDatabase();
      final wakeWordDebugInfo = wakeWordManager.getRegisteredSpeakersDebug();
      
      // Refresh and get simple service speakers
      await _speakerService.refreshSpeakersFromDatabase();
      final simpleServiceDebugInfo = _speakerService.getRegisteredSpeakersDebug();
      
      setState(() {
        _debugInfo = 'WakeWordManager speakers:\n${wakeWordDebugInfo.map((info) => 
          '• ${info['name']}: created ${info['createdAt']}\n  embedding sample: ${info['embeddingSample']}'
        ).join('\n')}\n\nSimpleSpeakerService speakers:\n${simpleServiceDebugInfo.map((info) => 
          '• ${info['name']}: created ${info['createdAt']}\n  fingerprint sample: ${info['fingerprintSample']}'
        ).join('\n')}';
      });
      
      debugPrint('Speaker database check - WakeWord: $wakeWordDebugInfo, Simple: $simpleServiceDebugInfo');
    } catch (e) {
      setState(() {
        _debugInfo = 'Error checking database: $e';
      });
      debugPrint('Error checking speaker database: $e');
    }
  }

  Future<void> _clearSpeakerDatabase() async {
    try {
      final wakeWordManager = WakeWordManager();
      await wakeWordManager.clearAllSpeakers();
      
      // Also clear the simple speaker identification service database
      await _speakerService.clearAllSpeakers();
      
      setState(() {
        _debugInfo = 'All speakers cleared from both databases!';
        isVoiceRegistered = false;
      });
      
      debugPrint('Speaker databases cleared');
    } catch (e) {
      setState(() {
        _debugInfo = 'Error clearing database: $e';
      });
      debugPrint('Error clearing speaker database: $e');
    }
  }

  Future<void> _forceRefreshSpeakers() async {
    try {
      final wakeWordManager = WakeWordManager();
      await wakeWordManager.refreshSpeakersFromDatabase();
      
      setState(() {
        _debugInfo = 'Speakers refreshed from database';
      });
      
      debugPrint('Speakers refreshed from database');
    } catch (e) {
      setState(() {
        _debugInfo = 'Error refreshing speakers: $e';
      });
      debugPrint('Error refreshing speakers: $e');
    }
  }

  Future<void> _checkWakeWordStatus() async {
    try {
      final wakeWordManager = WakeWordManager();
      final isEnabled = wakeWordManager.isSpeakerIdentificationEnabled;
      final speakers = wakeWordManager.getRegisteredSpeakers();
      
      setState(() {
        _debugInfo = 'Wake Word Status:\n'
            '• Speaker ID enabled: $isEnabled\n'
            '• Registered speakers: $speakers\n'
            '• Audio buffering active: ${wakeWordManager.isSpeakerIdentificationEnabled}';
      });
      
      debugPrint('Wake word status check: enabled=$isEnabled, speakers=$speakers');
    } catch (e) {
      setState(() {
        _debugInfo = 'Error checking wake word status: $e';
      });
      debugPrint('Error checking wake word status: $e');
    }
  }

  Future<void> _restartWakeWordManager() async {
    try {
      final wakeWordManager = WakeWordManager();
      
      setState(() {
        _debugInfo = 'Restarting wake word manager...';
      });
      
      // Dispose and reinitialize
      await wakeWordManager.dispose();
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Use the instance configs from wakeword_manager.dart
      await wakeWordManager.initialize(instanceConfigs, enableSpeakerIdentification: true);
      
      setState(() {
        _debugInfo = 'Wake word manager restarted successfully!';
      });
      
      debugPrint('Wake word manager restarted');
    } catch (e) {
      setState(() {
        _debugInfo = 'Error restarting wake word manager: $e';
      });
      debugPrint('Error restarting wake word manager: $e');
    }
  }
  
  /// Convert WAV audio file to Float32List samples
  Future<Float32List> _convertAudioFileToSamples(File audioFile) async {
    try {
      final bytes = await audioFile.readAsBytes();
      
      // Skip WAV header (44 bytes) if present
      final headerSize = _detectWavHeader(bytes) ? 44 : 0;
      
      // Convert bytes to float samples (assuming 16-bit PCM)
      final samples = Float32List((bytes.length - headerSize) ~/ 2);
      for (int i = 0; i < samples.length; i++) {
        final index = headerSize + i * 2;
        if (index + 1 < bytes.length) {
          final sample = bytes[index] | (bytes[index + 1] << 8);
          // Convert from uint16 to signed int16, then normalize to [-1, 1]
          final signedSample = sample > 32767 ? sample - 65536 : sample;
          samples[i] = signedSample / 32768.0;
        }
      }
      
      debugPrint('[DEBUG] Converted audio file to ${samples.length} samples');
      return samples;
    } catch (e) {
      debugPrint('[ERROR] Failed to convert audio file: $e');
      return Float32List(0);
    }
  }

  /// Detect if the audio data has a WAV header
  bool _detectWavHeader(Uint8List bytes) {
    if (bytes.length < 44) return false;
    // Check for "RIFF" signature
    return bytes[0] == 0x52 && bytes[1] == 0x49 && 
           bytes[2] == 0x46 && bytes[3] == 0x46;
  }

  @override
  void dispose() {
    if (_isServiceInitialized) {
      _speakerService.dispose();
    }
    _recorder.dispose();
    super.dispose();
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    ElevatedButton(
                      onPressed: isRecording ? null : _startRecording,
                      child: const Text('Start Recording'),
                    ),
                    ElevatedButton(
                      onPressed: isRecording ? _stopRecording : null,
                      child: const Text('Stop Recording'),
                    ),
                    ElevatedButton(
                      onPressed: recordedFile != null ? _registerVoice : null,
                      child: const Text('Register Voice'),
                    ),
                  ],
                ),
              ),
            if (voiceStatusMsg != null)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Text(voiceStatusMsg!, style: const TextStyle(color: Colors.blue)),
              ),
            
            // Debug section (only visible in debug mode)
            if (_showDebugButtons) ...[
              const SizedBox(height: 20),
              const Divider(),
              const Text(
                'Debug Tools',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton(
                    onPressed: _checkSpeakerDatabase,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                    child: const Text('Check DB', style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton(
                    onPressed: _clearSpeakerDatabase,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text('Clear DB', style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton(
                    onPressed: _forceRefreshSpeakers,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                    child: const Text('Refresh', style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton(
                    onPressed: _checkWakeWordStatus,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text('Status', style: TextStyle(fontSize: 12)),
                  ),
                  ElevatedButton(
                    onPressed: _restartWakeWordManager,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                    child: const Text('Restart WW', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              if (_debugInfo != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Container(
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _debugInfo!,
                      style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
                    ),
                  ),
                ),
              const Divider(),
            ],
            if (areBiometricsEnrolled && isVoiceRegistered)
              ElevatedButton(
                onPressed: () async {
                  // Save user data to database before proceeding to permissions
                  debugPrint('Completing onboarding and saving user to database...');
                  final navigator = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  final cubit = context.read<OnboardingCubit>();
                  
                  try {
                    await cubit.completeOnboarding();
                    if (mounted) {
                      navigator.pushNamed('/permissions');
                    }
                  } catch (e) {
                    debugPrint('Error completing onboarding: $e');
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Error saving profile: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                child: const Text('Next'),
              ),
          ],
        ),
      ),
    );
  }
}
