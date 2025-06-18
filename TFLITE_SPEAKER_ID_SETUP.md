# TensorFlow Lite Speaker Identification Setup

## Overview

We've replaced the sherpa_onnx-based speaker identification with a TensorFlow Lite implementation to avoid conflicts with flutter_wake_word. Both libraries use different versions of ONNX Runtime, causing symbol conflicts.

## Benefits of TFLite Approach

- ✅ **No library conflicts** - TFLite uses its own runtime, separate from ONNX
- ✅ **Smaller model size** - TFLite models are optimized for mobile
- ✅ **Better performance** - Hardware acceleration on mobile devices
- ✅ **Works offline** - No internet connection required
- ✅ **Easier deployment** - Single .tflite file

## Getting a Speaker Embedding Model

### Option 1: Pre-trained Models

1. **Google's Speaker Encoder**
   - Based on "Generalized End-to-End Loss for Speaker Verification"
   - Download: [Speaker Encoder TFLite](https://tfhub.dev/google/lite-model/nonsemantic-speech-benchmark/trill-distilled/1)
   - Size: ~3MB
   - Embedding dimension: 2048

2. **MobileNet-based Speaker Model**
   - Lightweight model optimized for mobile
   - Can be converted from PyTorch/TensorFlow implementations

### Option 2: Convert Existing Models

If you have a PyTorch or TensorFlow model for speaker embeddings:

```python
import tensorflow as tf

# Convert TensorFlow model to TFLite
converter = tf.lite.TFLiteConverter.from_saved_model(saved_model_dir)
converter.optimizations = [tf.lite.Optimize.DEFAULT]
tflite_model = converter.convert()

# Save the model
with open('speaker_embedding_model.tflite', 'wb') as f:
    f.write(tflite_model)
```

### Option 3: Train Your Own

Use frameworks like:
- **SpeechBrain** - Has speaker verification recipes
- **PyAnnote** - Speaker diarization and embedding
- **TensorFlow** - Custom model training

## Model Requirements

Your TFLite model should:
- Accept audio features as input (e.g., mel-spectrogram)
- Output fixed-size embeddings (typically 128-512 dimensions)
- Be quantized for mobile performance

## Integration Steps

1. **Add model to assets**
   ```yaml
   # pubspec.yaml
   flutter:
     assets:
       - assets/models/speaker_embedding_model.tflite
   ```

2. **Initialize the service**
   ```dart
   final speakerService = TFLiteSpeakerIdentificationService();
   await speakerService.initialize(
     modelPath: 'assets/models/speaker_embedding_model.tflite',
   );
   ```

3. **Register speakers**
   ```dart
   // Record audio or use existing file
   final audioFile = File('path/to/audio.wav');
   final features = await AudioFeatureExtractor.extractMelSpectrogram(audioFile);
   
   await speakerService.registerSpeaker('John Doe', features);
   ```

4. **Identify speakers**
   ```dart
   final speakerName = await speakerService.identifySpeaker(features);
   print('Identified speaker: $speakerName');
   ```

## Audio Processing

The `AudioFeatureExtractor` class provides:
- Mel-spectrogram extraction
- MFCC computation
- Audio normalization

Ensure your audio is:
- 16kHz sample rate
- Mono channel
- 16-bit PCM format

## Example Models to Try

1. **wav2vec2-base** (converted to TFLite)
   - Good accuracy
   - ~100MB size

2. **ECAPA-TDNN** (converted to TFLite)
   - State-of-the-art performance
   - ~50MB size

3. **x-vectors** (converted to TFLite)
   - Classic approach
   - ~20MB size

## Testing

Use the provided example:
```dart
import 'package:steadyyes/service/speaker_identification_example.dart';

final example = SpeakerIdentificationExample();
await example.initialize();

// Register a speaker
await example.registerNewSpeaker('Alice');

// Identify speaker
final identified = await example.identifySpeaker();
```

## Troubleshooting

1. **Model not loading**: Check file path and ensure model is in assets
2. **Poor accuracy**: Ensure audio quality and sufficient training data
3. **Performance issues**: Use quantized models and reduce input size

## Next Steps

1. Download or train a speaker embedding model
2. Convert to TFLite format if needed
3. Add to your Flutter app assets
4. Test with multiple speakers

The TFLite approach provides a clean, conflict-free solution for speaker identification in your Flutter app!