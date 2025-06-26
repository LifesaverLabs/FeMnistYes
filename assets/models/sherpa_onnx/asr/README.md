# Sherpa ONNX ASR Model Setup

## Download Instructions

1. Download the streaming zipformer model from:
   https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-streaming-zipformer-en-2023-06-26.tar.bz2

2. Extract the archive and copy the following files to this directory:
   - `encoder-epoch-99-avg-1.onnx` (rename to `encoder.onnx`)
   - `decoder-epoch-99-avg-1.onnx` (rename to `decoder.onnx`)
   - `joiner-epoch-99-avg-1.onnx` (rename to `joiner.onnx`)
   - `tokens.txt`

3. The final structure should be:
   ```
   assets/models/sherpa_onnx/asr/
   ├── encoder.onnx (~70MB)
   ├── decoder.onnx (~540KB)
   ├── joiner.onnx (~259KB)
   └── tokens.txt
   ```

## Model Details
- **Model**: sherpa-onnx-streaming-zipformer-en-2023-06-26
- **Architecture**: streaming zipformer2
- **Total Size**: ~71MB
- **Purpose**: Streaming ASR for real-time transcription with improved accuracy
- **Language**: English
- **Sample Rate**: 16kHz