# Sherpa ONNX ASR Model Setup

## Platform-Specific Model Locations

The sherpa_onnx models are stored in platform-specific locations for optimal performance:

### iOS
Models are included directly in the Xcode project:
```
ios/
├── encoder.onnx (~70MB)
├── decoder.onnx (~540KB)
├── joiner.onnx (~259KB)
└── tokens.txt
```

### Android
ASR models are stored in the Android assets folder:
```
android/app/src/main/assets/sherpa_onnx/
├── encoder.onnx (~70MB)
├── decoder.onnx (~540KB)
├── joiner.onnx (~259KB)
└── tokens.txt
```

Speaker model is stored in Flutter assets:
```
assets/models/
└── 3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx (~28.2MB)
```

## Why Platform-Specific Storage?

- **No extraction overhead**: Models are accessed directly from their platform locations
- **Faster startup**: No need to copy 70MB+ of model files on first run
- **Native integration**: iOS uses bundle resources, Android uses asset manager

## Download Instructions

1. Download the streaming zipformer model from:
   https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-streaming-zipformer-en-2023-06-26.tar.bz2

2. Extract the archive and copy the files:
   - For iOS: Copy to `ios/` directory and add to Xcode project
   - For Android: Copy to `android/app/src/main/assets/sherpa_onnx/`
   
3. Rename the files:
   - `encoder-epoch-99-avg-1.onnx` → `encoder.onnx`
   - `decoder-epoch-99-avg-1.onnx` → `decoder.onnx`
   - `joiner-epoch-99-avg-1.onnx` → `joiner.onnx`
   - Keep `tokens.txt` as is

## Model Details

### ASR Model
- **Model**: sherpa-onnx-streaming-zipformer-en-2023-06-26
- **Architecture**: streaming zipformer2
- **Total Size**: ~71MB
- **Purpose**: Streaming ASR for real-time transcription with improved accuracy
- **Language**: English
- **Sample Rate**: 16kHz

### Speaker Embedding Model
- **Model**: 3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx
- **Download**: https://github.com/k2-fsa/sherpa-onnx/releases/download/speaker-recongition-models/3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx
- **Size**: ~28.2MB
- **Purpose**: Speaker identification and verification
- **Architecture**: CAM++ model
- **Sample Rate**: 16kHz
- **Embedding Dimension**: 192

To add speaker identification:
1. Download the model from the link above
2. Place it in:
   - iOS: `ios/3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx` (already added to Xcode project)
   - Flutter assets: `assets/models/3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx` (for Android extraction)