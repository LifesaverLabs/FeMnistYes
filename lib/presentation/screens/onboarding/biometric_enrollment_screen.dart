// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart' as audio_record;
import 'package:steadyyes/cubit/onboarding/onboarding_cubit.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/service/biometric_pin_authentication.dart';
import 'package:steadyyes/service/simple_speaker_identification_service.dart';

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

  final audioRecord = audio_record.AudioRecorder();
  SimpleSpeakerIdentificationService? _speakerService;

  @override
  void initState() {
    super.initState();
    _initializeSpeakerService();
    _checkMicrophonePermission();
  }

  Future<void> _checkMicrophonePermission() async {
    // Check microphone permission status
    await Permission.microphone.status;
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





  @override
  void dispose() {
    audioRecord.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final theme = Theme.of(context);

    return BaseScaffold(
      title: 'Secure Your Account',
      canGoBack: true,
      body: BlocBuilder<OnboardingCubit, OnboardingState>(
        builder: (final context, final state) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade50, Colors.red.shade50],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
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
                          'Biometric Security',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Set up fingerprint or face authentication for maximum security',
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
                    title: 'Biometric Authentication',
                    subtitle:
                        'Use your fingerprint or face to secure your account',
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
                        ? 'Completed'
                        : 'Set Up Biometrics',
                  ),

                  const SizedBox(height: 24),

                  // Voice registration section - removed, moved to OnboardingSpeakerRegistrationScreen
                  // The flow now goes: PIN Setup -> Biometric Enrollment -> Speaker Registration -> Permissions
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
                                'Why We Need This',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Biometric authentication ensures only you can access your consent data. Voice registration enables secure wake word detection for hands-free operation.',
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

                  // Continue button - only require biometrics, voice moved to next screen
                  if (areBiometricsEnrolled)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to speaker registration
                          context
                              .read<OnboardingCubit>()
                              .proceedToSpeakerRegistration();
                          Navigator.pushNamed(
                            context,
                            '/onboardingSpeakerRegistration',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Continue',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
      ),
    );
  }

  Widget _buildSecuritySection({
    required final String title,
    required final String subtitle,
    required final IconData icon,
    required final Color color,
    required final bool isCompleted,
    required final String buttonText, final VoidCallback? onPressed,
    final Widget? customContent,
  }) => Container(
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
