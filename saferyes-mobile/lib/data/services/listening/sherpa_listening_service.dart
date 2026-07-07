// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:saferyes/data/services/listening/audio_windowing.dart';
import 'package:saferyes/data/services/listening/phrase_matcher.dart';
import 'package:saferyes/data/services/listening/speaker_discriminator.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

/// Production [ListeningService]: on-device safeword detection and speaker
/// attribution, ported from safeword-mobile's sherpa-onnx listening stack
/// (SherpaOnnxService / BackgroundAudioService / APP-311 speaker work).
///
/// Pipeline: `record` mic stream (16kHz mono PCM16) → optional Silero VAD
/// gate → sherpa-onnx streaming zipformer ASR → fuzzy phrase matching
/// ([PhraseMatcher]) → CAM++ speaker-embedding probe over the trailing
/// seconds of audio, scored against the couple's enrolled voiceprints with
/// a cosine-margin rule ([SpeakerDiscriminator]).
///
/// Everything runs on-device. 'Online' in sherpa-onnx names means
/// streaming/real-time, NOT internet — this class makes no network calls
/// whatsoever.
class SherpaListeningService implements ListeningService {
  SherpaListeningService({
    final VoiceprintStore? voiceprintStore,
    final DirectoryProvider? supportDirectoryProvider,
    this.discriminator = const SpeakerDiscriminator(),
    this.vadEnabled = false,
  }) : _voiceprintStore = voiceprintStore ?? VoiceprintStore(),
       _supportDirectoryProvider =
           supportDirectoryProvider ?? getApplicationSupportDirectory;

  // ---- Tunables (values carried over from safeword-mobile) ----

  static const int _sampleRate = 16000;

  /// Rolling buffer cap — must exceed an enrollment script read.
  static const double speakerBufferSeconds = 90;

  /// Probe window around a detected safeword: enough to cover the
  /// utterance plus a little lead-in, short enough to stay one speaker.
  static const double probeWindowSeconds = 3;

  /// Enrollment slicing: overlapping windows become voiceprint samples.
  static const double enrollmentWindowSeconds = 3;
  static const double enrollmentHopSeconds = 1.5;

  /// The same phrase is reported at most once per window (streaming ASR
  /// re-emits growing partials: "red", "red li", "red light").
  static const Duration _duplicateDetectionWindow = Duration(seconds: 5);

  /// Cooldown for byte-identical back-to-back transcripts (ASR artifacts).
  static const Duration _exactDuplicateCooldown = Duration(milliseconds: 200);

  /// Margin-based scorer for voiceprint attribution.
  final SpeakerDiscriminator discriminator;

  /// Silero VAD gating. Kept OFF by default: safeword-mobile found the
  /// current Silero configuration discards real speech even at threshold
  /// 0.05, and processing all audio directly works reliably. The gate is
  /// fully wired — flip this on once the VAD tuning issue is resolved.
  bool vadEnabled;

  final VoiceprintStore _voiceprintStore;
  final DirectoryProvider _supportDirectoryProvider;
  StreamSubscription<void>? _voiceprintChanges;

  // Native components (created lazily in _ensureInitialized).
  sherpa_onnx.OnlineRecognizer? _recognizer;
  sherpa_onnx.OnlineStream? _asrStream;
  sherpa_onnx.SpeakerEmbeddingExtractor? _speakerExtractor;
  sherpa_onnx.VoiceActivityDetector? _vad;
  bool _initialized = false;
  Future<void>? _initializing;

  // Lazy: constructing an AudioRecorder eagerly hits the native record
  // channel, which isn't available in unit tests (and isn't needed until
  // listening actually starts).
  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _audioSubscription;

  StreamController<SafewordDetection>? _controller;
  bool _listening = false;

  PhraseMatcher _matcher = PhraseMatcher(
    yellowWord: 'Yellow',
    redWord: 'Red light',
  );
  final TranscriptWindow _transcriptWindow = TranscriptWindow();

  // Rolling audio for speaker probes: attribution is computed over the
  // trailing seconds of THIS buffer, never over the session-long stream
  // (which mixes both partners' voices into an embedding that resembles
  // nobody).
  final List<Float32List> _speakerAudioBuffer = [];

  List<Voiceprint> _voiceprints = [];

  final Map<String, DateTime> _recentlyDetected = {};
  String _lastTranscript = '';
  DateTime? _lastTranscriptAt;
  Uint8List? _leftoverByte;

  @override
  bool get isListening => _listening;

  @override
  Future<void> configure({
    required final String yellowWord,
    required final String redWord,
    final String greenPhrase = 'Yes, yes',
  }) async {
    _matcher = PhraseMatcher(
      yellowWord: yellowWord,
      redWord: redWord,
      greenPhrase: greenPhrase,
    );
    _recentlyDetected.clear();
    _transcriptWindow.clear();
  }

  @override
  Stream<SafewordDetection> start() {
    // Closed in [dispose]; the lint can't see across methods.
    // ignore: close_sinks
    final controller = _controller ??=
        StreamController<SafewordDetection>.broadcast();
    if (_listening) {
      return controller.stream;
    }
    _listening = true;
    unawaited(
      _startListening().catchError((final Object error, final StackTrace st) {
        debugPrint('[SherpaListening] Failed to start: $error');
        _listening = false;
        controller.addError(error, st);
      }),
    );
    return controller.stream;
  }

  @override
  Future<void> stop() async {
    if (!_listening) {
      return;
    }
    _listening = false;

    await _audioSubscription?.cancel();
    _audioSubscription = null;
    try {
      await _recorder?.stop();
    } on Exception catch (e) {
      debugPrint('[SherpaListening] Error stopping recorder: $e');
    }

    _asrStream?.free();
    _asrStream = null;
    _vad?.reset();
    _clearSessionBuffers();
    debugPrint('[SherpaListening] Stopped listening');
  }

  @override
  Future<void> enrollVoice(
    final Speaker speaker,
    final List<String> samples,
  ) async {
    await _ensureInitialized();
    final extractor = _speakerExtractor;
    if (extractor == null) {
      throw StateError('Speaker embedding model is not available');
    }

    // Each recording is sliced into overlapping windows and every window
    // becomes a voiceprint sample — one voice, many renditions (APP-311).
    // A single averaged vector was too fragile to match one-word
    // utterances; the mean (normalized centroid) is still stored alongside
    // and scored by the discriminator.
    final embeddings = <List<double>>[];
    for (final path in samples) {
      final wave = sherpa_onnx.readWave(path);
      final windows = AudioWindowing.slidingWindows(
        [wave.samples],
        sampleRate: wave.sampleRate,
        windowSeconds: enrollmentWindowSeconds,
        hopSeconds: enrollmentHopSeconds,
      );
      for (final window in windows) {
        final embedding = _embed(window, sampleRate: wave.sampleRate);
        if (embedding != null && embedding.isNotEmpty) {
          embeddings.add(embedding.toList());
        }
      }
    }

    if (embeddings.isEmpty) {
      throw StateError(
        'Not enough audio to enroll ${speaker.name}: '
        '${samples.length} recording(s) yielded no usable voiceprint '
        'sample (need at least ~1.5s of clear speech)',
      );
    }

    final voiceprint = Voiceprint(
      speaker: speaker,
      embeddings: embeddings,
      enrolledAt: DateTime.now(),
    );
    await _voiceprintStore.save(voiceprint);
    _voiceprints = await _voiceprintStore.load();
    debugPrint(
      '[SherpaListening] Enrolled ${speaker.name} with '
      '${embeddings.length} voiceprint samples',
    );
  }

  /// Frees native resources. The service can be re-initialized by calling
  /// [start] again.
  Future<void> dispose() async {
    await stop();
    await _voiceprintChanges?.cancel();
    _voiceprintChanges = null;
    _recognizer?.free();
    _recognizer = null;
    _speakerExtractor?.free();
    _speakerExtractor = null;
    _vad?.free();
    _vad = null;
    _initialized = false;
    _initializing = null;
    await _controller?.close();
    _controller = null;
  }

  // ---- Session lifecycle ----

  Future<void> _startListening() async {
    await _ensureInitialized();
    _clearSessionBuffers();
    _voiceprints = await _voiceprintStore.load();
    // Keep attribution current while listening: the partner's print can
    // arrive over the couple link mid-session (e.g. first pairing sync).
    _voiceprintChanges ??= _voiceprintStore.changes.listen((_) async {
      _voiceprints = await _voiceprintStore.load();
    });

    _asrStream = _recognizer?.createStream();
    if (_asrStream == null) {
      throw StateError('ASR recognizer is not available');
    }

    final recorder = _recorder ??= AudioRecorder();
    if (!await recorder.hasPermission()) {
      throw StateError('Microphone permission required');
    }

    const config = RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: _sampleRate,
      numChannels: 1,
    );
    final stream = await recorder.startStream(config);
    _audioSubscription = stream.listen(_onAudioChunk);
    debugPrint('[SherpaListening] Listening (16kHz mono PCM)');
  }

  void _clearSessionBuffers() {
    _speakerAudioBuffer.clear();
    _recentlyDetected.clear();
    _transcriptWindow.clear();
    _lastTranscript = '';
    _lastTranscriptAt = null;
    _leftoverByte = null;
  }

  // ---- Initialization: models are bundled as assets, and sherpa-onnx
  // needs real file paths, so they are copied to the app-support dir
  // once (same approach as safeword-mobile's SherpaModelInitializer). ----

  Future<void> _ensureInitialized() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    if (_initialized) {
      return;
    }
    try {
      sherpa_onnx.initBindings();
    } on Exception catch (e) {
      debugPrint('[SherpaListening] initBindings: $e');
    }

    final modelPaths = await _extractModels();

    _recognizer = sherpa_onnx.OnlineRecognizer(
      sherpa_onnx.OnlineRecognizerConfig(
        model: sherpa_onnx.OnlineModelConfig(
          transducer: sherpa_onnx.OnlineTransducerModelConfig(
            encoder: modelPaths['asr/encoder.onnx']!,
            decoder: modelPaths['asr/decoder.onnx']!,
            joiner: modelPaths['asr/joiner.onnx']!,
          ),
          tokens: modelPaths['asr/tokens.txt']!,
        ),
        // Endpointing tuned for short safewords (from safeword-mobile):
        // brisk trailing-silence rules, no minimum utterance length so
        // even single words produce results.
        rule1MinTrailingSilence: 0.5,
        rule2MinTrailingSilence: 0.3,
        rule3MinUtteranceLength: 0,
      ),
    );

    _speakerExtractor = sherpa_onnx.SpeakerEmbeddingExtractor(
      config: sherpa_onnx.SpeakerEmbeddingExtractorConfig(
        model:
            modelPaths['speaker_id/3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx']!,
      ),
    );

    final vadModel = modelPaths['vad/silero_vad.onnx'];
    if (vadModel != null) {
      _vad = sherpa_onnx.VoiceActivityDetector(
        config: sherpa_onnx.VadModelConfig(
          sileroVad: sherpa_onnx.SileroVadModelConfig(
            model: vadModel,
            threshold: 0.05,
            minSilenceDuration: 0.2,
            minSpeechDuration: 0.05,
            maxSpeechDuration: 15,
          ),
        ),
        bufferSizeInSeconds: 15,
      );
    }

    _initialized = true;
    debugPrint(
      '[SherpaListening] Initialized (ASR + speaker ID'
      '${_vad != null ? ' + VAD' : ''}), all on-device',
    );
  }

  /// Copies every bundled sherpa-onnx model to the app-support directory
  /// (skipping ones already extracted) and returns their file paths keyed
  /// by asset-relative name, e.g. 'asr/encoder.onnx'.
  Future<Map<String, String>> _extractModels() async {
    const assetRoot = 'assets/models/sherpa_onnx/';
    const required = [
      'asr/encoder.onnx',
      'asr/decoder.onnx',
      'asr/joiner.onnx',
      'asr/tokens.txt',
      'speaker_id/3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx',
    ];

    final supportDir = await _supportDirectoryProvider();
    final modelsDir = Directory(p.join(supportDir.path, 'sherpa_onnx_models'));
    if (!modelsDir.existsSync()) {
      await modelsDir.create(recursive: true);
    }

    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest
        .listAssets()
        .where((final a) => a.startsWith(assetRoot))
        .toList();

    final paths = <String, String>{};
    for (final asset in assets) {
      final relative = asset.substring(assetRoot.length);
      final target = File(p.join(modelsDir.path, relative));
      if (!target.existsSync()) {
        if (!target.parent.existsSync()) {
          await target.parent.create(recursive: true);
        }
        final data = await rootBundle.load(asset);
        await target.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
        debugPrint(
          '[SherpaListening] Extracted $relative (${data.lengthInBytes} B)',
        );
      }
      paths[relative] = target.path;
    }

    final missing = required.where((final r) => !paths.containsKey(r));
    if (missing.isNotEmpty) {
      throw StateError(
        'sherpa-onnx models missing from the asset bundle: '
        '${missing.join(', ')}. Run `mise run models` to sync them from '
        'safeword-mobile and make sure pubspec.yaml declares the '
        'assets/models/sherpa_onnx/ subdirectories.',
      );
    }
    return paths;
  }

  // ---- Audio pipeline ----

  void _onAudioChunk(final Uint8List data) {
    if (!_listening) {
      return;
    }
    try {
      final samples = _pcm16ToFloat32(data);
      final vad = _vad;
      if (vad != null && vadEnabled) {
        vad.acceptWaveform(samples);
        while (!vad.isEmpty()) {
          if (vad.isDetected()) {
            // Sherpa's VAD returns the complete speech segment, including
            // audio buffered from before the detection threshold.
            _processSamples(vad.front().samples);
          }
          vad.pop();
        }
      } else {
        _processSamples(samples);
      }
    } on Exception catch (e) {
      debugPrint('[SherpaListening] Error processing audio: $e');
    }
  }

  void _processSamples(final Float32List samples) {
    // Rolling buffer for speaker probes, capped in seconds of audio.
    _speakerAudioBuffer.add(samples);
    AudioWindowing.trimToSeconds(
      _speakerAudioBuffer,
      sampleRate: _sampleRate,
      seconds: speakerBufferSeconds,
    );

    final recognizer = _recognizer;
    final asrStream = _asrStream;
    if (recognizer == null || asrStream == null) {
      return;
    }
    asrStream.acceptWaveform(samples: samples, sampleRate: _sampleRate);
    while (recognizer.isReady(asrStream)) {
      recognizer.decode(asrStream);
    }
    final text = recognizer.getResult(asrStream).text;
    if (text.isNotEmpty) {
      // Keyword spotting: act on every partial result immediately rather
      // than waiting for a final — a red safeword can't wait for
      // punctuation.
      unawaited(_handleTranscript(text));
    }
    if (recognizer.isEndpoint(asrStream)) {
      recognizer.reset(asrStream);
    }
  }

  /// Converts a PCM16 little-endian byte chunk to normalized Float32
  /// samples, carrying an odd trailing byte over to the next chunk
  /// (platform audio chunks don't respect sample boundaries).
  Float32List _pcm16ToFloat32(final Uint8List audioData) {
    var data = audioData;
    final leftover = _leftoverByte;
    if (leftover != null) {
      final combined = Uint8List(1 + data.length);
      combined[0] = leftover[0];
      combined.setRange(1, combined.length, data);
      data = combined;
      _leftoverByte = null;
    }
    if (data.length.isOdd) {
      _leftoverByte = Uint8List.fromList([data[data.length - 1]]);
      data = Uint8List.sublistView(data, 0, data.length - 1);
    }
    if (data.offsetInBytes.isOdd) {
      data = Uint8List.fromList(data); // Realign for the Int16 view.
    }
    final int16 = data.buffer.asInt16List(data.offsetInBytes, data.length ~/ 2);
    final float32 = Float32List(int16.length);
    for (var i = 0; i < int16.length; i++) {
      float32[i] = int16[i] / 32768.0;
    }
    return float32;
  }

  // ---- Detection ----

  Future<void> _handleTranscript(final String text) async {
    final now = DateTime.now();
    final trimmed = text.trim();

    // Skip byte-identical re-emissions within a tiny window (ASR
    // artifacts); authentic repetitions land outside it.
    final lastAt = _lastTranscriptAt;
    if (trimmed == _lastTranscript &&
        lastAt != null &&
        now.difference(lastAt) < _exactDuplicateCooldown) {
      return;
    }
    _lastTranscript = trimmed;
    _lastTranscriptAt = now;
    _transcriptWindow.add(trimmed, now);

    final matches = <String, PhraseMatch>{};
    for (final match in _matcher.match(trimmed)) {
      matches[match.phrase] = match;
    }
    // Also scan recent utterances joined together, so a phrase split
    // across ASR results ("red" … "light") is still caught.
    final windowText = _transcriptWindow.joined(now);
    if (windowText != trimmed) {
      for (final match in _matcher.match(windowText)) {
        matches.putIfAbsent(match.phrase, () => match);
      }
    }

    for (final match in matches.values) {
      if (_wasRecentlyDetected(match.phrase, now)) {
        continue;
      }
      _recentlyDetected[match.phrase] = now;
      final speaker = _identifySpeaker();
      debugPrint(
        '[SherpaListening] Detected ${match.kind.name} '
        '"${match.phrase}" (confidence '
        '${match.confidence.toStringAsFixed(2)}, '
        'speaker: ${speaker?.name ?? 'inconclusive'})',
      );
      _controller?.add(
        SafewordDetection(
          kind: match.kind,
          speaker: speaker,
          phrase: match.phrase,
          confidence: match.confidence,
          at: now,
        ),
      );
    }
  }

  bool _wasRecentlyDetected(final String phrase, final DateTime now) {
    final last = _recentlyDetected[phrase];
    if (last == null) {
      return false;
    }
    if (now.difference(last) > _duplicateDetectionWindow) {
      _recentlyDetected.remove(phrase);
      return false;
    }
    return true;
  }

  /// Attributes the just-detected utterance to a member of the couple, or
  /// null when the voiceprint match is inconclusive (uncertain between
  /// similar voices, no enrolled prints, or a stranger's voice).
  ///
  /// The probe embedding covers ONLY the trailing [probeWindowSeconds] of
  /// audio — the safeword utterance itself — on a fresh extractor stream.
  Speaker? _identifySpeaker() {
    if (_voiceprints.isEmpty) {
      return null;
    }
    final probeAudio = AudioWindowing.takeRecent(
      _speakerAudioBuffer,
      sampleRate: _sampleRate,
      seconds: probeWindowSeconds,
    );
    if (probeAudio.isEmpty) {
      return null;
    }
    final embedding = _embed(probeAudio, sampleRate: _sampleRate);
    if (embedding == null || embedding.isEmpty) {
      return null;
    }
    final match = discriminator.identify(embedding.toList(), _voiceprints);
    debugPrint(
      '[SherpaListening] Speaker ${match.decision.name}: '
      '${match.speaker?.name ?? '-'} '
      '(similarity ${match.similarity.toStringAsFixed(3)}, '
      'margin ${match.margin.toStringAsFixed(3)})',
    );
    // Safety over attribution: uncertain and unknown both report null so
    // the session never coin-flips who spoke a safeword.
    return match.decision == SpeakerDecision.matched ? match.speaker : null;
  }

  /// Computes an embedding for a specific slice of audio on a FRESH
  /// extractor stream (never a session-long one). Returns null when the
  /// slice is too short for the extractor.
  Float32List? _embed(
    final Float32List audio, {
    required final int sampleRate,
  }) {
    final extractor = _speakerExtractor;
    if (extractor == null) {
      return null;
    }
    final stream = extractor.createStream();
    try {
      stream.acceptWaveform(samples: audio, sampleRate: sampleRate);
      if (!extractor.isReady(stream)) {
        return null;
      }
      return extractor.compute(stream);
    } finally {
      stream.free();
    }
  }
}
