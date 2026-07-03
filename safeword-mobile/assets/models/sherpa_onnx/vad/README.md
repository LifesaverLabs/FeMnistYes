# Silero VAD Model

This directory should contain the Silero VAD ONNX model for voice activity detection.

## Required File

- `silero_vad.onnx` (~1.8 MB)

## Download Instructions

```bash
# Download the model
wget https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/silero_vad.onnx

# Move to this directory
mv silero_vad.onnx assets/models/sherpa_onnx/vad/
```

## Purpose

Voice Activity Detection filters audio to only process speech segments, reducing:
- CPU usage (only run ASR on speech, not silence/noise)
- Battery consumption
- False transcriptions from background noise

See `lib/docs/vad_setup.md` for complete setup instructions.
