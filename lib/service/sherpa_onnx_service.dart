// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;
import 'secure_config.dart';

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
      final transducer = sherpa_onnx.OnlineTransducerModelConfig(
        encoder: 'assets/models/sherpa_onnx/asr/encoder.onnx',
        decoder: 'assets/models/sherpa_onnx/asr/decoder.onnx',
        joiner: 'assets/models/sherpa_onnx/asr/joiner.onnx',
      );
      
      // Create model configuration
      final modelConfig = sherpa_onnx.OnlineModelConfig(
        transducer: transducer,
        tokens: 'assets/models/sherpa_onnx/asr/tokens.txt',
        debug: kDebugMode,
        numThreads: 2,
      );
      
      // Create recognizer configuration
      final config = sherpa_onnx.OnlineRecognizerConfig(model: modelConfig);
      
      // Initialize the recognizer
      _recognizer = sherpa_onnx.OnlineRecognizer(config);
      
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
      return;
    }

    try {
      // Convert Uint8List to Float32List as required by sherpa_onnx
      final samples = _convertToFloat32(audioData);
      
      // Accept samples into the stream
      _stream!.acceptWaveform(samples: samples, sampleRate: sampleRate);
      
      // Check if we can decode
      while (_recognizer!.isReady(_stream!)) {
        _recognizer!.decode(_stream!);
      }
      
      // Get the result
      final result = _recognizer!.getResult(_stream!);
      if (result.text.isNotEmpty) {
        _handleTranscription(result.text);
      }
    } catch (e) {
      debugPrint('[SHERPA_EXPERIMENT] Error processing audio: $e');
    }
  }

  /// Convert audio data to Float32List
  Float32List _convertToFloat32(Uint8List audioData) {
    // Assuming 16-bit PCM audio
    final int16Buffer = audioData.buffer.asInt16List();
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
    
    // TODO: Implement phrase detection logic
    // This will be implemented in a later task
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