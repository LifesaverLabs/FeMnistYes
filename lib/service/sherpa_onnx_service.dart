// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;
import 'secure_config.dart';
import 'phrase_detector.dart';
import 'phrase_config_manager.dart';

/// Event containing detected phrase information
class PhraseDetection {
  final String phrase;
  final String matchedText;
  final String? speakerId;
  final double confidence;
  final DateTime timestamp;
  final String action;

  PhraseDetection({
    required this.phrase,
    required this.matchedText,
    this.speakerId,
    required this.confidence,
    required this.timestamp,
    required this.action,
  });
}

/// Service for sherpa_onnx ASR and speaker identification
/// This is an experimental service that should only be used when feature flag is enabled
class SherpaOnnxService {
  // Singleton instance
  static final SherpaOnnxService _instance = SherpaOnnxService._internal();
  factory SherpaOnnxService() => _instance;
  SherpaOnnxService._internal();

  // ASR components
  sherpa_onnx.OnlineRecognizer? _recognizer;
  sherpa_onnx.OnlineStream? _stream;
  
  // Audio handling
  final StreamController<String> _transcriptionController = StreamController<String>.broadcast();
  final StreamController<PhraseDetection> _detectionController = StreamController<PhraseDetection>.broadcast();
  
  // Phrase detection
  PhraseDetector? _phraseDetector;
  
  // State management
  bool _isInitialized = false;
  bool _isListening = false;
  
  // Feature flag check
  bool get isEnabled => SecureConfig.sherpaExperimentEnabled;
  
  // Public streams
  Stream<String> get transcriptionStream => _transcriptionController.stream;
  Stream<PhraseDetection> get detectionStream => _detectionController.stream;
  
  // Public getters
  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;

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

    try {
      debugPrint('[SHERPA_EXPERIMENT] Initializing sherpa_onnx service...');
      
      // Note: "Online" in sherpa_onnx refers to streaming/real-time processing,
      // NOT internet connectivity. All processing is done on-device with no
      // external data transmission.
      
      // Configure the transducer model (using zipformer for the 20M model)
      debugPrint('[SHERPA_EXPERIMENT] Creating transducer config...');
      const encoderPath = 'assets/models/sherpa_onnx/asr/encoder.onnx';
      const decoderPath = 'assets/models/sherpa_onnx/asr/decoder.onnx';
      const joinerPath = 'assets/models/sherpa_onnx/asr/joiner.onnx';
      const tokensPath = 'assets/models/sherpa_onnx/asr/tokens.txt';
      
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
        debug: kDebugMode,
        numThreads: 2,
        provider: 'cpu',  // Explicitly use CPU provider
      );
      
      // Create recognizer configuration
      debugPrint('[SHERPA_EXPERIMENT] Creating recognizer config...');
      final config = sherpa_onnx.OnlineRecognizerConfig(
        model: modelConfig,
        enableEndpoint: true,
        rule1MinTrailingSilence: 2.4,
        rule2MinTrailingSilence: 1.2,
        rule3MinUtteranceLength: 20,
      );
      
      // Initialize the recognizer
      debugPrint('[SHERPA_EXPERIMENT] Creating recognizer instance...');
      try {
        _recognizer = sherpa_onnx.OnlineRecognizer(config);
        debugPrint('[SHERPA_EXPERIMENT] Recognizer created successfully');
      } catch (e) {
        debugPrint('[SHERPA_EXPERIMENT] Failed to create recognizer: $e');
        // Try with simpler config
        debugPrint('[SHERPA_EXPERIMENT] Trying with minimal config...');
        final minimalConfig = sherpa_onnx.OnlineRecognizerConfig(
          model: sherpa_onnx.OnlineModelConfig(
            transducer: sherpa_onnx.OnlineTransducerModelConfig(
              encoder: encoderPath,
              decoder: decoderPath,
              joiner: joinerPath,
            ),
            tokens: tokensPath,
            numThreads: 1,
          ),
        );
        _recognizer = sherpa_onnx.OnlineRecognizer(minimalConfig);
      }
      
      // Initialize phrase detector
      debugPrint('[SHERPA_EXPERIMENT] Initializing phrase detector...');
      final configManager = PhraseConfigManager();
      await configManager.initialize();
      final phraseConfig = configManager.config;
      if (phraseConfig != null) {
        _phraseDetector = PhraseDetector(config: phraseConfig);
        debugPrint('[SHERPA_EXPERIMENT] Phrase detector initialized with ${phraseConfig.phrases.length} phrases');
      } else {
        debugPrint('[SHERPA_EXPERIMENT] Warning: No phrase config available');
      }
      
      _isInitialized = true;
      
      debugPrint('[SHERPA_EXPERIMENT] Service initialized successfully');
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Failed to initialize: $e');
      _isInitialized = false;
      rethrow;
    }
  }

  /// Start listening for audio input
  Future<void> startListening() async {
    if (!isEnabled) {
      debugPrint('[SHERPA_EXPERIMENT] Cannot start listening - service disabled');
      return;
    }

    if (!_isInitialized) {
      debugPrint('[SHERPA_EXPERIMENT] Cannot start listening - service not initialized');
      return;
    }

    if (_isListening) {
      debugPrint('[SHERPA_EXPERIMENT] Already listening');
      return;
    }

    try {
      // Create a new stream for this listening session
      _stream = _recognizer!.createStream();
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
      _isListening = false;
      
      debugPrint('[SHERPA_EXPERIMENT] Stopped listening');
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Error stopping listening: $e');
    }
  }

  /// Process audio buffer for transcription
  void processAudioBuffer(Uint8List audioData, int sampleRate) {
    if (!_isListening || _stream == null || _recognizer == null) {
      debugPrint('[SHERPA_EXPERIMENT] Cannot process audio - not listening or not initialized');
      return;
    }

    try {
      debugPrint('[SHERPA_EXPERIMENT] Processing audio buffer: ${audioData.length} bytes');
      
      // Convert Uint8List to Float32List as required by sherpa_onnx
      final samples = _convertToFloat32(audioData);
      debugPrint('[SHERPA_EXPERIMENT] Converted to ${samples.length} float samples');
      
      // Accept samples into the stream
      _stream!.acceptWaveform(samples: samples, sampleRate: sampleRate);
      
      // Check if we can decode
      int decodeCount = 0;
      while (_recognizer!.isReady(_stream!)) {
        debugPrint('[SHERPA_EXPERIMENT] Recognizer ready, decoding...');
        _recognizer!.decode(_stream!);
        decodeCount++;
      }
      debugPrint('[SHERPA_EXPERIMENT] Decoded $decodeCount times');
      
      // Get the result
      final result = _recognizer!.getResult(_stream!);
      debugPrint('[SHERPA_EXPERIMENT] Result text: "${result.text}" (isEmpty: ${result.text.isEmpty})');
      
      if (result.text.isNotEmpty) {
        _handleTranscription(result.text);
      }
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Error processing audio: $e');
    }
  }

  /// Convert audio data to Float32List
  Float32List _convertToFloat32(Uint8List audioData) {
    // Ensure we have an even number of bytes for 16-bit PCM
    final byteCount = audioData.length & ~1; // Round down to even number
    
    // Create Int16List view of the data
    final int16Buffer = audioData.buffer.asInt16List(
      audioData.offsetInBytes,
      byteCount ~/ 2,
    );
    
    final float32Buffer = Float32List(int16Buffer.length);
    
    for (int i = 0; i < int16Buffer.length; i++) {
      // Normalize to [-1, 1] range
      float32Buffer[i] = int16Buffer[i] / 32768.0;
    }
    
    return float32Buffer;
  }

  /// Handle transcription results
  void _handleTranscription(String text) {
    debugPrint('[SHERPA_EXPERIMENT] Transcription: $text');
    
    // Emit transcription event
    _transcriptionController.add(text);
    
    // Check for phrase detections
    if (_phraseDetector != null) {
      final detections = _phraseDetector!.detectAllPhrases(text);
      for (final detection in detections) {
        debugPrint('[SHERPA_EXPERIMENT] Phrase detected: ${detection.phrase}');
        _detectionController.add(detection);
      }
      if (detections.length > 1) {
        debugPrint('[SHERPA_EXPERIMENT] Multiple phrases detected in single transcription: ${detections.length}');
      }
    }
  }

  /// Clean up resources
  void dispose() {
    stopListening();
    _transcriptionController.close();
    _detectionController.close();
    _recognizer?.free();
    _recognizer = null;
    _stream = null;
    _isInitialized = false;
  }

  /// Test method to simulate transcription (for UI testing)
  void simulateTranscription(String text) {
    if (_transcriptionController.hasListener) {
      _transcriptionController.add(text);
    }
  }

  /// Test method to simulate phrase detection (for UI testing)
  void simulatePhraseDetection(String phrase, String action) {
    if (_detectionController.hasListener) {
      _detectionController.add(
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