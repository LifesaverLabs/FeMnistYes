# Decision Record: Platform-Native ASR for the Listening Path

- **Date**: 2026-06-09
- **Status**: Decided — keep sherpa-onnx for session/background listening
- **Related**: `docs/prd_sherpa_onnx_experimentation.md`, APP-305 size work

## Question

Both platforms now ship on-device streaming ASR reachable from Flutter
(iOS `SFSpeechRecognizer` with `requiresOnDeviceRecognition`, iOS 26
`SpeechAnalyzer`/`SpeechTranscriber`; Android 13+
`createOnDeviceSpeechRecognizer()`, ML Kit GenAI speech). Could Safeword use
them instead of bundling the ~70MB sherpa-onnx ASR model?

## Decision

**No — not for the safeword-detection listening path.** sherpa-onnx remains
the engine for session and background listening. Native ASR may be revisited
for future *non-safety* transcription surfaces (see Revisit triggers).

## Why

Safeword's ASR is not dictation. It is a continuous, background,
safety-critical phrase spotter (`lib/service/sherpa_onnx_service.dart` →
`lib/service/phrase_detector.dart`): the mic stays open for whole sessions
(foreground, and backgrounded via iOS background-audio / Android foreground
service in `lib/service/background_audio_service.dart`), full streaming
transcription feeds a Dart phrase matcher with a 2-second sliding window
across utterances, with a <500ms detection-latency requirement — and
speaker identification runs concurrently on the same raw audio stream
(5-second rolling buffer → CAM++ embeddings) to attribute who spoke a
safeword.

Four grounds for the decision:

1. **Endpointing restart gaps are a safety hole.** Dictation APIs finalize on
   silence and require a restart loop. A safeword spoken during the restart
   window is missed; some Android OEMs also beep on every restart. For a
   transcription app that is cosmetic; here a missed detection is the core
   failure mode.
2. **Android's recognizers own the microphone.** `SpeechRecognizer` and
   ML Kit capture audio themselves. Speaker-ID needs the raw stream (the
   `record` package's 16kHz PCM stream), and two simultaneous mic clients on
   Android is unreliable across OEMs. There is no clean way to run native
   ASR and our speaker-ID buffer off one capture path on Android.
3. **On-device engine availability is not guaranteed.** Guaranteed-local
   recognition needs API 33+ on Android, depends on Google services,
   downloaded language packs, and OEM choices; iOS on-device support varies
   by locale. A consent/emergency app cannot ship "usually works" for its
   safety feature.
4. **The size win is smaller than it looks.** The bundled ASR encoder is
   already the int8 quantization (70.1MB; fp32 would be 262MB). Even with
   ASR gone, onnxruntime (~26MB per ABI) and the CAM++ speaker model
   (28.2MB) stay for speaker-ID, which has no native-platform equivalent.
   Only the encoder asset would be saved.

**Common misconception, for the record:** lack of streaming partials is *not*
a blocker — both `SFSpeechRecognizer` and Android's recognizers stream
partial results. The blockers are session lifecycle, mic ownership,
availability, and the residual sherpa footprint.

## Hybrid notes for the future

- **iOS is the feasible half.** `SFSpeechAudioBufferRecognitionRequest`
  accepts caller-supplied buffers, so the existing `record` capture could
  feed native iOS ASR and speaker-ID simultaneously. iOS 26's
  `SpeechAnalyzer` further improves long-form sessions.
- **Android is the blocked half** until an API accepts caller-supplied audio
  streams (ML Kit GenAI does not, as of this writing).
- Any engine experiment should start by extracting a `TranscriptionEngine`
  interface — today `SherpaOnnxService` is referenced directly from
  `listening_screen_home.dart`, `background_audio_service.dart`, and
  `global_wake_word_service.dart`; there is no abstraction seam.

## Revisit triggers

- The app's minimum iOS reaches 26 (`SpeechAnalyzer` becomes universally
  available).
- Android ML Kit (or successor) accepts caller-supplied audio streams.
- A product decision adds a non-safety transcription surface (e.g. voice
  notes), where dictation-style ASR semantics are acceptable.

## On-demand model delivery — considered and rejected (2026-06-09)

Downloading the models post-install (Play Asset Delivery or first-run
download) would remove ~95MB from the install, but it was **deliberately
rejected**: the models are the app's core safety functionality, so the app
must never exist in a state where they are absent, and the split adds
unnecessary complexity — download UX, integrity verification, offline and
failure handling, and a development workflow where local builds diverge
from production packaging. The models ship bundled. Install-size work is
limited to removing dead weight and per-ABI delivery via app bundles.
