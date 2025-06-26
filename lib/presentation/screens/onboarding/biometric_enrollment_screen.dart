// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:steadyyes/cubit/onboarding/onboarding_cubit.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/service/biometric_pin_authentication.dart';
import 'package:record/record.dart' as audio_record;
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:steadyyes/service/simple_speaker_identification_service.dart';
import 'package:steadyyes/service/wakeword_manager.dart';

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
  bool _microphoneGranted = false;
  String? voiceStatusMsg;
  File? recordedFile;

  final audioRecord = audio_record.AudioRecorder();
  SimpleSpeakerIdentificationService? _speakerService;

  @override
  void initState() {
    super.initState();
    _initializeSpeakerService();
    _checkMicrophonePermission();
  }

  Future<void> _checkMicrophonePermission() async {
    final status = await Permission.microphone.status;
    setState(() {
      _microphoneGranted = status.isGranted;
    });
  }

  Future<void> _requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    setState(() {
      _microphoneGranted = status.isGranted;
    });

    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Microphone permission is required for voice registration',
            ),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _initializeSpeakerService() async {
    try {
      _speakerService = SimpleSpeakerIdentificationService();
      await _speakerService!.initialize();
      debugPrint('Speaker identification service initialized');
    } catch (e) {
      debugPrint('Failed to initialize speaker service: $e');
    }
  }

  Future<void> _startRecording() async {
    if (await audioRecord.hasPermission()) {
      try {
        final directory = await getTemporaryDirectory();
        final filePath = '${directory.path}/voice_sample.wav';

        await audioRecord.start(
          const audio_record.RecordConfig(
            encoder: audio_record.AudioEncoder.wav,
            sampleRate: 16000,
            bitRate: 128000,
          ),
          path: filePath,
        );

        setState(() {
          isRecording = true;
          voiceStatusMsg = 'Recording... Please speak clearly';
        });
      } catch (e) {
        setState(() {
          voiceStatusMsg = 'Failed to start recording: $e';
        });
      }
    }
  }

  Future<void> _stopRecording() async {
    if (isRecording) {
      try {
        final path = await audioRecord.stop();
        if (path != null) {
          recordedFile = File(path);
          setState(() {
            isRecording = false;
            voiceStatusMsg = 'Recording completed. Ready to register voice.';
          });
        }
      } catch (e) {
        setState(() {
          isRecording = false;
          voiceStatusMsg = 'Failed to stop recording: $e';
        });
      }
    }
  }

  Future<void> _registerVoice() async {
    if (recordedFile != null && _speakerService != null) {
      try {
        setState(() {
          voiceStatusMsg = 'Processing voice registration...';
        });

        // Read audio file and convert to Float32List for registration
        final audioBytes = await recordedFile!.readAsBytes();
        // Convert bytes to Float32List - this is a simplified conversion
        // In a real implementation, you'd properly decode the WAV file
        final audioSamples = Float32List.fromList(
          audioBytes.map((byte) => (byte - 128) / 128.0).toList(),
        );

        await _speakerService!.registerSpeaker('owner', audioSamples);

        setState(() {
          isVoiceRegistered = true;
          voiceStatusMsg = 'Voice registered successfully!';
        });

        await _restartWakeWordManager();
      } catch (e) {
        setState(() {
          voiceStatusMsg = 'Voice registration failed: $e';
        });
      }
    }
  }

  Future<void> _restartWakeWordManager() async {
    try {
      final wakeWordManager = WakeWordManager();

      // Ensure wake word audio permission is granted after voice registration
      // This permission is specifically for wake word detection, separate from recording
      if (!await wakeWordManager.hasAudioPermission()) {
        await wakeWordManager.requestAudioPermissions();
      }

      await wakeWordManager.refreshSpeakersFromDatabase();
      debugPrint('WakeWordManager speakers refreshed after voice registration');
    } catch (e) {
      debugPrint('Failed to refresh WakeWordManager speakers: $e');
    }
  }

  @override
  void dispose() {
    audioRecord.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScaffold(
      title: "Secure Your Account",
      canGoBack: true,
      body: BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (context, state) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade50, Colors.red.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with icon
                  Center(
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.shade200.withValues(
                                  alpha: 0.5,
                                ),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.security_rounded,
                            size: 48,
                            color: Colors.orange.shade700,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "Biometric Security",
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Set up fingerprint and voice authentication for maximum security",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Biometric enrollment section
                  _buildSecuritySection(
                    title: "Biometric Authentication",
                    subtitle:
                        "Use your fingerprint or face to secure your account",
                    icon: Icons.fingerprint,
                    color: Colors.blue,
                    isCompleted: areBiometricsEnrolled,
                    onPressed: areBiometricsEnrolled
                        ? null
                        : () async {
                            final status = await registerBiometrics(context);
                            setState(() {
                              areBiometricsEnrolled =
                                  status ==
                                  BiometricRegistrationStatus
                                      .strongBiometricsEnabled;
                            });
                          },
                    buttonText: areBiometricsEnrolled
                        ? "Completed"
                        : "Set Up Biometrics",
                  ),

                  const SizedBox(height: 24),

                  // Voice registration section
                  if (areBiometricsEnrolled) ...[
                    _buildSecuritySection(
                      title: "Voice Registration",
                      subtitle:
                          "Register your voice for secure wake word detection",
                      icon: Icons.mic_rounded,
                      color: Colors.green,
                      isCompleted: isVoiceRegistered,
                      onPressed: isVoiceRegistered
                          ? null
                          : null, // Custom buttons below
                      buttonText: isVoiceRegistered ? "Voice Registered" : "",
                      customContent: !isVoiceRegistered
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 16),
                                // Microphone permission section
                                if (!_microphoneGranted) ...[
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.orange.shade200,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.mic_off,
                                              color: Colors.orange.shade700,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              "Microphone Permission Required",
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        Colors.orange.shade800,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          "To register your voice, we need access to your microphone. This allows the app to create a secure voice fingerprint for wake word detection.",
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: Colors.orange.shade700,
                                              ),
                                        ),
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            onPressed:
                                                _requestMicrophonePermission,
                                            icon: const Icon(Icons.mic),
                                            label: const Text(
                                              'Grant Microphone Permission',
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  Colors.orange.shade600,
                                              foregroundColor: Colors.white,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: Colors.blue.shade200,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.info_outline,
                                            color: Colors.blue.shade700,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            "Recording Instructions",
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.blue.shade800,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        "Please speak the following sentence clearly:",
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: Colors.blue.shade700,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: Colors.blue.shade300,
                                          ),
                                        ),
                                        child: Text(
                                          '"Green light, yellow light, code red. I will do my best to use, react, and cooperate really well to all your safewords."',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                fontStyle: FontStyle.italic,
                                                color: Colors.grey.shade800,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed:
                                            (!_microphoneGranted || isRecording)
                                            ? null
                                            : _startRecording,
                                        icon: Icon(
                                          isRecording
                                              ? Icons.mic
                                              : Icons.mic_none,
                                        ),
                                        label: Text(
                                          isRecording
                                              ? 'Recording...'
                                              : 'Start Recording',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isRecording
                                              ? Colors.red.shade600
                                              : Colors.green.shade600,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: isRecording
                                            ? _stopRecording
                                            : null,
                                        icon: const Icon(Icons.stop),
                                        label: const Text('Stop'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              Colors.orange.shade600,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 12,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (recordedFile != null && !isRecording) ...[
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _registerVoice,
                                      icon: const Icon(Icons.how_to_reg),
                                      label: const Text('Register Voice'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.purple.shade600,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                if (voiceStatusMsg != null) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: isVoiceRegistered
                                          ? Colors.green.shade50
                                          : Colors.amber.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isVoiceRegistered
                                            ? Colors.green.shade300
                                            : Colors.amber.shade300,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isVoiceRegistered
                                              ? Icons.check_circle
                                              : Icons.info,
                                          color: isVoiceRegistered
                                              ? Colors.green.shade700
                                              : Colors.amber.shade700,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            voiceStatusMsg!,
                                            style: TextStyle(
                                              color: isVoiceRegistered
                                                  ? Colors.green.shade700
                                                  : Colors.amber.shade700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            )
                          : null,
                    ),
                  ],

                  const SizedBox(height: 40),

                  // Security notice
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.security, color: Colors.orange.shade700),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Why We Need This",
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Biometric authentication ensures only you can access your consent data. Voice registration enables secure wake word detection for hands-free operation.",
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.orange.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Continue button
                  if (areBiometricsEnrolled && isVoiceRegistered)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () async {
                          // Save user data to database before proceeding to permissions
                          debugPrint(
                            'Completing onboarding and saving user to database...',
                          );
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Continue to Permissions',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSecuritySection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isCompleted,
    VoidCallback? onPressed,
    required String buttonText,
    Widget? customContent,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? color.withValues(alpha: 0.5)
              : Colors.grey.shade300,
          width: isCompleted ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        if (isCompleted) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.check_circle,
                            color: Colors.green.shade600,
                            size: 24,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (customContent != null)
            customContent
          else if (buttonText.isNotEmpty) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCompleted ? Colors.grey.shade400 : color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  buttonText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
