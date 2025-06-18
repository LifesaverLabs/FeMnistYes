// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// DEPRECATED: This service has been replaced with TFLiteSpeakerIdentificationService
// due to conflicts between sherpa_onnx and flutter_wake_word libraries.
// 
// Use TFLiteSpeakerIdentificationService instead for speaker identification.
// It provides the same functionality without library conflicts.

import 'package:flutter/foundation.dart';

@Deprecated('Use TFLiteSpeakerIdentificationService instead')
class SherpaSpeakerIdentificationService {
  SherpaSpeakerIdentificationService._();
  
  static void showDeprecationWarning() {
    debugPrint('''
    ⚠️ WARNING: SherpaSpeakerIdentificationService is deprecated!
    
    Due to conflicts between sherpa_onnx and flutter_wake_word (both use different 
    versions of ONNX Runtime), this service has been replaced.
    
    Please use TFLiteSpeakerIdentificationService instead:
    
    ```dart
    import 'package:steadyyes/service/tflite_speaker_identification_service.dart';
    
    final speakerService = TFLiteSpeakerIdentificationService();
    await speakerService.initialize(modelPath: 'assets/models/speaker_embedding.tflite');
    ```
    
    Benefits of TFLite approach:
    - No library conflicts with flutter_wake_word
    - Smaller model size
    - Better performance on mobile devices
    - Works offline
    ''');
  }
}

// Original implementation removed due to library conflicts
// See TFLiteSpeakerIdentificationService for the replacement implementation