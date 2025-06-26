# Sherpa ONNX ASR Model Setup

## Download Instructions

1. Download the 20M streaming zipformer model from:
   https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-streaming-zipformer-en-20M-2023-02-17.tar.bz2

2. Extract the archive and copy the following files to this directory:
   - `encoder-epoch-99-avg-1.onnx` (rename to `encoder.onnx`)
   - `decoder-epoch-99-avg-1.onnx` (rename to `decoder.onnx`)
   - `joiner-epoch-99-avg-1.onnx` (rename to `joiner.onnx`)
   - `tokens.txt`

3. The final structure should be:
   ```
   assets/models/sherpa_onnx/asr/
   ├── encoder.onnx (~13MB)
   ├── decoder.onnx (~2MB)
   ├── joiner.onnx (~3MB)
   └── tokens.txt
   ```

## Model Details
- **Model**: sherpa-onnx-streaming-zipformer-en-20M-2023-02-17
- **Total Size**: ~20MB
- **Purpose**: Streaming ASR for real-time transcription
- **Language**: English
- **Sample Rate**: 16kHz