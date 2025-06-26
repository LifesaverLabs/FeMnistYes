// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

/// Message types for isolate communication
class InitializationMessage {
  final String type;
  final dynamic data;

  InitializationMessage(this.type, this.data);
}

/// Result of model initialization
class ModelInitializationResult {
  final bool success;
  final String? error;
  final Map<String, String> modelPaths;

  ModelInitializationResult({
    required this.success,
    this.error,
    required this.modelPaths,
  });
}

/// Manages background initialization of Sherpa ONNX models
class SherpaModelInitializer {
  static final SherpaModelInitializer _instance =
      SherpaModelInitializer._internal();
  factory SherpaModelInitializer() => _instance;
  SherpaModelInitializer._internal();

  Isolate? _isolate;
  ReceivePort? _receivePort;
  SendPort? _sendPort;
  Completer<ModelInitializationResult>? _initCompleter;
  bool _isInitializing = false;
  bool _isInitialized = false;

  /// Model paths after successful initialization
  Map<String, String> _modelPaths = {};

  /// Check if models are initialized
  bool get isInitialized => _isInitialized;

  /// Get model paths
  Map<String, String> get modelPaths => Map.unmodifiable(_modelPaths);

  /// Start background initialization of all models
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
      debugPrint('[MODEL_INIT] Starting model initialization isolate...');

      // Get the root isolate token for binary messenger initialization
      final rootIsolateToken = ServicesBinding.rootIsolateToken;
      if (rootIsolateToken == null) {
        throw Exception('Root isolate token is null');
      }

      _receivePort = ReceivePort();
      _isolate = await Isolate.spawn(_initializeModelsInIsolate, [
        _receivePort!.sendPort,
        rootIsolateToken,
      ]);

      // Listen for messages from isolate
      _receivePort!.listen((message) {
        if (message is SendPort) {
          _sendPort = message;
          // Request initialization
          _sendPort!.send(InitializationMessage('init', null));
        } else if (message is InitializationMessage) {
          _handleIsolateMessage(message);
        }
      });

      return _initCompleter!.future;
    } catch (e) {
      debugPrint('[MODEL_INIT] Failed to start isolate: $e');
      _isInitializing = false;
      final result = ModelInitializationResult(
        success: false,
        error: 'Failed to start initialization: $e',
        modelPaths: {},
      );
      _initCompleter?.complete(result);
      return result;
    }
  }

  /// Handle messages from the isolate
  void _handleIsolateMessage(InitializationMessage message) {
    switch (message.type) {
      case 'log':
        debugPrint('[MODEL_INIT:ISOLATE] ${message.data}');
        break;
      case 'progress':
        debugPrint('[MODEL_INIT] Progress: ${message.data}');
        break;
      case 'complete':
        final result = message.data as ModelInitializationResult;
        _modelPaths = result.modelPaths;
        _isInitialized = result.success;
        _isInitializing = false;
        _initCompleter?.complete(result);
        _cleanup();
        break;
      case 'error':
        final result = ModelInitializationResult(
          success: false,
          error: message.data as String,
          modelPaths: {},
        );
        _isInitializing = false;
        _initCompleter?.complete(result);
        _cleanup();
        break;
    }
  }

  /// Clean up isolate resources
  void _cleanup() {
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _receivePort?.close();
    _receivePort = null;
    _sendPort = null;
  }

  /// Dispose of resources
  void dispose() {
    _cleanup();
    _isInitialized = false;
    _modelPaths = {};
  }

  /// Isolate entry point for model initialization
  static void _initializeModelsInIsolate(List<dynamic> args) async {
    final sendPort = args[0] as SendPort;
    final rootIsolateToken = args[1] as RootIsolateToken;

    // Initialize the BackgroundIsolateBinaryMessenger for rootBundle access
    BackgroundIsolateBinaryMessenger.ensureInitialized(rootIsolateToken);

    final receivePort = ReceivePort();
    sendPort.send(receivePort.sendPort);

    // Helper to send messages back to main isolate
    void log(String message) {
      sendPort.send(InitializationMessage('log', message));
    }

    void progress(String message) {
      sendPort.send(InitializationMessage('progress', message));
    }

    void complete(ModelInitializationResult result) {
      sendPort.send(InitializationMessage('complete', result));
    }

    void error(String message) {
      sendPort.send(InitializationMessage('error', message));
    }

    // Listen for initialization request
    await for (final message in receivePort) {
      if (message is InitializationMessage && message.type == 'init') {
        try {
          log('Starting model initialization in isolate...');

          final modelPaths = <String, String>{};

          if (Platform.isIOS) {
            // iOS: All models are in the app bundle
            progress('Setting up iOS model paths...');

            final iosBundle = await getApplicationSupportDirectory();
            final bundleDir = Directory(iosBundle.parent.path);

            // ASR models
            modelPaths['encoder.onnx'] = path.join(
              bundleDir.path,
              'encoder.onnx',
            );
            modelPaths['decoder.onnx'] = path.join(
              bundleDir.path,
              'decoder.onnx',
            );
            modelPaths['joiner.onnx'] = path.join(
              bundleDir.path,
              'joiner.onnx',
            );
            modelPaths['tokens.txt'] = path.join(bundleDir.path, 'tokens.txt');

            // Speaker identification model
            modelPaths['speaker_model'] = path.join(
              bundleDir.path,
              '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx',
            );

            log('iOS model paths configured');
          } else if (Platform.isAndroid) {
            // Android: Extract all models from native assets to filesystem
            progress('Extracting Android models...');

            final appDir = await getApplicationDocumentsDirectory();
            final modelsDir = Directory(
              path.join(appDir.path, 'sherpa_onnx_models'),
            );

            if (!modelsDir.existsSync()) {
              await modelsDir.create(recursive: true);
              log('Created models directory: ${modelsDir.path}');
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
                  log('Extracting $fileName...');

                  // All models are now available in Flutter assets
                  final assetPath =
                      fileName ==
                          '3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx'
                      ? 'assets/models/$fileName'
                      : 'assets/models/sherpa_onnx/asr/$fileName';

                  final data = await rootBundle.load(assetPath);

                  await targetFile.writeAsBytes(
                    data.buffer.asUint8List(
                      data.offsetInBytes,
                      data.lengthInBytes,
                    ),
                  );

                  log('Extracted $fileName (${data.lengthInBytes} bytes)');
                } catch (e) {
                  log('Failed to extract $fileName: $e');
                  // Continue with other models if one fails
                }
              } else {
                log('Using existing $fileName');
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

          log('Model availability - ASR: $hasASR, Speaker: $hasSpeaker');

          // Complete initialization
          progress('Model initialization complete');

          complete(
            ModelInitializationResult(
              success:
                  hasASR || hasSpeaker, // Success if we have at least one type
              modelPaths: modelPaths,
            ),
          );
        } catch (e) {
          error('Model initialization failed: $e');
        }

        break; // Exit the loop after processing
      }
    }
  }
}
