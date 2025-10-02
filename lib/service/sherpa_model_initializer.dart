// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Result of model initialization
class ModelInitializationResult {
  ModelInitializationResult({
    required this.success,
    required this.modelPaths,
    this.error,
  });
  final bool success;
  final String? error;
  final Map<String, String> modelPaths;
}

/// Manages initialization of Sherpa ONNX models
class SherpaModelInitializer {
  factory SherpaModelInitializer() => _instance;
  SherpaModelInitializer._internal();
  static final SherpaModelInitializer _instance =
      SherpaModelInitializer._internal();

  Completer<ModelInitializationResult>? _initCompleter;
  bool _isInitializing = false;
  bool _isInitialized = false;

  /// Model paths after successful initialization
  Map<String, String> _modelPaths = {};

  /// Check if models are initialized
  bool get isInitialized => _isInitialized;

  /// Get model paths
  Map<String, String> get modelPaths => Map.unmodifiable(_modelPaths);

  /// Start initialization of all models
  Future<ModelInitializationResult> startInitialization() async {
    if (_isInitializing && _initCompleter != null) {
      debugPrint(
        '[MODEL_INIT] Already initializing, returning existing future',
      );
      return _initCompleter!.future;
    }

    if (_isInitialized) {
      debugPrint('[MODEL_INIT] Already initialized');
      return ModelInitializationResult(success: true, modelPaths: _modelPaths);
    }

    _isInitializing = true;
    _initCompleter = Completer<ModelInitializationResult>();

    try {
      debugPrint('[MODEL_INIT] Starting model initialization...');

      // Use the shared extraction method
      final modelPaths = await extractModels();

      // Check which models we have
      final hasASR =
          modelPaths.containsKey('encoder.onnx') &&
          modelPaths.containsKey('decoder.onnx') &&
          modelPaths.containsKey('joiner.onnx') &&
          modelPaths.containsKey('tokens.txt');

      final hasSpeaker = modelPaths.containsKey('speaker_model');

      debugPrint(
        '[MODEL_INIT] Model availability - ASR: $hasASR, Speaker: $hasSpeaker',
      );

      // Complete initialization
      _modelPaths = modelPaths;
      _isInitialized = hasASR || hasSpeaker;
      _isInitializing = false;

      final result = ModelInitializationResult(
        success: _isInitialized,
        modelPaths: modelPaths,
        error: _isInitialized ? null : 'No models could be loaded',
      );

      _initCompleter?.complete(result);
      return result;
    } catch (e) {
      debugPrint('[MODEL_INIT] Failed to initialize: $e');
      _isInitializing = false;
      final result = ModelInitializationResult(
        success: false,
        error: 'Failed to initialize: $e',
        modelPaths: {},
      );
      _initCompleter?.complete(result);
      return result;
    }
  }

  /// Extract models from Flutter assets to filesystem
  /// This method is shared by both SherpaModelInitializer and SherpaOnnxService
  /// Returns a map of model names to their extracted file paths
  static Future<Map<String, String>> extractModels() async {
    debugPrint('[MODEL_INIT] Extracting models from Flutter assets...');

    final modelPaths = <String, String>{};
    final appDir = await getApplicationDocumentsDirectory();
    final modelsDir = Directory(path.join(appDir.path, 'sherpa_onnx_models'));

    if (!modelsDir.existsSync()) {
      await modelsDir.create(recursive: true);
      debugPrint('[MODEL_INIT] Created models directory: ${modelsDir.path}');
    }

    // All model files to extract
    final modelFiles = [
      // ASR models
      'encoder.onnx',
      'decoder.onnx',
      'joiner.onnx',
      'tokens.txt',
      // Speaker identification model
      '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx',
      // VAD model
      'silero_vad.onnx',
    ];

    for (final fileName in modelFiles) {
      final targetFile = File(path.join(modelsDir.path, fileName));

      // Check if extraction is needed
      bool needsExtraction = false;

      if (!targetFile.existsSync()) {
        needsExtraction = true;
        debugPrint('[MODEL_INIT] $fileName not found, will extract');
      } else if (kDebugMode && Platform.isAndroid) {
        // In debug mode on Android, always use cached files to avoid re-extraction
        debugPrint('[MODEL_INIT] Debug mode: using cached $fileName');
        needsExtraction = false;
      }

      if (needsExtraction) {
        // Determine asset path based on model type
        String assetPath;
        if (fileName == '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx') {
          assetPath = 'assets/models/sherpa_onnx/speaker_id/$fileName';
        } else if (fileName == 'silero_vad.onnx') {
          assetPath = 'assets/models/sherpa_onnx/vad/$fileName';
        } else {
          assetPath = 'assets/models/sherpa_onnx/asr/$fileName';
        }

        try {
          debugPrint('[MODEL_INIT] Extracting $fileName...');

          final data = await rootBundle.load(assetPath);
          await targetFile.writeAsBytes(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );

          debugPrint(
            '[MODEL_INIT] Extracted $fileName (${data.lengthInBytes} bytes)',
          );
        } catch (e) {
          debugPrint('[MODEL_INIT] Failed to extract $fileName: $e');
          debugPrint('[MODEL_INIT] Check if asset exists at path: $assetPath');
          // Continue with other models if one fails
        }
      } else {
        debugPrint('[MODEL_INIT] Using existing $fileName');
      }

      if (targetFile.existsSync()) {
        // Map the file paths
        if (fileName == '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx') {
          modelPaths['speaker_model'] = targetFile.path;
        } else if (fileName == 'silero_vad.onnx') {
          modelPaths['vad_model'] = targetFile.path;
        } else {
          // Keep the filename as the key for ASR models
          modelPaths[fileName] = targetFile.path;
        }
      }
    }

    return modelPaths;
  }

  /// Dispose of resources
  void dispose() {
    _isInitialized = false;
    _modelPaths = {};
    _initCompleter = null;
  }
}
