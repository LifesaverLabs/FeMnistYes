// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:safeword/service/model_version_manager.dart';
import 'package:safeword/service/sherpa_model_initializer.dart';
import 'package:safeword/service/sherpa_onnx_service.dart';

/// Fast initialization service for Sherpa that defers model extraction.
///
/// Intentionally a static-only namespace: it coordinates one-time, global
/// model initialization and holds only process-wide static flags.
// ignore: avoid_classes_with_only_static_members
class SherpaFastInit {
  static bool _isInitialized = false;
  static bool _isInitializing = false;

  /// Quick check if models are available without extraction
  /// Returns true if models are already extracted and ready
  static Future<bool> areModelsReady() async {
    try {
      // Quick version check only
      final needsExtraction = await ModelVersionManager.needsModelExtraction();
      if (needsExtraction) {
        debugPrint('[SherpaFastInit] Models need extraction/update');
        return false;
      }

      // Quick file existence check (no extraction)
      final appDir = await getApplicationDocumentsDirectory();
      final modelsDir = Directory(path.join(appDir.path, 'sherpa_onnx_models'));

      if (!modelsDir.existsSync()) {
        debugPrint('[SherpaFastInit] Models directory does not exist');
        return false;
      }

      // Check if critical model files exist
      final criticalFiles = [
        'encoder.onnx',
        'decoder.onnx',
        'joiner.onnx',
        'tokens.txt',
      ];

      for (final fileName in criticalFiles) {
        final file = File(path.join(modelsDir.path, fileName));
        if (!file.existsSync()) {
          debugPrint('[SherpaFastInit] Missing critical file: $fileName');
          return false;
        }
      }

      debugPrint(
        '[SherpaFastInit] All models are ready (no extraction needed)',
      );
      return true;
    } catch (e) {
      debugPrint('[SherpaFastInit] Error checking models: $e');
      return false;
    }
  }

  /// Initialize Sherpa in the background after app startup
  /// This can be called from main() without blocking
  static Future<void> initializeInBackground() async {
    if (_isInitialized || _isInitializing) {
      debugPrint('[SherpaFastInit] Already initialized or initializing');
      return;
    }

    _isInitializing = true;

    // Run initialization in background after a delay
    Future.delayed(const Duration(seconds: 2), () async {
      try {
        debugPrint('[SherpaFastInit] Starting background initialization...');

        // Check if models are ready first
        final modelsReady = await areModelsReady();

        if (!modelsReady) {
          debugPrint(
            '[SherpaFastInit] Models not ready, extracting in background...',
          );
          // Extract models in background
          final modelInitializer = SherpaModelInitializer();
          await modelInitializer.startInitialization();
        }

        // Initialize Sherpa service
        final sherpaService = SherpaOnnxService();
        await sherpaService.initialize();

        _isInitialized = true;
        debugPrint('[SherpaFastInit] Background initialization completed');
      } catch (e) {
        debugPrint('[SherpaFastInit] Background initialization failed: $e');
      } finally {
        _isInitializing = false;
      }
    });
  }

  /// Ensure Sherpa is initialized before use
  /// Call this before using any voice detection features
  static Future<bool> ensureInitialized() async {
    if (_isInitialized) {
      return true;
    }

    if (_isInitializing) {
      // Wait for ongoing initialization
      int attempts = 0;
      while (_isInitializing && attempts < 60) {
        // Max 30 seconds
        await Future<void>.delayed(const Duration(milliseconds: 500));
        attempts++;
      }
      return _isInitialized;
    }

    // Initialize synchronously if not already started
    try {
      _isInitializing = true;
      debugPrint('[SherpaFastInit] Synchronous initialization started...');

      final sherpaService = SherpaOnnxService();
      await sherpaService.initialize();

      _isInitialized = true;
      debugPrint('[SherpaFastInit] Synchronous initialization completed');
      return true;
    } catch (e) {
      debugPrint('[SherpaFastInit] Synchronous initialization failed: $e');
      return false;
    } finally {
      _isInitializing = false;
    }
  }
}
