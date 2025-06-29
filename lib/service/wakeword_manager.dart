// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart';

typedef WakeWordCallback = void Function(String wakeWord);
typedef SpeakerWakeWordCallback =
    void Function(String wakeWord, String? speakerName);

/// Event containing wake word and identified speaker
class SpeakerWakeWordEvent {
  SpeakerWakeWordEvent({
    required this.wakeWord,
    required this.timestamp,
    this.speakerName,
    this.confidence,
  });
  final String wakeWord;
  final String? speakerName;
  final DateTime timestamp;
  final double? confidence;

  @override
  String toString() =>
      'SpeakerWakeWordEvent(wakeWord: $wakeWord, speaker: $speakerName, time: $timestamp)';
}

/// Circular buffer for storing audio chunks with memory optimization
/// Preserved for potential use with sherpa_onnx
class CircularAudioBuffer {
  CircularAudioBuffer(this._maxChunks) {
    // Pre-allocate fixed-size buffers to avoid GC pressure
    _chunks = List.generate(_maxChunks, (_) => Uint8List(_maxChunkSize));
    _chunkSizes = List.filled(_maxChunks, 0);
  }
  static const int _maxChunkSize = 3200; // 100ms at 16kHz * 2 bytes per sample
  final int _maxChunks;
  late final List<Uint8List> _chunks;
  late final List<int> _chunkSizes;
  int _currentIndex = 0;
  bool _isFull = false;
  int _totalBytes = 0;

  void addChunk(final Uint8List chunk) {
    // Limit chunk size to prevent memory issues
    final sizeToAdd = chunk.length > _maxChunkSize
        ? _maxChunkSize
        : chunk.length;

    // Copy data into pre-allocated buffer
    _chunks[_currentIndex].setRange(0, sizeToAdd, chunk);
    _chunkSizes[_currentIndex] = sizeToAdd;

    _currentIndex = (_currentIndex + 1) % _maxChunks;
    if (_currentIndex == 0) {
      _isFull = true;
    }

    // Update total bytes tracking
    _totalBytes = _isFull
        ? _chunkSizes.reduce((final a, final b) => a + b)
        : _currentIndex > 0
        ? _chunkSizes.take(_currentIndex).reduce((final a, final b) => a + b)
        : 0;
  }

  Uint8List getRecentAudio() {
    if (_totalBytes == 0) {
      return Uint8List(0);
    }

    // Pre-allocate result buffer
    final result = Uint8List(_totalBytes);
    int offset = 0;

    final chunksToProcess = _isFull ? _maxChunks : _currentIndex;
    final startIndex = _isFull ? _currentIndex : 0;

    for (int i = 0; i < chunksToProcess; i++) {
      final index = (startIndex + i) % _maxChunks;
      final chunkSize = _chunkSizes[index];
      if (chunkSize > 0) {
        result.setRange(offset, offset + chunkSize, _chunks[index]);
        offset += chunkSize;
      }
    }

    return result;
  }

  void clear() {
    _chunkSizes.fillRange(0, _maxChunks, 0);
    _currentIndex = 0;
    _isFull = false;
    _totalBytes = 0;
  }
}

/// Stub implementation of WakeWordManager for sherpa_onnx experimentation
/// This maintains the same API but removes flutter_wake_word functionality
class WakeWordManager {
  factory WakeWordManager() => _instance;
  WakeWordManager._internal();
  // Singleton instance
  static final WakeWordManager _instance = WakeWordManager._internal();

  StreamController<String>? _wakeWordStreamController;
  StreamController<SpeakerWakeWordEvent>? _speakerWakeWordStreamController;
  bool _isInitialized = false;

  // Audio buffer preserved for potential sherpa_onnx use
  final CircularAudioBuffer _audioBuffer = CircularAudioBuffer(
    20,
  ); // ~2 seconds at 100ms chunks

  Stream<String> get wakeWordStream {
    _wakeWordStreamController ??= StreamController<String>.broadcast();
    return _wakeWordStreamController!.stream;
  }

  Stream<SpeakerWakeWordEvent> get speakerWakeWordStream {
    _speakerWakeWordStreamController ??=
        StreamController<SpeakerWakeWordEvent>.broadcast();
    return _speakerWakeWordStreamController!.stream;
  }

  /// Stub initialization - no longer initializes wake word detection
  /// Preserved for API compatibility during sherpa_onnx experimentation
  Future<void> initialize(
    final List<dynamic> configs, {
    final bool enableSpeakerIdentification = true,
  }) async {
    if (_isInitialized) {
      debugPrint(
        '[DEBUG] WakeWordManager already initialized (stub mode), skipping...',
      );
      return;
    }

    debugPrint(
      '[SHERPA_EXPERIMENT] Wake word detection disabled for sherpa_onnx experimentation',
    );
    debugPrint(
      '[SHERPA_EXPERIMENT] ${configs.length} configs provided but not used',
    );

    _isInitialized = true;
  }

  /// Stub method - no longer checks if listening
  bool get isListening => false;

  /// Stub method - no longer starts listening
  Future<void> startListening() async {
    debugPrint(
      '[SHERPA_EXPERIMENT] startListening called but wake word detection is disabled',
    );
  }

  /// Stub method - no longer stops listening
  Future<void> stopListening() async {
    debugPrint(
      '[SHERPA_EXPERIMENT] stopListening called but wake word detection is disabled',
    );
  }

  /// Clean up resources
  void dispose() {
    _wakeWordStreamController?.close();
    _speakerWakeWordStreamController?.close();
    _audioBuffer.clear();
  }

  /// Test method to simulate wake word detection (for UI testing)
  void simulateWakeWordDetection(final String wakeWord) {
    if (_wakeWordStreamController?.hasListener ?? false) {
      _wakeWordStreamController!.add(wakeWord);
    }
    if (_speakerWakeWordStreamController?.hasListener ?? false) {
      _speakerWakeWordStreamController!.add(
        SpeakerWakeWordEvent(
          wakeWord: wakeWord,
          speakerName: 'Test User',
          timestamp: DateTime.now(),
          confidence: 0.95,
        ),
      );
    }
  }

  /// Stub method for audio permissions check
  Future<bool> hasAudioPermission() async {
    debugPrint(
      '[SHERPA_EXPERIMENT] hasAudioPermission called - returning true (stub)',
    );
    return true;
  }

  /// Stub method for requesting audio permissions
  Future<bool> requestAudioPermissions() async {
    debugPrint(
      '[SHERPA_EXPERIMENT] requestAudioPermissions called - returning true (stub)',
    );
    return true;
  }

  /// Stub method for ensuring permissions
  Future<bool> ensurePermissions() async {
    debugPrint(
      '[SHERPA_EXPERIMENT] ensurePermissions called - returning true (stub)',
    );
    return true;
  }

  /// Stub method for refreshing speakers from database
  Future<void> refreshSpeakersFromDatabase() async {
    debugPrint('[SHERPA_EXPERIMENT] refreshSpeakersFromDatabase called (stub)');
  }

  /// Stub method for requesting system alert window permission
  Future<void> requestSystemAlertWindowPermission() async {
    debugPrint(
      '[SHERPA_EXPERIMENT] requestSystemAlertWindowPermission called (stub)',
    );
  }
}

/// Placeholder for InstanceConfig to maintain API compatibility
class InstanceConfig {
  InstanceConfig({
    required this.id,
    required this.modelName,
    this.sensitivity = 0.5,
    this.triggerCount = 1,
  });
  final String id;
  final String modelName;
  final double sensitivity;
  final int triggerCount;
}
