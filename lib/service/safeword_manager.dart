import 'package:flutter/material.dart';
import 'package:porcupine_flutter/porcupine_manager.dart';
import 'package:saferyes/secrets_dev.dart';

class SafewordManager with ChangeNotifier {
  PorcupineManager? _porcupineManager;
  final String accessKey = localSecrets['PICOVOICE_PORCUPINE_KEY'] ?? '';

  void _wakeWordCallback(int keywordIndex) {
    if (keywordIndex == 0) {
        debugPrint("Mayday detected");
    }
    else if (keywordIndex == 1) {
        // porcupine detected
    }
}

  Future<void> initialize() async {
    try {
      _porcupineManager = await PorcupineManager.fromKeywordPaths(
        accessKey,
        ["assets/porcupine_safewords/mayday_mayday_android.ppn"],
        _wakeWordCallback
      );
      await _porcupineManager?.start();
    } catch (e) {
      debugPrint('Error initializing Porcupine: $e');
    }
  }

  Future<void> disposeManager() async {
    await _porcupineManager?.stop();
    await _porcupineManager?.delete();
  }
}
