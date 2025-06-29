// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

import 'package:steadyyes/service/phrase_config_manager.dart';
import 'package:steadyyes/service/phrase_detector.dart';
import 'package:steadyyes/service/secure_config.dart';
import 'package:steadyyes/service/sherpa_model_initializer.dart';
import 'package:steadyyes/service/speaker_embedding_storage.dart';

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
  static const Duration _duplicateDetectionWindow = Duration(seconds: 2);

  // Buffer for audio samples when phrase is detected
  final List<Float32List> _audioBufferForSpeaker = [];

  // Feature flag check
  bool get isEnabled => SecureConfig.sherpaExperimentEnabled;

  // Public streams
  Stream<String> get transcriptionStream =>
      _transcriptionController?.stream ?? const Stream.empty();
  Stream<PhraseDetection> get detectionStream =>
      _detectionController?.stream ?? const Stream.empty();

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

      // Check if models are already initialized by background process
      final modelInitializer = SherpaModelInitializer();
      Map<String, String> modelPaths;

      if (modelInitializer.isInitialized) {
        debugPrint('[SHERPA_EXPERIMENT] Using pre-initialized models');
        modelPaths = modelInitializer.modelPaths;
      } else {
        debugPrint(
          '[SHERPA_EXPERIMENT] Models not pre-initialized, extracting now...',
        );
        // Get model directory based on platform
        final Directory modelsDir;

        if (Platform.isIOS) {
          // iOS: Models are included in the app bundle
          final appDir = await getApplicationDocumentsDirectory();
          final bundlePath = appDir.parent.path;

          // Models are in the root of the app bundle (Runner.app/)
          final runnerAppPath = path.join(bundlePath, 'Runner.app');
          modelsDir = Directory(runnerAppPath);

          modelPaths = {
            'encoder.onnx': path.join(runnerAppPath, 'encoder.onnx'),
            'decoder.onnx': path.join(runnerAppPath, 'decoder.onnx'),
            'joiner.onnx': path.join(runnerAppPath, 'joiner.onnx'),
            'tokens.txt': path.join(runnerAppPath, 'tokens.txt'),
            'speaker_model': path.join(
              runnerAppPath,
              '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx',
            ),
          };
        } else {
          // Android: Extract from assets once to app directory
          modelsDir = await _extractModelsForAndroid();
          modelPaths = {
            'encoder.onnx': path.join(modelsDir.path, 'encoder.onnx'),
            'decoder.onnx': path.join(modelsDir.path, 'decoder.onnx'),
            'joiner.onnx': path.join(modelsDir.path, 'joiner.onnx'),
            'tokens.txt': path.join(modelsDir.path, 'tokens.txt'),
            'speaker_model': path.join(
              modelsDir.path,
              '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx',
            ),
          };
        }
      }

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
      final configManager = PhraseConfigManager();
      await configManager.initialize();
      final phraseConfig = configManager.config;
      if (phraseConfig != null) {
        _phraseDetector = PhraseDetector(config: phraseConfig);
        debugPrint(
          '[SHERPA_EXPERIMENT] Phrase detector initialized with ${phraseConfig.phrases.length} phrases',
        );
      } else {
        debugPrint('[SHERPA_EXPERIMENT] Warning: No phrase config available');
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

      _isListening = false;
      _recentTranscriptions.clear();
      _recentlyDetectedPhrases.clear();
      _audioBufferForSpeaker.clear();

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
        _speakerStream!.acceptWaveform(
          samples: samples,
          sampleRate: sampleRate,
        );
        // Keep a buffer of recent audio for speaker identification
        _audioBufferForSpeaker.add(samples);
        // Keep only last 5 seconds of audio (at 16kHz)
        while (_audioBufferForSpeaker.length > 50) {
          // ~5 seconds at 100ms chunks
          _audioBufferForSpeaker.removeAt(0);
        }
      }
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Error processing audio: $e');
      debugPrint('[SHERPA_EXPERIMENT] Stack trace: ${StackTrace.current}');
    }
  }

  // Buffer to accumulate any leftover byte from previous chunks
  Uint8List? _leftoverByte;

  /// Convert audio data to Float32List
  Float32List _convertToFloat32(Uint8List audioData) {
    // Handle any leftover byte from previous chunk
    if (_leftoverByte != null) {
      // Prepend the leftover byte to current data
      final combined = Uint8List(1 + audioData.length);
      combined[0] = _leftoverByte![0];
      combined.setRange(1, combined.length, audioData);
      audioData = combined;
      _leftoverByte = null;
    }

    // If we have an odd number of bytes, save the last byte for next chunk
    if (audioData.length % 2 != 0) {
      _leftoverByte = Uint8List(1);
      _leftoverByte![0] = audioData[audioData.length - 1];
      // Process all but the last byte
      audioData = Uint8List.view(
        audioData.buffer,
        audioData.offsetInBytes,
        audioData.length - 1,
      );
    }

    // If the offset is not aligned, we need to copy the data
    if (audioData.offsetInBytes % 2 != 0) {
      final aligned = Uint8List(audioData.length);
      aligned.setRange(0, audioData.length, audioData);
      audioData = aligned;
    }

    // Now we can safely create Int16List view
    final int16Buffer = audioData.buffer.asInt16List(
      audioData.offsetInBytes,
      audioData.length ~/ 2,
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

  /// Compute speaker embedding when a phrase is detected
  Future<String?> _computeSpeakerEmbedding() async {
    if (_speakerExtractor == null ||
        _speakerStream == null ||
        !_speakerExtractor!.isReady(_speakerStream!)) {
      return null;
    }

    try {
      // Compute embedding from the speaker stream
      final embedding = _speakerExtractor!.compute(_speakerStream!);

      if (embedding.isEmpty) {
        debugPrint('[SHERPA_EXPERIMENT] Speaker embedding is empty');
        return null;
      }

      // Convert Float32List to List<double> for storage
      final embeddingList = embedding.toList();

      // Try to identify the speaker from registered profiles
      final storage = SpeakerEmbeddingStorage();
      final identifiedProfile = await storage.identifySpeaker(embeddingList);

      if (identifiedProfile != null) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Identified speaker: ${identifiedProfile.name}',
        );
        return identifiedProfile.name;
      } else {
        // Unknown speaker - return generic ID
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

  /// Handle transcription results
  Future<void> _handleTranscription(final String text) async {
    debugPrint('[SHERPA_EXPERIMENT] Transcription: $text');

    // Emit transcription event
    _transcriptionController?.add(text);

    // Add to recent transcriptions for sliding window detection
    _recentTranscriptions.add(text.trim());
    if (_recentTranscriptions.length > _maxTranscriptionHistory) {
      _recentTranscriptions.removeAt(0);
    }

    // Check for phrase detections
    if (_phraseDetector != null) {
      // First check the current transcription
      final currentDetections = _phraseDetector!.detectAllPhrases(text);

      for (final detection in currentDetections) {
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
    }
  }

  /// Extract model files from Android assets to filesystem
  /// Only needed on Android because sherpa_onnx requires filesystem paths
  ///
  /// Platform differences:
  /// - iOS: Models are in the app bundle (ios/*.onnx) and can be accessed directly
  /// - Android: Models are in android/app/src/main/assets/sherpa_onnx/ but must
  ///   be extracted to filesystem once because sherpa_onnx needs real file paths
  Future<Directory> _extractModelsForAndroid() async {
    final appDir = await getApplicationDocumentsDirectory();
    final modelsDir = Directory(path.join(appDir.path, 'sherpa_onnx_models'));

    if (!modelsDir.existsSync()) {
      await modelsDir.create(recursive: true);
      debugPrint(
        '[SHERPA_EXPERIMENT] Created models directory: ${modelsDir.path}',
      );
    }

    // List of model files to extract
    final modelFiles = [
      'encoder.onnx',
      'decoder.onnx',
      'joiner.onnx',
      'tokens.txt',
      '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx',
    ];

    for (final fileName in modelFiles) {
      final targetFile = File(path.join(modelsDir.path, fileName));

      // Check if extraction is needed
      bool needsExtraction = false;

      if (!targetFile.existsSync()) {
        needsExtraction = true;
        debugPrint('[SHERPA_EXPERIMENT] $fileName not found, will extract');
      } else if (kDebugMode) {
        // In debug mode on Android, always use cached files to avoid re-extraction
        // The models in android/app/src/main/assets are the source of truth
        debugPrint('[SHERPA_EXPERIMENT] Debug mode: using cached $fileName');
        needsExtraction = false;
      }

      if (needsExtraction) {
        debugPrint('[SHERPA_EXPERIMENT] Extracting $fileName...');
        // All models are now in Flutter assets
        final assetPath =
            fileName == '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx'
            ? 'assets/models/$fileName'
            : 'assets/models/sherpa_onnx/asr/$fileName';

        try {
          final data = await rootBundle.load(assetPath);
          await targetFile.writeAsBytes(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
          debugPrint(
            '[SHERPA_EXPERIMENT] Extracted $fileName (${data.lengthInBytes} bytes)',
          );
        } catch (e) {
          debugPrint('[SHERPA_EXPERIMENT] Failed to extract $fileName: $e');
          // Don't throw - just skip models that can't be extracted
          debugPrint(
            '[SHERPA_EXPERIMENT] Check if asset exists at path: $assetPath',
          );
        }
      } else {
        debugPrint('[SHERPA_EXPERIMENT] Using existing $fileName');
      }
    }

    // Speaker model is now loaded from platform-specific locations like ASR models
    // No need to extract separately from Flutter assets

    return modelsDir;
  }

  /// Register a speaker's voice with their name
  /// This should be called during onboarding to register the user's voice
  Future<bool> registerSpeaker(final String name, final String userId) async {
    if (_speakerExtractor == null || _speakerStream == null) {
      debugPrint('[SHERPA_EXPERIMENT] Speaker extractor not initialized');
      return false;
    }

    if (!_speakerExtractor!.isReady(_speakerStream!)) {
      debugPrint(
        '[SHERPA_EXPERIMENT] Not enough audio data for speaker registration',
      );
      return false;
    }

    try {
      // Compute embedding for the current audio
      final embedding = _speakerExtractor!.compute(_speakerStream!);

      if (embedding.isEmpty) {
        debugPrint(
          '[SHERPA_EXPERIMENT] Failed to compute embedding for registration',
        );
        return false;
      }

      // Create speaker profile
      final profile = SpeakerProfile(
        id: userId,
        name: name,
        embedding: embedding.toList(),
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
          _speakerManager!.add(name: name, embedding: embedding);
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

  /// Check if the speaker stream has enough audio data for registration
  bool get canRegisterSpeaker =>
      _speakerExtractor != null &&
      _speakerStream != null &&
      _speakerExtractor!.isReady(_speakerStream!);

  /// Get the required audio duration for speaker registration (in seconds)
  double get requiredAudioDuration =>
      8; // CAM++ model typically needs ~5 seconds

  /// Clean up resources
  void dispose() {
    stopListening();
    _transcriptionController?.close();
    _detectionController?.close();
    _recognizer?.free();
    _recognizer = null;
    _stream = null;
    _isInitialized = false;
    // Set controllers to null so they can be recreated
    _transcriptionController = null;
    _detectionController = null;
  }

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
  void setTestModeListening(final bool listening) {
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
