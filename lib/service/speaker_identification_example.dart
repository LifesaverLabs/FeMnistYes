// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:steadyyes/service/tflite_speaker_identification_service.dart';
import 'package:steadyyes/utilities/audio_feature_extractor.dart';

/// Example usage of TFLite Speaker Identification Service
class SpeakerIdentificationExample {
  final TFLiteSpeakerIdentificationService _speakerService =
      TFLiteSpeakerIdentificationService();
  final AudioRecorder _audioRecorder = AudioRecorder();

  /// Initialize the speaker identification service
  Future<void> initialize() async {
    // Initialize with a speaker embedding model
    // You'll need to add a TFLite model to your assets
    await _speakerService.initialize(
      modelPath: 'assets/models/speaker_embedding_model.tflite',
    );
  }

  /// Record audio and register a new speaker
  Future<bool> registerNewSpeaker(final String speakerName) async {
    try {
      // Check microphone permission
      if (!await _audioRecorder.hasPermission()) {
        debugPrint('Microphone permission denied');
        return false;
      }

      // Start recording
      final path = '/tmp/speaker_registration_$speakerName.wav';
      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );

      // Record for 3 seconds
      await Future<void>.delayed(const Duration(seconds: 3));

      // Stop recording
      await _audioRecorder.stop();

      // Extract features from recorded audio
      final audioFile = File(path);
      final features = await AudioFeatureExtractor.extractMelSpectrogram(
        audioFile,
      );

      // Register speaker
      final success = await _speakerService.registerSpeaker(
        speakerName,
        features,
      );

      // Clean up
      await audioFile.delete();

      return success;
    } catch (e) {
      debugPrint('Error registering speaker: $e');
      return false;
    }
  }

  /// Record audio and identify the speaker
  Future<String?> identifySpeaker() async {
    try {
      // Check microphone permission
      if (!await _audioRecorder.hasPermission()) {
        debugPrint('Microphone permission denied');
        return null;
      }

      // Start recording
      const path = '/tmp/speaker_identification.wav';
      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );

      // Record for 2 seconds
      await Future<void>.delayed(const Duration(seconds: 2));

      // Stop recording
      await _audioRecorder.stop();

      // Extract features from recorded audio
      final audioFile = File(path);
      final features = await AudioFeatureExtractor.extractMelSpectrogram(
        audioFile,
      );

      // Identify speaker
      final speakerName = await _speakerService.identifySpeaker(features);

      // Clean up
      await audioFile.delete();

      return speakerName;
    } catch (e) {
      debugPrint('Error identifying speaker: $e');
      return null;
    }
  }

  /// Get list of registered speakers
  List<String> getRegisteredSpeakers() =>
      _speakerService.getRegisteredSpeakers();

  /// Remove a registered speaker
  Future<void> removeSpeaker(final String speakerName) async {
    await _speakerService.removeSpeaker(speakerName);
  }

  /// Clean up resources
  void dispose() {
    _speakerService.dispose();
    _audioRecorder.dispose();
  }
}
