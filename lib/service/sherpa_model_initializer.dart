// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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

      final modelPaths = <String, String>{};

      if (Platform.isIOS) {
        // iOS: Extract models from Flutter assets to filesystem
        // This approach ensures consistency between iOS and Android
        debugPrint('[MODEL_INIT] Extracting iOS models from Flutter assets...');

        final appDir = await getApplicationDocumentsDirectory();
        final modelsDir = Directory(
          path.join(appDir.path, 'sherpa_onnx_models'),
        );

        if (!modelsDir.existsSync()) {
          await modelsDir.create(recursive: true);
          debugPrint(
            '[MODEL_INIT] Created models directory: ${modelsDir.path}',
          );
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
        ];

        for (final fileName in modelFiles) {
          final targetFile = File(path.join(modelsDir.path, fileName));

          if (!targetFile.existsSync()) {
            try {
              debugPrint('[MODEL_INIT] Extracting $fileName...');

              // All models are now available in Flutter assets
              final assetPath =
                  fileName ==
                      '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx'
                  ? 'assets/models/sherpa_onnx/speaker_id/$fileName'
                  : 'assets/models/sherpa_onnx/asr/$fileName';

              final data = await rootBundle.load(assetPath);
              await targetFile.writeAsBytes(
                data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              );

              debugPrint(
                '[MODEL_INIT] Extracted $fileName (${data.lengthInBytes} bytes)',
              );
            } catch (e) {
              debugPrint('[MODEL_INIT] Failed to extract $fileName: $e');
              // Continue with other models if one fails
            }
          } else {
            debugPrint('[MODEL_INIT] Using existing $fileName');
          }

          if (targetFile.existsSync()) {
            // Map the file paths
            if (fileName ==
                '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx') {
              modelPaths['speaker_model'] = targetFile.path;
            } else {
              modelPaths[fileName] = targetFile.path;
            }
          }
        }
      } else if (Platform.isAndroid) {
        // Android: Extract models from assets to filesystem
        debugPrint('[MODEL_INIT] Extracting Android models...');

        final appDir = await getApplicationDocumentsDirectory();
        final modelsDir = Directory(
          path.join(appDir.path, 'sherpa_onnx_models'),
        );

        if (!modelsDir.existsSync()) {
          await modelsDir.create(recursive: true);
          debugPrint(
            '[MODEL_INIT] Created models directory: ${modelsDir.path}',
          );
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
        ];

        for (final fileName in modelFiles) {
          final targetFile = File(path.join(modelsDir.path, fileName));

          if (!targetFile.existsSync()) {
            try {
              debugPrint('[MODEL_INIT] Extracting $fileName...');

              // All models are now available in Flutter assets
              final assetPath =
                  fileName ==
                      '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx'
                  ? 'assets/models/sherpa_onnx/speaker_id/$fileName'
                  : 'assets/models/sherpa_onnx/asr/$fileName';

              final data = await rootBundle.load(assetPath);
              await targetFile.writeAsBytes(
                data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
              );

              debugPrint(
                '[MODEL_INIT] Extracted $fileName (${data.lengthInBytes} bytes)',
              );
            } catch (e) {
              debugPrint('[MODEL_INIT] Failed to extract $fileName: $e');
              // Continue with other models if one fails
            }
          } else {
            debugPrint('[MODEL_INIT] Using existing $fileName');
          }

          if (targetFile.existsSync()) {
            // Map the file paths
            if (fileName ==
                '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx') {
              modelPaths['speaker_model'] = targetFile.path;
            } else {
              modelPaths[fileName] = targetFile.path;
            }
          }
        }
      }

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

  /// Dispose of resources
  void dispose() {
    _isInitialized = false;
    _modelPaths = {};
    _initCompleter = null;
  }
}
