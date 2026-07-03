// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages model versions to prevent unnecessary re-extraction.
///
/// Intentionally a static-only namespace: it groups model-version constants
/// and stateless helpers with no per-instance state to hold.
// ignore: avoid_classes_with_only_static_members
class ModelVersionManager {
  static const String _modelVersionKey = 'sherpa_model_version';
  static const String _modelExtractedKey = 'sherpa_models_extracted';

  /// Current model version - increment this when models need to be updated
  /// Format: YYYYMMDD.VERSION (e.g., 20241031.1)
  static const String currentModelVersion = '20241031.1';

  /// Check if models need to be extracted or updated
  static Future<bool> needsModelExtraction() async {
    final prefs = await SharedPreferences.getInstance();

    // Check if models were ever extracted
    final bool modelsExtracted = prefs.getBool(_modelExtractedKey) ?? false;
    if (!modelsExtracted) {
      debugPrint('[ModelVersion] Models never extracted, extraction needed');
      return true;
    }

    // Check model version
    final String? installedVersion = prefs.getString(_modelVersionKey);
    if (installedVersion == null) {
      debugPrint('[ModelVersion] No version info found, extraction needed');
      return true;
    }

    // Compare versions
    if (installedVersion != currentModelVersion) {
      debugPrint(
        '[ModelVersion] Version mismatch: installed=$installedVersion, current=$currentModelVersion',
      );
      return true;
    }

    debugPrint('[ModelVersion] Models up-to-date, version=$installedVersion');
    return false;
  }

  /// Mark models as successfully extracted with current version
  static Future<void> markModelsExtracted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_modelExtractedKey, true);
    await prefs.setString(_modelVersionKey, currentModelVersion);
    debugPrint(
      '[ModelVersion] Marked models as extracted, version=$currentModelVersion',
    );
  }

  /// Get the currently installed model version
  static Future<String?> getInstalledVersion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_modelVersionKey);
  }

  /// Clear model version info (useful for testing or forcing re-extraction)
  static Future<void> clearVersionInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_modelExtractedKey);
    await prefs.remove(_modelVersionKey);
    debugPrint('[ModelVersion] Cleared version info');
  }

  /// Check if this is a major version upgrade requiring full re-extraction
  static bool isMajorVersionUpgrade(
    final String? oldVersion,
    final String newVersion,
  ) {
    if (oldVersion == null) {
      return true;
    }

    // Parse version format: YYYYMMDD.VERSION
    final oldParts = oldVersion.split('.');
    final newParts = newVersion.split('.');

    if (oldParts.isEmpty || newParts.isEmpty) {
      return true;
    }

    // Check if date part changed (indicates model update)
    if (oldParts[0] != newParts[0]) {
      return true;
    }

    // Check if version number increased significantly (e.g., > 10 versions)
    if (oldParts.length > 1 && newParts.length > 1) {
      try {
        final oldVersionNum = int.parse(oldParts[1]);
        final newVersionNum = int.parse(newParts[1]);
        return (newVersionNum - oldVersionNum) > 10;
      } catch (e) {
        return true; // If parsing fails, assume major upgrade
      }
    }

    return false;
  }
}
