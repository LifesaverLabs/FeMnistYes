// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
// Project imports:
import 'package:safeword/service/audio_windowing.dart';
import 'package:safeword/service/phrase_config_manager.dart';
import 'package:safeword/service/phrase_detector.dart';
import 'package:safeword/service/secure_config.dart';
import 'package:safeword/service/sherpa_model_initializer.dart';
import 'package:safeword/service/speaker_discriminator.dart';
import 'package:safeword/service/speaker_embedding_storage.dart';
// Package imports:
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

/// Event containing detected phrase information
class PhraseDetection {
  PhraseDetection({
    required this.phrase,
    required this.matchedText,
    required this.confidence,
    required this.timestamp,
    required this.action,
    this.speakerId,
  });
  final String phrase;
  final String matchedText;
  final String? speakerId;
  final double confidence;
  final DateTime timestamp;
  final String action;
}

/// Service for sherpa_onnx ASR and speaker identification
/// This is an experimental service that should only be used when feature flag is enabled
class SherpaOnnxService {
  factory SherpaOnnxService() => _instance;
  SherpaOnnxService._internal();
  // Singleton instance
  static final SherpaOnnxService _instance = SherpaOnnxService._internal();

  // ASR components
  sherpa_onnx.OnlineRecognizer? _recognizer;
  sherpa_onnx.OnlineStream? _stream;

  // Speaker identification components
  sherpa_onnx.SpeakerEmbeddingExtractor? _speakerExtractor;
  sherpa_onnx.OnlineStream? _speakerStream;
  sherpa_onnx.SpeakerEmbeddingManager? _speakerManager;

  // Voice Activity Detection
  sherpa_onnx.VoiceActivityDetector? _vad;
  bool _vadEnabled =
      false; // DISABLED: VAD discards all speech even at threshold 0.05
  // TODO(dmc): Find alternative VAD model or fix Silero VAD configuration
  // For now, processing all audio directly (no filtering) which works reliably.
  // Can be re-enabled with setVadEnabled(enabled: true) once VAD issue is resolved.

  // Audio handling
  StreamController<String>? _transcriptionController;
  StreamController<PhraseDetection>? _detectionController;

  // Phrase detection
  PhraseDetector? _phraseDetector;

  // State management
  bool _isInitialized = false;
  bool _isListening = false;
  bool _isInitializing = false;

  // Test mode support
  bool _testMode = false;
  bool _testModeInitialized = true;
  bool _testModeListening = false;

  // Sliding window for phrase detection across utterances
  final List<String> _recentTranscriptions = [];
  static const int _maxTranscriptionHistory = 5;

  // Track recently detected phrases to avoid duplicates
  final Map<String, DateTime> _recentlyDetectedPhrases = {};
  static const Duration _duplicateDetectionWindow = Duration(seconds: 5);

  // Track recent transcriptions to prevent ASR duplicates while allowing authentic repetitions
  String _lastTranscription = '';
  DateTime? _lastTranscriptionTime;
  // Short cooldown for exact duplicates (ASR artifacts)
  static const Duration _exactDuplicateCooldown = Duration(milliseconds: 200);
  // Longer cooldown for preventing single-word cascade into multi-word phrases
  final Map<String, DateTime> _singleWordHistory = {};
  static const Duration _singleWordCooldown = Duration(milliseconds: 800);

  // Rolling audio buffer for speaker identification (APP-311). Sized in
  // seconds, not chunks: long enough to hold a full enrollment script
  // read, and the probe takes only its trailing seconds.
  final List<Float32List> _audioBufferForSpeaker = [];
  int _speakerSampleRate = 16000;

  /// Rolling buffer cap — must exceed the enrollment script duration.
  static const double speakerBufferSeconds = 90;

  /// Probe window around a detected safeword: enough to cover the
  /// utterance plus a little lead-in, short enough to stay one speaker.
  static const double probeWindowSeconds = 3;

  /// Enrollment slicing: overlapping windows become voiceprint samples.
  static const double enrollmentWindowSeconds = 3;
  static const double enrollmentHopSeconds = 1.5;

  // Feature flag check
  bool get isEnabled => SecureConfig.sherpaExperimentEnabled;

  // Public streams. Created on first listen so the simulate* affordances
  // (and UI previews) work without a full native initialize().
  Stream<String> get transcriptionStream =>
      (_transcriptionController ??= StreamController<String>.broadcast())
          .stream;
  Stream<PhraseDetection> get detectionStream =>
      (_detectionController ??= StreamController<PhraseDetection>.broadcast())
          .stream;

  // Public getters
  bool get isInitialized => _testMode ? _testModeInitialized : _isInitialized;
  bool get isListening => _testMode ? _testModeListening : _isListening;

  /// Initialize the sherpa_onnx service
  Future<void> initialize() async {
    if (!isEnabled) {
      debugPrint('[SHERPA_EXPERIMENT] Service is disabled by feature flag');
      return;
    }

    if (_isInitialized) {
      debugPrint('[SHERPA_EXPERIMENT] Service already initialized');
      return;
    }

    if (_isInitializing) {
      debugPrint(
        '[SHERPA_EXPERIMENT] Service is already being initialized, skipping...',
      );
      return;
    }

    _isInitializing = true;

    try {
      debugPrint('[SHERPA_EXPERIMENT] Initializing sherpa_onnx service...');

      // Create or recreate stream controllers if needed
      _transcriptionController ??= StreamController<String>.broadcast();
      _detectionController ??= StreamController<PhraseDetection>.broadcast();

      // Initialize sherpa-onnx bindings - CRITICAL!
      // This is safe to call multiple times
      debugPrint('[SHERPA_EXPERIMENT] Initializing sherpa_onnx bindings...');
      try {
        sherpa_onnx.initBindings();
      } catch (e) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Bindings already initialized or error: $e',
        );
      }

      // Note: 'Online' in sherpa_onnx refers to streaming/real-time processing,
      // NOT internet connectivity. All processing is done on-device with no
      // external data transmission.

      // Initialize models using SherpaModelInitializer
      final modelInitializer = SherpaModelInitializer();
      final modelResult = await modelInitializer.startInitialization();

      if (!modelResult.success) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Model initialization failed: ${modelResult.error}',
        );
        _isInitialized = false;
        _isInitializing = false;
        return;
      }

      final modelPaths = modelResult.modelPaths;
      debugPrint('[SHERPA_EXPERIMENT] Models initialized successfully');

      // Configure the transducer model (using zipformer for the 20M model)
      debugPrint('[SHERPA_EXPERIMENT] Creating transducer config...');
      final encoderPath = modelPaths['encoder.onnx'] ?? '';
      final decoderPath = modelPaths['decoder.onnx'] ?? '';
      final joinerPath = modelPaths['joiner.onnx'] ?? '';
      final tokensPath = modelPaths['tokens.txt'] ?? '';

      debugPrint('[SHERPA_EXPERIMENT] Model paths:');
      debugPrint('[SHERPA_EXPERIMENT]   encoder: $encoderPath');
      debugPrint('[SHERPA_EXPERIMENT]   decoder: $decoderPath');
      debugPrint('[SHERPA_EXPERIMENT]   joiner: $joinerPath');
      debugPrint('[SHERPA_EXPERIMENT]   tokens: $tokensPath');

      final transducer = sherpa_onnx.OnlineTransducerModelConfig(
        encoder: encoderPath,
        decoder: decoderPath,
        joiner: joinerPath,
      );

      // Create model configuration
      debugPrint('[SHERPA_EXPERIMENT] Creating model config...');
      final modelConfig = sherpa_onnx.OnlineModelConfig(
        transducer: transducer,
        tokens: tokensPath,
        // Let sherpa_onnx auto-detect model type from metadata
      );

      // Create recognizer configuration
      debugPrint('[SHERPA_EXPERIMENT] Creating recognizer config...');
      final config = sherpa_onnx.OnlineRecognizerConfig(
        model: modelConfig,
        rule1MinTrailingSilence:
            0.5, // 500ms - enough time between words in a phrase
        rule2MinTrailingSilence:
            0.3, // 300ms - balanced for natural speech pauses
        rule3MinUtteranceLength:
            0, // No minimum utterance length - detect even single words
      );

      // Initialize the recognizer
      debugPrint('[SHERPA_EXPERIMENT] Creating recognizer instance...');
      try {
        // Check if all ASR model files exist before trying to create recognizer
        final asrModelFiles = [
          encoderPath,
          decoderPath,
          joinerPath,
          tokensPath,
        ];
        bool allAsrFilesExist = true;
        for (final filePath in asrModelFiles) {
          if (!File(filePath).existsSync()) {
            debugPrint(
              '[SHERPA_EXPERIMENT] ASR model file not found: $filePath',
            );
            allAsrFilesExist = false;
          }
        }

        if (!allAsrFilesExist) {
          debugPrint(
            '[SHERPA_EXPERIMENT] Skipping ASR initialization - model files not found',
          );
          debugPrint(
            '[SHERPA_EXPERIMENT] Continuing with speaker identification only...',
          );
        } else {
          // Ensure any previous recognizer is freed first
          if (_recognizer != null) {
            debugPrint('[SHERPA_EXPERIMENT] Freeing previous recognizer...');
            _recognizer!.free();
            _recognizer = null;
          }

          _recognizer = sherpa_onnx.OnlineRecognizer(config);
          debugPrint('[SHERPA_EXPERIMENT] Recognizer created successfully');
        }
      } catch (e) {
        debugPrint('[SHERPA_EXPERIMENT] Failed to create recognizer: $e');
        // Don't rethrow - continue with speaker identification only
        debugPrint(
          '[SHERPA_EXPERIMENT] Will continue with speaker identification only',
        );
      }

      // Initialize phrase detector
      debugPrint('[SHERPA_EXPERIMENT] Initializing phrase detector...');

      // Ensure Flutter bindings are available before accessing assets
      try {
        WidgetsFlutterBinding.ensureInitialized();
        debugPrint(
          '[SHERPA_EXPERIMENT] Flutter bindings ensured for phrase detector',
        );
      } catch (e) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Warning: Could not ensure Flutter bindings: $e',
        );
      }

      final configManager = PhraseConfigManager();
      debugPrint(
        '[SHERPA_EXPERIMENT] About to initialize PhraseConfigManager...',
      );

      try {
        await configManager.initialize();
        debugPrint(
          '[SHERPA_EXPERIMENT] PhraseConfigManager.initialize() completed',
        );

        final phraseConfig = configManager.config;
        debugPrint(
          '[SHERPA_EXPERIMENT] Retrieved config: ${phraseConfig != null ? "SUCCESS" : "NULL"}',
        );

        if (phraseConfig != null) {
          debugPrint(
            '[SHERPA_EXPERIMENT] Config has ${phraseConfig.phrases.length} phrases',
          );
          debugPrint(
            '[SHERPA_EXPERIMENT] Case sensitive: ${phraseConfig.caseSensitive}',
          );
          debugPrint(
            '[SHERPA_EXPERIMENT] Allow partial: ${phraseConfig.allowPartialMatches}',
          );

          // Debug: Print first few phrases
          for (int i = 0; i < phraseConfig.phrases.length && i < 3; i++) {
            final phrase = phraseConfig.phrases[i];
            debugPrint(
              '[SHERPA_EXPERIMENT] Phrase $i: "${phrase.phrase}" -> ${phrase.action}',
            );
          }

          _phraseDetector = PhraseDetector(config: phraseConfig);
          debugPrint(
            '[SHERPA_EXPERIMENT] Phrase detector initialized with ${phraseConfig.phrases.length} phrases',
          );

          // Immediate test after creation
          final immediateTest = _phraseDetector!.detectPhrase('break');
          debugPrint(
            '[SHERPA_EXPERIMENT] Immediate test - "break" detection: ${immediateTest?.phrase ?? "NULL"}',
          );
        } else {
          debugPrint(
            '[SHERPA_EXPERIMENT] ERROR: phraseConfig is NULL after initialization',
          );
        }
      } catch (e, stackTrace) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Exception during PhraseConfigManager initialization: $e',
        );
        debugPrint('[SHERPA_EXPERIMENT] Stack trace: $stackTrace');
      }

      _isInitialized = true;

      // Initialize speaker embedding extractor
      debugPrint(
        '[SHERPA_EXPERIMENT] Initializing speaker embedding extractor...',
      );
      try {
        final speakerModelPath = modelPaths['speaker_model'] ?? '';

        // Check if speaker model exists
        if (File(speakerModelPath).existsSync()) {
          final speakerConfig = sherpa_onnx.SpeakerEmbeddingExtractorConfig(
            model: speakerModelPath,
          );

          _speakerExtractor = sherpa_onnx.SpeakerEmbeddingExtractor(
            config: speakerConfig,
          );
          _speakerManager = sherpa_onnx.SpeakerEmbeddingManager(
            _speakerExtractor!.dim,
          );

          debugPrint(
            '[SHERPA_EXPERIMENT] Speaker embedding extractor initialized (dim: ${_speakerExtractor!.dim})',
          );
        } else {
          debugPrint(
            '[SHERPA_EXPERIMENT] Speaker model not found at: $speakerModelPath',
          );
        }
      } catch (e) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Failed to initialize speaker extractor: $e',
        );
        // Continue without speaker identification
      }

      // Initialize Voice Activity Detection
      debugPrint(
        '[SHERPA_EXPERIMENT] Initializing Voice Activity Detection...',
      );
      try {
        final vadModelPath = modelPaths['vad_model'] ?? '';

        // Check if VAD model exists
        if (File(vadModelPath).existsSync()) {
          final vadConfig = sherpa_onnx.VadModelConfig(
            sileroVad: sherpa_onnx.SileroVadModelConfig(
              model: vadModelPath,
              // Very aggressive parameters for maximum sensitivity:
              threshold: 0.05, // Much lower threshold (was: 0.3, default: 0.5)
              minSilenceDuration: 0.2, // Shorter silence duration
              minSpeechDuration: 0.05, // Very short minimum (50ms)
              maxSpeechDuration: 15, // Longer max duration
            ),
          );

          _vad = sherpa_onnx.VoiceActivityDetector(
            config: vadConfig,
            bufferSizeInSeconds: 15, // Longer buffer
          );

          debugPrint(
            '[SHERPA_EXPERIMENT] VAD initialized with VERY SENSITIVE parameters:',
          );
          debugPrint(
            '  - threshold: 0.05 (extremely sensitive - may pick up noise)',
          );
          debugPrint('  - minSilenceDuration: 0.2s');
          debugPrint('  - minSpeechDuration: 0.05s (50ms)');
          debugPrint('  - maxSpeechDuration: 15.0s');
          debugPrint('  - bufferSize: 15s');
          debugPrint(
            '  - WARNING: This will detect almost any sound as speech',
          );
        } else {
          debugPrint(
            '[SHERPA_EXPERIMENT] VAD model not found at: $vadModelPath',
          );
          debugPrint('[SHERPA_EXPERIMENT] Continuing without VAD filtering');
        }
      } catch (e) {
        debugPrint('[SHERPA_EXPERIMENT] Failed to initialize VAD: $e');
        // Continue without VAD
      }

      // Mark as initialized if at least speaker identification is available
      _isInitialized = _speakerExtractor != null || _recognizer != null;

      if (_isInitialized) {
        debugPrint('[SHERPA_EXPERIMENT] Service initialized successfully');
        if (_recognizer == null) {
          debugPrint(
            '[SHERPA_EXPERIMENT] NOTE: ASR not available, speaker identification only',
          );
        }
        if (_speakerExtractor == null) {
          debugPrint(
            '[SHERPA_EXPERIMENT] NOTE: Speaker identification not available',
          );
        }
        if (_vad == null) {
          debugPrint(
            '[SHERPA_EXPERIMENT] NOTE: VAD not available, all audio will be processed',
          );
        } else {
          debugPrint(
            '[SHERPA_EXPERIMENT] VAD enabled - only speech segments will be processed',
          );
        }
      } else {
        debugPrint(
          '[SHERPA_EXPERIMENT] Service initialization failed - no components available',
        );
      }
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Failed to initialize: $e');
      _isInitialized = false;
      rethrow;
    } finally {
      _isInitializing = false;
    }
  }

  /// Start listening for audio input
  Future<void> startListening() async {
    if (!isEnabled) {
      debugPrint(
        '[SHERPA_EXPERIMENT] Cannot start listening - service disabled',
      );
      return;
    }

    if (!_isInitialized) {
      debugPrint(
        '[SHERPA_EXPERIMENT] Cannot start listening - service not initialized',
      );
      return;
    }

    if (_isListening) {
      debugPrint('[SHERPA_EXPERIMENT] Already listening');
      return;
    }

    try {
      // Clear any stale transcription data from previous sessions
      _recentTranscriptions.clear();
      _recentlyDetectedPhrases.clear();
      _audioBufferForSpeaker.clear();
      // Also clear the phrase detector's internal buffer
      _phraseDetector?.clearBuffer();
      debugPrint(
        '[SHERPA_EXPERIMENT] Cleared buffers for new listening session',
      );

      // Create a new stream for this listening session
      if (_recognizer != null) {
        _stream = _recognizer!.createStream();
        debugPrint('[SHERPA_EXPERIMENT] Created ASR stream');
      }

      // Create speaker stream if speaker extractor is available
      if (_speakerExtractor != null) {
        _speakerStream = _speakerExtractor!.createStream();
        debugPrint('[SHERPA_EXPERIMENT] Created speaker stream');
      }

      // Ensure we have at least one stream
      if (_stream == null && _speakerStream == null) {
        throw Exception(
          'No streams available - neither ASR nor speaker identification',
        );
      }

      _isListening = true;

      debugPrint('[SHERPA_EXPERIMENT] Started listening');
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Failed to start listening: $e');
      _isListening = false;
      rethrow;
    }
  }

  /// Stop listening for audio input
  Future<void> stopListening() async {
    if (!_isListening) {
      debugPrint('[SHERPA_EXPERIMENT] Not currently listening');
      return;
    }

    try {
      // Free the stream resources
      _stream?.free();
      _stream = null;

      // Free speaker stream if exists
      _speakerStream?.free();
      _speakerStream = null;

      // Reset VAD if available
      _vad?.reset();

      _isListening = false;
      _recentTranscriptions.clear();
      _recentlyDetectedPhrases.clear();
      _audioBufferForSpeaker.clear();
      // Also clear the phrase detector's internal buffer
      _phraseDetector?.clearBuffer();

      debugPrint('[SHERPA_EXPERIMENT] Stopped listening');
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Error stopping listening: $e');
    }
  }

  /// Process audio buffer for transcription and/or speaker identification
  void processAudioBuffer(final Uint8List audioData, final int sampleRate) {
    if (!_isListening) {
      debugPrint('[SHERPA_EXPERIMENT] Cannot process audio - not listening');
      return;
    }

    // Check if we have at least one processing capability
    if (_stream == null && _speakerStream == null) {
      debugPrint(
        '[SHERPA_EXPERIMENT] Cannot process audio - no streams available',
      );
      return;
    }

    try {
      // Convert Uint8List to Float32List as required by sherpa_onnx
      final samples = _convertToFloat32(audioData);

      // Apply VAD filtering if available
      if (_vad != null && _vadEnabled) {
        // Feed samples to VAD
        _vad!.acceptWaveform(samples);

        // Process speech segments detected by VAD
        while (!_vad!.isEmpty()) {
          if (_vad!.isDetected()) {
            final segment = _vad!.front();
            final durationMs = (segment.samples.length / sampleRate * 1000)
                .toInt();
            debugPrint(
              '[SHERPA_EXPERIMENT] VAD detected speech segment: ${segment.samples.length} samples (${durationMs}ms)',
            );
            debugPrint(
              '[SHERPA_EXPERIMENT] VAD segment start: ${segment.start}',
            );

            // IMPORTANT: Sherpa-ONNX VAD returns the complete speech segment
            // including buffered audio from BEFORE the minSpeechDuration threshold.
            // The segment.start indicates where speech was detected to begin.

            // Process only the speech segment
            _processAudioSamples(segment.samples, sampleRate);

            _vad!.pop(); // Remove processed segment
          } else {
            _vad!.pop(); // Remove non-speech segment
            debugPrint('[SHERPA_EXPERIMENT] VAD discarded non-speech segment');
          }
        }
      } else {
        // No VAD - process all audio
        _processAudioSamples(samples, sampleRate);
      }
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Error processing audio: $e');
      debugPrint('[SHERPA_EXPERIMENT] Stack trace: ${StackTrace.current}');
    }
  }

  /// Process audio samples (internal method called after VAD filtering)
  void _processAudioSamples(final Float32List samples, final int sampleRate) {
    // Process ASR if available
    if (_stream != null && _recognizer != null) {
      // Accept samples into the stream
      _stream!.acceptWaveform(samples: samples, sampleRate: sampleRate);

      // Check if recognizer is ready to decode
      while (_recognizer!.isReady(_stream!)) {
        debugPrint('[SHERPA_EXPERIMENT] Recognizer ready, decoding...');
        _recognizer!.decode(_stream!);
      }

      // Get the current result (partial or final)
      final result = _recognizer!.getResult(_stream!);
      if (result.text.isNotEmpty) {
        debugPrint("[SHERPA_EXPERIMENT] Transcription: '${result.text}'");
        // For keyword spotting, process every partial result immediately
        _handleTranscription(result.text);
      }

      // Check if we've reached an endpoint (end of utterance)
      if (_recognizer!.isEndpoint(_stream!)) {
        debugPrint('[SHERPA_EXPERIMENT] Endpoint detected, resetting stream');
        // Process final result before reset
        if (result.text.isNotEmpty) {
          _handleTranscription(result.text);
        }
        // Reset the stream for the next utterance
        _recognizer!.reset(_stream!);
      }
    }

    // Process speaker identification if available
    if (_speakerStream != null) {
      _speakerStream!.acceptWaveform(samples: samples, sampleRate: sampleRate);
      // Keep a rolling buffer of recent audio (APP-311): probes are
      // computed over the trailing seconds of THIS buffer, never over
      // the session-long stream (which mixes both partners' voices).
      _speakerSampleRate = sampleRate;
      _audioBufferForSpeaker.add(samples);
      // Keep only last 5 seconds of audio (at 16kHz)
      AudioWindowing.trimToSeconds(
        _audioBufferForSpeaker,
        sampleRate: sampleRate,
        seconds: speakerBufferSeconds,
      );
    }
  }

  // Buffer to accumulate any leftover byte from previous chunks
  Uint8List? _leftoverByte;

  /// Convert audio data to Float32List
  Float32List _convertToFloat32(final Uint8List audioData) {
    // Create a local variable to avoid reassigning to parameter
    Uint8List processedData = audioData;

    // Handle any leftover byte from previous chunk
    if (_leftoverByte != null) {
      // Prepend the leftover byte to current data
      final combined = Uint8List(1 + processedData.length);
      combined[0] = _leftoverByte![0];
      combined.setRange(1, combined.length, processedData);
      processedData = combined;
      _leftoverByte = null;
    }

    // If we have an odd number of bytes, save the last byte for next chunk
    if (processedData.length % 2 != 0) {
      _leftoverByte = Uint8List(1);
      _leftoverByte![0] = processedData[processedData.length - 1];
      // Process all but the last byte
      processedData = Uint8List.view(
        processedData.buffer,
        processedData.offsetInBytes,
        processedData.length - 1,
      );
    }

    // If the offset is not aligned, we need to copy the data
    if (processedData.offsetInBytes % 2 != 0) {
      final aligned = Uint8List(processedData.length);
      aligned.setRange(0, processedData.length, processedData);
      processedData = aligned;
    }

    // Now we can safely create Int16List view
    final int16Buffer = processedData.buffer.asInt16List(
      processedData.offsetInBytes,
      processedData.length ~/ 2,
    );

    final float32Buffer = Float32List(int16Buffer.length);

    for (int i = 0; i < int16Buffer.length; i++) {
      // Normalize to [-1, 1] range
      float32Buffer[i] = int16Buffer[i] / 32768.0;
    }

    return float32Buffer;
  }

  /// Check if a phrase was recently detected (within the duplicate window)
  bool _wasRecentlyDetected(final String phrase) {
    final lastDetection = _recentlyDetectedPhrases[phrase];
    if (lastDetection == null) {
      return false;
    }

    final now = DateTime.now();
    if (now.difference(lastDetection) > _duplicateDetectionWindow) {
      // Remove old detection
      _recentlyDetectedPhrases.remove(phrase);
      return false;
    }
    return true;
  }

  /// Mark a phrase as detected
  void _markPhraseDetected(final String phrase) {
    _recentlyDetectedPhrases[phrase] = DateTime.now();

    // Clean up old detections
    _recentlyDetectedPhrases.removeWhere(
      (final key, final value) =>
          DateTime.now().difference(value) > _duplicateDetectionWindow,
    );
  }

  /// Compute speaker embedding when a phrase is detected.
  ///
  /// APP-311: the embedding is computed over ONLY the trailing
  /// [probeWindowSeconds] of audio — the safeword utterance itself —
  /// on a fresh extractor stream. The old code computed over the
  /// session-long stream, mixing both partners' voices into one
  /// embedding that resembled nobody.
  Future<String?> _computeSpeakerEmbedding() async {
    if (_speakerExtractor == null) {
      return null;
    }

    try {
      final probeAudio = AudioWindowing.takeRecent(
        _audioBufferForSpeaker,
        sampleRate: _speakerSampleRate,
        seconds: probeWindowSeconds,
      );
      if (probeAudio.isEmpty) {
        debugPrint('[SHERPA_EXPERIMENT] No recent audio for speaker probe');
        return null;
      }

      final embedding = _computeEmbeddingForAudio(probeAudio);
      if (embedding == null || embedding.isEmpty) {
        debugPrint('[SHERPA_EXPERIMENT] Speaker embedding is empty');
        return null;
      }

      // Discriminative identification (APP-311): margin-aware, so a
      // same-register couple gets an honest 'uncertain' instead of a
      // coin flip.
      final storage = SpeakerEmbeddingStorage();
      final match = await storage.identifySpeakerDetailed(embedding.toList());

      switch (match.decision) {
        case SpeakerDecision.matched:
          debugPrint(
            '[SHERPA_EXPERIMENT] Identified speaker: '
            '${match.profile!.name} '
            '(similarity ${match.similarity.toStringAsFixed(3)}, '
            'margin ${match.margin.toStringAsFixed(3)})',
          );
          return match.profile!.name;
        case SpeakerDecision.uncertain:
          final speakerId =
              'Uncertain (${match.profile?.name} or ${match.runnerUp?.name})';
          debugPrint('[SHERPA_EXPERIMENT] $speakerId');
          return speakerId;
        case SpeakerDecision.unknown:
          final speakerId =
              'Unknown (${embedding[0].toStringAsFixed(2)}_${embedding[1].toStringAsFixed(2)})';
          debugPrint('[SHERPA_EXPERIMENT] Unknown speaker: $speakerId');
          return speakerId;
      }
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Error computing speaker embedding: $e');
      return null;
    }
  }

  /// Computes an embedding for a specific slice of audio on a FRESH
  /// extractor stream (never the session-long one). Returns null when
  /// the slice is too short for the extractor.
  Float32List? _computeEmbeddingForAudio(final Float32List audio) {
    final extractor = _speakerExtractor;
    if (extractor == null) {
      return null;
    }
    final stream = extractor.createStream();
    try {
      stream.acceptWaveform(samples: audio, sampleRate: _speakerSampleRate);
      if (!extractor.isReady(stream)) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Audio slice too short for an embedding '
          '(${(audio.length / _speakerSampleRate).toStringAsFixed(2)}s)',
        );
        return null;
      }
      return extractor.compute(stream);
    } finally {
      stream.free();
    }
  }

  /// Handle transcription results
  Future<void> _handleTranscription(final String text) async {
    debugPrint('[SHERPA_EXPERIMENT] Transcription: $text');
    debugPrint('[SHERPA_EXPERIMENT] handleTranscription called with: "$text"');

    final now = DateTime.now();
    final trimmedText = text.trim();
    debugPrint('[SHERPA_EXPERIMENT] Trimmed text: "$trimmedText"');

    // Check for exact duplicate (ASR artifact)
    if (trimmedText == _lastTranscription &&
        _lastTranscriptionTime != null &&
        now.difference(_lastTranscriptionTime!) < _exactDuplicateCooldown) {
      debugPrint(
        '[SHERPA_EXPERIMENT] Skipping exact duplicate transcription within cooldown',
      );
      return;
    }

    // Check if this is a single word that was recently transcribed
    final words = trimmedText.split(' ');
    if (words.length == 1) {
      final lastSeen = _singleWordHistory[trimmedText.toLowerCase()];
      if (lastSeen != null && now.difference(lastSeen) < _singleWordCooldown) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Skipping repeated single word "$trimmedText" within cooldown',
        );
        // Update the timestamp but don't process
        _singleWordHistory[trimmedText.toLowerCase()] = now;
        return;
      }
      _singleWordHistory[trimmedText.toLowerCase()] = now;

      // Clean up old single word history
      _singleWordHistory.removeWhere(
        (final key, final value) => now.difference(value) > _singleWordCooldown,
      );
    }

    // Update last transcription tracking
    _lastTranscription = trimmedText;
    _lastTranscriptionTime = now;

    // Emit transcription event
    _transcriptionController?.add(text);

    // Add to recent transcriptions for sliding window detection
    _recentTranscriptions.add(trimmedText);
    if (_recentTranscriptions.length > _maxTranscriptionHistory) {
      _recentTranscriptions.removeAt(0);
    }

    // Check for phrase detections
    debugPrint(
      '[SHERPA_EXPERIMENT] About to check phrase detector. Null check: ${_phraseDetector == null}',
    );
    if (_phraseDetector != null) {
      debugPrint(
        '[SHERPA_EXPERIMENT] Running phrase detection on: "$trimmedText"',
      );

      // First check the current transcription using trimmed text for accurate matching
      final currentDetections = _phraseDetector!.detectAllPhrases(trimmedText);
      debugPrint(
        '[SHERPA_EXPERIMENT] Found ${currentDetections.length} detections',
      );

      for (final detection in currentDetections) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Processing detection: "${detection.phrase}" action: ${detection.action}',
        );
        if (!_wasRecentlyDetected(detection.phrase)) {
          debugPrint(
            '[SHERPA_EXPERIMENT] Phrase detected in current: ${detection.phrase}',
          );
          // Compute speaker ID for this specific detection
          final speakerId = await _computeSpeakerEmbedding();

          // Add detection with speaker ID
          final detectionWithSpeaker = PhraseDetection(
            phrase: detection.phrase,
            matchedText: detection.matchedText,
            speakerId: speakerId,
            confidence: detection.confidence,
            timestamp: detection.timestamp,
            action: detection.action,
          );
          _detectionController?.add(detectionWithSpeaker);
          _markPhraseDetected(detection.phrase);
        }
      }

      /* 
      // Also check combined recent transcriptions for phrases split across utterances
      if (_recentTranscriptions.length > 1) {
        // Check last 2 transcriptions combined
        final combined2 = _recentTranscriptions
            .sublist(
              _recentTranscriptions.length >= 2
                  ? _recentTranscriptions.length - 2
                  : 0,
            )
            .join(' ');
        final combined2Detections = _phraseDetector!.detectAllPhrases(
          combined2,
        );
        for (final detection in combined2Detections) {
          // Avoid duplicate detections
          if (!currentDetections.any(
                (final d) => d.phrase == detection.phrase,
              ) &&
              !_wasRecentlyDetected(detection.phrase)) {
            debugPrint(
              '[SHERPA_EXPERIMENT] Phrase detected across utterances: ${detection.phrase}',
            );
            // Compute speaker ID for this specific detection
            final speakerId = await _computeSpeakerEmbedding();

            // Add detection with speaker ID
            final detectionWithSpeaker = PhraseDetection(
              phrase: detection.phrase,
              matchedText: detection.matchedText,
              speakerId: speakerId,
              confidence: detection.confidence,
              timestamp: detection.timestamp,
              action: detection.action,
            );
            _detectionController?.add(detectionWithSpeaker);
            _markPhraseDetected(detection.phrase);
          }
        }

        // For very short utterances, also check last 3 combined

        if (_recentTranscriptions.length > 2 && text.split(' ').length <= 2) {
          final combined3 = _recentTranscriptions
              .sublist(
                _recentTranscriptions.length >= 3
                    ? _recentTranscriptions.length - 3
                    : 0,
              )
              .join(' ');
          final combined3Detections = _phraseDetector!.detectAllPhrases(
            combined3,
          );
          for (final detection in combined3Detections) {
            // Avoid duplicate detections
            if (!currentDetections.any(
                  (final d) => d.phrase == detection.phrase,
                ) &&
                !combined2Detections.any(
                  (final d) => d.phrase == detection.phrase,
                ) &&
                !_wasRecentlyDetected(detection.phrase)) {
              debugPrint(
                '[SHERPA_EXPERIMENT] Phrase detected in extended window: ${detection.phrase}',
              );
              _detectionController?.add(detection);
              _markPhraseDetected(detection.phrase);
            }
          }
        }
      }
      */
    }
  }

  // Model extraction is now handled by SherpaModelInitializer.extractModels()
  // This ensures consistency across the codebase

  /// Register a speaker's voice with their name.
  ///
  /// APP-311: the enrollment recording (the standardized script read) is
  /// sliced into overlapping windows and each window becomes a separate
  /// voiceprint sample — one profile, many renditions. The old code
  /// averaged the whole recording into a single fragile vector.
  Future<bool> registerSpeaker(final String name, final String userId) async {
    if (_speakerExtractor == null) {
      debugPrint('[SHERPA_EXPERIMENT] Speaker extractor not initialized');
      return false;
    }

    try {
      final windows = AudioWindowing.slidingWindows(
        _audioBufferForSpeaker,
        sampleRate: _speakerSampleRate,
        windowSeconds: enrollmentWindowSeconds,
        hopSeconds: enrollmentHopSeconds,
      );
      final samples = <List<double>>[];
      for (final window in windows) {
        final embedding = _computeEmbeddingForAudio(window);
        if (embedding != null && embedding.isNotEmpty) {
          samples.add(embedding.toList());
        }
      }

      if (samples.isEmpty) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Not enough audio data for speaker '
          'registration (${windows.length} windows, 0 embeddings)',
        );
        return false;
      }

      debugPrint(
        '[SHERPA_EXPERIMENT] Enrollment produced ${samples.length} '
        'voiceprint samples from ${windows.length} windows',
      );

      // Create speaker profile with every rendition of the voice.
      final profile = SpeakerProfile(
        id: userId,
        name: name,
        embeddings: samples,
        registeredAt: DateTime.now(),
      );

      // Save to storage
      final storage = SpeakerEmbeddingStorage();
      final success = await storage.saveProfile(profile);

      if (success) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Successfully registered speaker: $name',
        );

        // Update the speaker manager with the new profile
        if (_speakerManager != null) {
          _speakerManager!.add(
            name: name,
            embedding: Float32List.fromList(samples.first),
          );
        }
      } else {
        debugPrint('[SHERPA_EXPERIMENT] Failed to save speaker profile');
      }

      return success;
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Error registering speaker: $e');
      return false;
    }
  }

  /// Whether enough audio is buffered for at least one enrollment window.
  bool get canRegisterSpeaker {
    if (_speakerExtractor == null) {
      return false;
    }
    final buffered = _audioBufferForSpeaker.fold<int>(
      0,
      (final sum, final c) => sum + c.length,
    );
    return buffered >= (enrollmentWindowSeconds * _speakerSampleRate).round();
  }

  /// Get the required audio duration for speaker registration (in seconds)
  double get requiredAudioDuration =>
      8; // CAM++ model typically needs ~5 seconds

  /// Clear transcription buffer and recent phrase detections
  void clearTranscriptionBuffer() {
    _recentTranscriptions.clear();
    _recentlyDetectedPhrases.clear();
    // Also clear the phrase detector's internal buffer
    _phraseDetector?.clearBuffer();
    debugPrint('[SHERPA_EXPERIMENT] Transcription buffer cleared');
  }

  /// Clean up resources
  void dispose() {
    stopListening();
    _transcriptionController?.close();
    _detectionController?.close();
    _recognizer?.free();
    _recognizer = null;
    _stream = null;
    _vad?.free();
    _vad = null;
    _isInitialized = false;
    // Set controllers to null so they can be recreated
    _transcriptionController = null;
    _detectionController = null;
  }

  /// Enable or disable VAD filtering
  void setVadEnabled({required final bool enabled}) {
    _vadEnabled = enabled;
    debugPrint('[SHERPA_EXPERIMENT] VAD ${enabled ? "enabled" : "disabled"}');
  }

  /// Check if VAD is available and enabled
  bool get isVadEnabled => _vad != null && _vadEnabled;

  /// Enable test mode for unit testing
  /// This allows tests to control the service state and inject test data
  void enableTestMode({
    final bool isInitialized = true,
    final bool isListening = false,
  }) {
    _testMode = true;
    _testModeInitialized = isInitialized;
    _testModeListening = isListening;

    // Ensure stream controllers exist for test mode
    _transcriptionController ??= StreamController<String>.broadcast();
    _detectionController ??= StreamController<PhraseDetection>.broadcast();
  }

  /// Disable test mode and return to normal operation
  void disableTestMode() {
    _testMode = false;
    _testModeInitialized = true;
    _testModeListening = false;
  }

  /// Check if service is in test mode
  bool get isInTestMode => _testMode;

  /// Set test mode listening state
  void setTestModeListening({required final bool listening}) {
    if (_testMode) {
      _testModeListening = listening;
    }
  }

  /// Test method to simulate transcription (for UI testing)
  void simulateTranscription(final String text) {
    if (_transcriptionController?.hasListener ?? false) {
      _transcriptionController?.add(text);
    }
  }

  /// Test method to simulate phrase detection (for UI testing)
  void simulatePhraseDetection(final String phrase, final String action) {
    if (_detectionController?.hasListener ?? false) {
      _detectionController?.add(
        PhraseDetection(
          phrase: phrase,
          matchedText: phrase,
          speakerId: 'Test User',
          confidence: 0.95,
          timestamp: DateTime.now(),
          action: action,
        ),
      );
    }
  }
}
