// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:record/record.dart';
// Project imports:
import 'package:safeword/cubit/onboarding/onboarding_cubit.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/service/phrase_config_manager.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';
import 'package:safeword/service/speaker_enrollment_script.dart';

/// Screen for registering user's voice during onboarding
class OnboardingSpeakerRegistrationScreen extends StatefulWidget {
  const OnboardingSpeakerRegistrationScreen({super.key});

  @override
  State<OnboardingSpeakerRegistrationScreen> createState() =>
      _OnboardingSpeakerRegistrationScreenState();
}

class _OnboardingSpeakerRegistrationScreenState
    extends State<OnboardingSpeakerRegistrationScreen> {
  final SherpaOnnxService _sherpaService = SherpaOnnxService();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final PhraseConfigManager _phraseConfigManager = PhraseConfigManager();

  bool _isRecording = false;
  bool _isProcessing = false;
  bool _registrationComplete = false;
  String _statusMessage = 'Press the microphone to start recording your voice';
  int _recordingSeconds = 0;
  Timer? _recordingTimer;
  List<String> _activeSafewords = [];

  /// Sized to the standardized enrollment script (APP-311) — never the
  /// old rushed 8 seconds.
  int _requiredRecordingSeconds = SpeakerEnrollmentScript.minimumSeconds;
  static const int _sampleRate = 16000;

  /// The standardized script the user reads aloud while recording.
  List<String> get _scriptLines =>
      SpeakerEnrollmentScript.linesFor(_activeSafewords);

  @override
  void initState() {
    super.initState();
    _initializeService();
    _loadActiveSafewords();
  }

  Future<void> _loadActiveSafewords() async {
    try {
      await _phraseConfigManager.initialize();
      final config = _phraseConfigManager.config;
      if (config != null && mounted) {
        setState(() {
          _activeSafewords = config.phrases.map((final p) => p.phrase).toList();
          _requiredRecordingSeconds = SpeakerEnrollmentScript.estimatedSeconds(
            _activeSafewords,
          );
        });
      }
    } catch (e) {
      debugPrint('[VOICE_REG] Error loading safewords: $e');
    }
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _initializeService() async {
    try {
      debugPrint('[VOICE_REG] Checking sherpa service status...');

      // Check if already initialized from app startup
      if (!_sherpaService.isInitialized) {
        debugPrint('[VOICE_REG] Service not initialized, initializing now...');
        await _sherpaService.initialize();
      } else {
        debugPrint('[VOICE_REG] Service already initialized from app startup');
      }

      if (!mounted) {
        return;
      }

      // Check if the service is initialized (either ASR or speaker ID)
      if (_sherpaService.isInitialized) {
        setState(() {
          _statusMessage =
              'Ready to record. Read the script below aloud '
              '(about $_requiredRecordingSeconds seconds).';
        });
        debugPrint('[VOICE_REG] Service ready for voice registration');
      } else {
        setState(() {
          _statusMessage =
              'Voice service not available. You can skip this step if needed.';
        });
        debugPrint('[VOICE_REG] Service not available');
      }
    } catch (e) {
      debugPrint('[VOICE_REG] Error with service: $e');
      if (!mounted) {
        return;
      }
      setState(() {
        _statusMessage =
            'Voice service temporarily unavailable. You can skip this step.';
      });
    }
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      // Check and request permission
      if (!await _audioRecorder.hasPermission()) {
        setState(() {
          _statusMessage = 'Microphone permission required';
        });
        return;
      }

      // Start recording
      const recordConfig = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: _sampleRate,
        numChannels: 1,
      );

      final stream = await _audioRecorder.startStream(recordConfig);

      setState(() {
        _isRecording = true;
        _recordingSeconds = 0;
        _statusMessage =
            'Recording... read the script below at your natural pace';
      });

      // CRITICAL: Disable VAD during voice registration
      // VAD filters out silence and only passes speech segments, which can cause
      // "Not enough audio data" errors during speaker registration
      debugPrint('[VOICE_REG] Disabling VAD for voice registration');
      _sherpaService.setVadEnabled(enabled: false);

      // Start listening to stream
      await _sherpaService.startListening();

      // Start recording timer
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (
        final timer,
      ) {
        setState(() {
          _recordingSeconds++;
        });

        if (_recordingSeconds >= _requiredRecordingSeconds) {
          _stopRecording();
        }
      });

      // Process audio stream
      stream.listen((final data) {
        _sherpaService.processAudioBuffer(data, _sampleRate);
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Failed to start recording: $e';
        _isRecording = false;
      });
      // Re-enable VAD on error
      _sherpaService.setVadEnabled(enabled: true);
    }
  }

  Future<void> _stopRecording() async {
    _recordingTimer?.cancel();

    try {
      // Get the cubit before async operations
      final cubit = context.read<OnboardingCubit>();
      final userName = cubit.getCurrentDisplayName();

      await _audioRecorder.stop();

      setState(() {
        _isRecording = false;
        _isProcessing = true;
        _statusMessage = 'Processing your voice...';
      });

      // Check if we have enough audio data
      if (!_sherpaService.canRegisterSpeaker) {
        setState(() {
          _isProcessing = false;
          _statusMessage =
              'Not enough audio data. Please try again with a longer recording.';
        });
        await _sherpaService.stopListening();
        // Re-enable VAD for normal operation
        debugPrint('[VOICE_REG] Re-enabling VAD after registration failure');
        _sherpaService.setVadEnabled(enabled: true);
        return;
      }

      // Register the speaker
      final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';

      final success = await _sherpaService.registerSpeaker(userName, userId);

      await _sherpaService.stopListening();

      // Re-enable VAD for normal operation
      debugPrint('[VOICE_REG] Re-enabling VAD after registration complete');
      _sherpaService.setVadEnabled(enabled: true);

      setState(() {
        _isProcessing = false;
        _registrationComplete = success;
        _statusMessage = success
            ? 'Voice registration complete!'
            : 'Failed to register voice. Please try again.';
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Failed to process recording: $e';
        _isRecording = false;
        _isProcessing = false;
      });
      // Re-enable VAD on error
      debugPrint('[VOICE_REG] Re-enabling VAD after registration error');
      _sherpaService.setVadEnabled(enabled: true);
    }
  }

  Future<void> _handleSkip() async {
    // Skip speaker registration and continue with onboarding
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<OnboardingCubit>();

    try {
      // Complete onboarding before going to permissions
      await cubit.completeOnboarding();
      if (mounted) {
        await navigator.pushNamed('/permissions');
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
  }

  Future<void> _handleContinue() async {
    if (_registrationComplete) {
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final cubit = context.read<OnboardingCubit>();

      try {
        // Complete onboarding before going to permissions
        await cubit.completeOnboarding();
        if (mounted) {
          await navigator.pushNamed('/permissions');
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
    }
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Voice Registration',
    canGoBack: true,
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            Text(
              'Voice Registration',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Register your voice for enhanced security and speaker identification',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Standardized enrollment script (APP-311): everyone reads
            // the same passage plus their own safewords, so every
            // voiceprint gets the same phonetic coverage.
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your reading script',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'When recording starts, read this aloud at your '
                      'natural pace:',
                      style: TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 12),
                    for (final (index, line) in _scriptLines.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('${index + 1}.  $line'),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Recording button
            Center(
              child: GestureDetector(
                onTap: _isProcessing ? null : _toggleRecording,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecording
                        ? Colors.red
                        : (_registrationComplete
                              ? Colors.green
                              : Theme.of(context).primaryColor),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (_isRecording
                                    ? Colors.red
                                    : Theme.of(context).primaryColor)
                                .withValues(alpha: 0.3),
                        spreadRadius: 2,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isRecording
                        ? Icons.stop
                        : (_registrationComplete ? Icons.check : Icons.mic),
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Recording progress
            if (_isRecording)
              Column(
                children: [
                  LinearProgressIndicator(
                    value: _recordingSeconds / _requiredRecordingSeconds,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.red),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_recordingSeconds / $_requiredRecordingSeconds seconds',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),

            const SizedBox(height: 24),

            // Status message
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _statusMessage,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 24),

            // Suggested talking script with active safewords
            if (_activeSafewords.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.mic_outlined,
                          color: Colors.blue[700],
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Suggested Talking Script',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[700],
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Practice saying these active safewords during recording:',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _activeSafewords
                          .map(
                            (final safeword) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.blue[300]!),
                              ),
                              child: Text(
                                '"$safeword"',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: Colors.blue[900],
                                    ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isRecording || _isProcessing
                        ? null
                        : _handleSkip,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.grey),
                    ),
                    child: const Text(
                      'Skip for now',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _registrationComplete ? _handleContinue : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Continue',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    ),
  );
}
