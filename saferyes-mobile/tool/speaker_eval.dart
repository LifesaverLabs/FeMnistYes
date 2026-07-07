// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Offline speaker-identification + safeword-ASR evaluation harness.
//
// Runs REAL audio through the REAL production pipeline — the bundled
// sherpa-onnx models, `AudioWindowing`'s enrollment slicing,
// `SpeakerDiscriminator`'s margin rule, and `PhraseMatcher` — on a desktop
// Mac, so attribution quality and threshold choices are measured instead of
// guessed. No device needed.
//
// Corpus layout (see tool/make_tts_corpus.zsh, which generates one from
// macOS TTS voices; real couple recordings drop into the same layout):
//
//   corpus/manifest.json                       couples + their safewords
//   corpus/<couple>/<speaker>/enroll/*.wav     enrollment recordings
//   corpus/<couple>/<speaker>/probe/<label>.wav  safeword-length probes
//
// Usage (from saferyes-mobile/):
//   tool/speaker_eval.zsh                # generate corpus if missing + run
//   dart run tool/speaker_eval.dart --corpus build/speaker_eval/corpus \
//       [--sweep] [--asr] [--write-fixtures test/fixtures/speaker_embeddings.json]
//
// This is a dev tool: it never ships, and it deliberately reuses the
// production classes so a change to windowing/scoring shows up here.

// A CLI's stdout IS its interface, and const-ness is noise here.
// ignore_for_file: avoid_print, prefer_const_constructors

import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:saferyes/data/services/listening/audio_windowing.dart';
import 'package:saferyes/data/services/listening/phrase_matcher.dart';
import 'package:saferyes/data/services/listening/speaker_discriminator.dart';
import 'package:saferyes/data/services/listening_service.dart'
    show SafewordKind;
import 'package:saferyes/domain/common.dart' show Speaker;
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

// Production tunables (mirrors SherpaListeningService).
const double kEnrollWindowSeconds = 3;
const double kEnrollHopSeconds = 1.5;
const double kProbeWindowSeconds = 3;
const String kModelsDir = 'assets/models/sherpa_onnx';

void main(final List<String> args) async {
  final corpusDir = _argValue(args, '--corpus') ?? 'build/speaker_eval/corpus';
  final fixturesPath = _argValue(args, '--write-fixtures');
  final runSweep = args.contains('--sweep');
  final runAsr = args.contains('--asr');

  final manifestFile = File('$corpusDir/manifest.json');
  if (!manifestFile.existsSync()) {
    stderr.writeln(
      'No corpus at $corpusDir — run tool/make_tts_corpus.zsh first.',
    );
    exit(2);
  }

  _loadNativeLibrary();

  final manifest =
      jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
  final couples = (manifest['couples'] as List)
      .cast<Map<String, dynamic>>()
      .map(_CoupleSpec.fromJson)
      .toList();

  final extractor = sherpa.SpeakerEmbeddingExtractor(
    config: sherpa.SpeakerEmbeddingExtractorConfig(
      model:
          '$kModelsDir/speaker_id/3dspeaker_speech_campplus_sv_en_voxceleb_16k.onnx',
    ),
  );

  print('Embedding corpus (CAM++ VoxCeleb, dim=${extractor.dim}) ...');
  final embedded = <_EmbeddedCouple>[];
  for (final couple in couples) {
    embedded.add(_EmbeddedCouple.build(couple, corpusDir, extractor));
  }

  // ── Attribution with the production thresholds ────────────────────────
  const producton = SpeakerDiscriminator();
  final report = _evaluate(embedded, producton);
  print('\n=== Attribution @ production thresholds '
      '(minSimilarity=${producton.minSimilarity}, '
      'minMargin=${producton.minMargin}) ===');
  report.print_();

  // ── Threshold sweep: zero misattribution is the constraint ───────────
  if (runSweep) {
    print('\n=== Threshold sweep (constraint: 0 misattributions, '
        '0 impostor accepts) ===');
    _Result? best;
    SpeakerDiscriminator? bestConfig;
    for (var sim = 0.20; sim <= 0.601; sim += 0.05) {
      for (var margin = 0.02; margin <= 0.201; margin += 0.02) {
        final d = SpeakerDiscriminator(
          minSimilarity: sim,
          minMargin: margin,
          singleProfileThreshold: sim + 0.10,
        );
        final r = _evaluate(embedded, d);
        if (r.misattributed > 0 || r.impostorAccepted > 0) {
          continue;
        }
        if (best == null || r.correct > best.correct) {
          best = r;
          bestConfig = d;
        }
      }
    }
    if (best == null) {
      print('No zero-misattribution operating point found in the grid.');
    } else {
      print('Best: minSimilarity='
          '${bestConfig!.minSimilarity.toStringAsFixed(2)} '
          'minMargin=${bestConfig.minMargin.toStringAsFixed(2)}');
      best.print_();
    }
  }

  // ── ASR keyword recall over the safeword surface ──────────────────────
  if (runAsr) {
    print('\n=== ASR recall (streaming zipformer + PhraseMatcher, '
        'production endpointing) ===');
    _asrRecall(corpusDir, couples, verbose: args.contains('--verbose'));
  }

  // ── CI fixtures ────────────────────────────────────────────────────────
  if (fixturesPath != null) {
    _writeFixtures(embedded, fixturesPath);
    print('\nFixtures written to $fixturesPath');
  }

  extractor.free();
}

// ── Native library ─────────────────────────────────────────────────────────

/// Loads sherpa-onnx from the pub cache: `initBindings` wants the directory
/// holding libsherpa-onnx-c-api.dylib, and libonnxruntime is pre-opened by
/// absolute path so the @rpath dependency resolves without an installed
/// rpath (dart run has none).
void _loadNativeLibrary() {
  final config = File('.dart_tool/package_config.json');
  final packages =
      (jsonDecode(config.readAsStringSync())
              as Map<String, dynamic>)['packages']
          as List;
  final macosPkg = packages.cast<Map<String, dynamic>>().firstWhere(
    (final p) => p['name'] == 'sherpa_onnx_macos',
    orElse: () => throw StateError(
      'sherpa_onnx_macos not in package_config — run `mise build` first',
    ),
  );
  var root = macosPkg['rootUri'] as String;
  if (root.startsWith('file://')) {
    root = Uri.parse(root).toFilePath();
  }
  final dir = '$root/macos';
  final onnxruntime = Directory(dir)
      .listSync()
      .whereType<File>()
      .firstWhere((final f) => f.path.contains('libonnxruntime'));
  DynamicLibrary.open(onnxruntime.path);
  sherpa.initBindings(dir);
}

// ── Corpus model ───────────────────────────────────────────────────────────

class _CoupleSpec {
  _CoupleSpec(this.id, this.yellow, this.red, this.speakers);

  factory _CoupleSpec.fromJson(final Map<String, dynamic> j) => _CoupleSpec(
    j['id'] as String,
    j['yellow'] as String,
    j['red'] as String,
    (j['speakers'] as List).cast<String>(),
  );

  final String id;
  final String yellow;
  final String red;
  final List<String> speakers;
}

class _EmbeddedSpeaker {
  _EmbeddedSpeaker(this.name, this.enrollment, this.probes);

  final String name;
  final List<List<double>> enrollment;

  /// probe label → embedding.
  final Map<String, List<double>> probes;
}

class _EmbeddedCouple {
  _EmbeddedCouple(this.spec, this.a, this.b);

  /// Embeds every enrollment window and probe for both members, through the
  /// production windowing.
  factory _EmbeddedCouple.build(
    final _CoupleSpec spec,
    final String corpusDir,
    final sherpa.SpeakerEmbeddingExtractor extractor,
  ) {
    _EmbeddedSpeaker build(final String name) {
      final dir = '$corpusDir/${spec.id}/$name';
      final enrollment = <List<double>>[];
      for (final wav in _wavs('$dir/enroll')) {
        final wave = sherpa.readWave(wav.path);
        final windows = AudioWindowing.slidingWindows(
          [wave.samples],
          sampleRate: wave.sampleRate,
          windowSeconds: kEnrollWindowSeconds,
          hopSeconds: kEnrollHopSeconds,
        );
        for (final window in windows) {
          final e = _embed(extractor, window, wave.sampleRate);
          if (e != null) {
            enrollment.add(e);
          }
        }
      }
      final probes = <String, List<double>>{};
      for (final wav in _wavs('$dir/probe')) {
        final wave = sherpa.readWave(wav.path);
        // The production probe is the trailing seconds of the rolling
        // buffer around the detection.
        final probeAudio = AudioWindowing.takeRecent(
          [wave.samples],
          sampleRate: wave.sampleRate,
          seconds: kProbeWindowSeconds,
        );
        final e = _embed(extractor, probeAudio, wave.sampleRate);
        if (e != null) {
          final label = wav.uri.pathSegments.last.replaceAll('.wav', '');
          probes[label] = e;
        }
      }
      return _EmbeddedSpeaker(name, enrollment, probes);
    }

    return _EmbeddedCouple(spec, build(spec.speakers[0]),
        build(spec.speakers[1]));
  }

  final _CoupleSpec spec;
  final _EmbeddedSpeaker a;
  final _EmbeddedSpeaker b;
}

List<File> _wavs(final String dir) =>
    Directory(dir)
        .listSync()
        .whereType<File>()
        .where((final f) => f.path.endsWith('.wav'))
        .toList()
      ..sort((final x, final y) => x.path.compareTo(y.path));

List<double>? _embed(
  final sherpa.SpeakerEmbeddingExtractor extractor,
  final Float32List audio,
  final int sampleRate,
) {
  final stream = extractor.createStream();
  try {
    stream.acceptWaveform(samples: audio, sampleRate: sampleRate);
    if (!extractor.isReady(stream)) {
      return null;
    }
    return extractor.compute(stream).toList();
  } finally {
    stream.free();
  }
}

// ── Attribution evaluation ─────────────────────────────────────────────────

class _Result {
  int correct = 0;
  int misattributed = 0;
  int uncertain = 0;
  int unknown = 0;
  int impostorAccepted = 0;
  int impostorRejected = 0;
  final List<String> failures = [];

  int get total => correct + misattributed + uncertain + unknown;

  void print_() {
    String pct(final int n) =>
        total == 0 ? '-' : '${(100 * n / total).toStringAsFixed(1)}%';
    print('  probes:        $total');
    print('  correct:       $correct (${pct(correct)})');
    print('  MISATTRIBUTED: $misattributed (${pct(misattributed)})  '
        '← must be 0');
    print('  uncertain:     $uncertain (${pct(uncertain)})   (safe null)');
    print('  unknown:       $unknown (${pct(unknown)})   (safe null)');
    print('  impostors:     $impostorRejected rejected, '
        '$impostorAccepted ACCEPTED ← must be 0');
    for (final f in failures.take(12)) {
      print('    ✗ $f');
    }
  }
}

/// Every probe of both members against the couple's two enrolled prints,
/// plus impostor probes (voices from the OTHER couples) that must never
/// match.
_Result _evaluate(
  final List<_EmbeddedCouple> couples,
  final SpeakerDiscriminator discriminator,
) {
  final result = _Result();
  for (final couple in couples) {
    final prints = [
      Voiceprint(speaker: Speaker.you, embeddings: couple.a.enrollment),
      Voiceprint(speaker: Speaker.partner, embeddings: couple.b.enrollment),
    ];
    void probeMember(final _EmbeddedSpeaker member, final Speaker expected) {
      for (final entry in member.probes.entries) {
        final match = discriminator.identify(entry.value, prints);
        switch (match.decision) {
          case SpeakerDecision.matched:
            if (match.speaker == expected) {
              result.correct++;
            } else {
              result.misattributed++;
              result.failures.add(
                '${couple.spec.id}/${member.name}/${entry.key}: '
                'attributed to ${match.speaker!.name} '
                '(sim ${match.similarity.toStringAsFixed(3)}, '
                'margin ${match.margin.toStringAsFixed(3)})',
              );
            }
          case SpeakerDecision.uncertain:
            result.uncertain++;
            result.failures.add(
              '${couple.spec.id}/${member.name}/${entry.key}: uncertain '
              '(sim ${match.similarity.toStringAsFixed(3)}, '
              'margin ${match.margin.toStringAsFixed(3)})',
            );
          case SpeakerDecision.unknown:
            result.unknown++;
            result.failures.add(
              '${couple.spec.id}/${member.name}/${entry.key}: unknown '
              '(sim ${match.similarity.toStringAsFixed(3)})',
            );
        }
      }
    }

    probeMember(couple.a, Speaker.you);
    probeMember(couple.b, Speaker.partner);

    // Impostors: one probe from every speaker of every OTHER couple.
    for (final other in couples) {
      if (other.spec.id == couple.spec.id) {
        continue;
      }
      for (final impostor in [other.a, other.b]) {
        final probe = impostor.probes['red_solo'];
        if (probe == null) {
          continue;
        }
        final match = discriminator.identify(probe, prints);
        if (match.decision == SpeakerDecision.matched) {
          result.impostorAccepted++;
          result.failures.add(
            '${couple.spec.id}: impostor ${other.spec.id}/${impostor.name} '
            'ACCEPTED as ${match.speaker!.name} '
            '(sim ${match.similarity.toStringAsFixed(3)}, '
            'margin ${match.margin.toStringAsFixed(3)})',
          );
        } else {
          result.impostorRejected++;
        }
      }
    }
  }
  return result;
}

// ── ASR recall ─────────────────────────────────────────────────────────────

/// Streams each safeword probe through the production ASR + matcher exactly
/// like a session: 100 ms chunks, matching on every partial. A word counts
/// as heard if ANY partial matches — that is what triggers attribution live.
void _asrRecall(
  final String corpusDir,
  final List<_CoupleSpec> couples, {
  final bool verbose = false,
}) {
  final recognizer = sherpa.OnlineRecognizer(
    sherpa.OnlineRecognizerConfig(
      model: sherpa.OnlineModelConfig(
        transducer: sherpa.OnlineTransducerModelConfig(
          encoder: '$kModelsDir/asr/encoder.onnx',
          decoder: '$kModelsDir/asr/decoder.onnx',
          joiner: '$kModelsDir/asr/joiner.onnx',
        ),
        tokens: '$kModelsDir/asr/tokens.txt',
      ),
      rule1MinTrailingSilence: 0.5,
      rule2MinTrailingSilence: 0.3,
      rule3MinUtteranceLength: 0,
    ),
  );

  final perWord = <String, ({int heard, int total})>{};
  for (final couple in couples) {
    for (final speaker in couple.speakers) {
      final probeDir = '$corpusDir/${couple.id}/$speaker/probe';
      for (final wav in _wavs(probeDir)) {
        final label = wav.uri.pathSegments.last.replaceAll('.wav', '');
        final SafewordKind expected;
        final String word;
        if (label.startsWith('yellow')) {
          expected = SafewordKind.yellow;
          word = couple.yellow;
        } else if (label.startsWith('red')) {
          expected = SafewordKind.red;
          word = couple.red;
        } else {
          continue; // other_content has no safeword to hear.
        }

        final matcher = PhraseMatcher(
          yellowWord: couple.yellow,
          redWord: couple.red,
        );
        final (heard, transcript) = _streamAndMatch(
          recognizer,
          wav.path,
          matcher,
          expected,
        );
        if (verbose && !heard) {
          print('    ✗ ${couple.id}/$speaker/$label expected "$word" '
              'heard "$transcript"');
        }
        final prev = perWord[word] ?? (heard: 0, total: 0);
        perWord[word] = (
          heard: prev.heard + (heard ? 1 : 0),
          total: prev.total + 1,
        );
      }
    }
  }
  recognizer.free();

  print('  word              heard   recall');
  final entries = perWord.entries.toList()
    ..sort((final a, final b) => a.key.compareTo(b.key));
  for (final e in entries) {
    final recall = (100 * e.value.heard / e.value.total).toStringAsFixed(0);
    print('  ${e.key.padRight(16)} ${e.value.heard}/${e.value.total}'
        '     $recall%');
  }
}

(bool, String) _streamAndMatch(
  final sherpa.OnlineRecognizer recognizer,
  final String wavPath,
  final PhraseMatcher matcher,
  final SafewordKind expected,
) {
  final wave = sherpa.readWave(wavPath);
  final stream = recognizer.createStream();
  var heard = false;
  var longest = '';
  try {
    const chunk = 1600; // 100 ms @ 16 kHz, like the live mic stream.
    // 1 s lead-in silence emulates the always-running session stream (the
    // recognizer is warm when a word arrives mid-stream — a cold stream
    // swallows sub-0.6 s solo words); 1 s trailing lets endpointing settle.
    final padded = Float32List(wave.samples.length + 32000);
    padded.setRange(16000, 16000 + wave.samples.length, wave.samples);
    for (var i = 0; i < padded.length; i += chunk) {
      final end = (i + chunk < padded.length) ? i + chunk : padded.length;
      stream.acceptWaveform(
        samples: padded.sublist(i, end),
        sampleRate: wave.sampleRate,
      );
      while (recognizer.isReady(stream)) {
        recognizer.decode(stream);
      }
      final text = recognizer.getResult(stream).text;
      if (text.length > longest.length) {
        longest = text;
      }
      if (text.isNotEmpty &&
          matcher.match(text).any((final m) => m.kind == expected)) {
        heard = true;
      }
      if (recognizer.isEndpoint(stream)) {
        recognizer.reset(stream);
      }
    }
  } finally {
    stream.free();
  }
  return (heard, longest.trim());
}

// ── Fixtures ───────────────────────────────────────────────────────────────

/// Precomputed embeddings + the decisions the PRODUCTION discriminator
/// makes on them, so `flutter test` can regression-guard the scoring logic
/// on real-model output without running ONNX. Only the first two couples
/// are stored (one mixed-, one same-register pair) to keep the file small.
///
/// After a DELIBERATE model / windowing / threshold change, regenerate and
/// review the decision diff; an accidental scoring change fails the fixture
/// test instead of silently shifting attributions.
void _writeFixtures(
  final List<_EmbeddedCouple> couples,
  final String path,
) {
  double r(final double v) => double.parse(v.toStringAsFixed(4));
  List<List<double>> rl(final List<List<double>> vs) =>
      [for (final v in vs) [for (final x in v) r(x)]];
  const discriminator = SpeakerDiscriminator();
  final kept = couples.take(2).toList();
  final json = {
    'note':
        'Generated by tool/speaker_eval.dart from the TTS corpus '
        '(tool/make_tts_corpus.zsh) with the bundled CAM++ model and the '
        'production SpeakerDiscriminator thresholds. Regenerate after '
        'changing the embedding model, windowing, or thresholds.',
    'couples': [
      for (final c in kept)
        {
          'id': c.spec.id,
          'yellow': c.spec.yellow,
          'red': c.spec.red,
          'speakers': {
            for (final s in [c.a, c.b])
              s.name: {
                'enroll': rl(s.enrollment),
                'probes': {
                  for (final p in s.probes.entries) p.key: [
                    for (final x in p.value) r(x),
                  ],
                },
              },
          },
          // Decisions are computed from the ROUNDED embeddings — exactly
          // what the fixture test replays — so rounding can never flip a
          // borderline decision between generation and test.
          'expected': [
            for (final (member, speaker) in [
              (c.a, Speaker.you),
              (c.b, Speaker.partner),
            ])
              for (final p in member.probes.entries)
                () {
                  final match = discriminator
                      .identify([for (final x in p.value) r(x)], [
                    Voiceprint(
                      speaker: Speaker.you,
                      embeddings: rl(c.a.enrollment),
                    ),
                    Voiceprint(
                      speaker: Speaker.partner,
                      embeddings: rl(c.b.enrollment),
                    ),
                  ]);
                  return {
                    'speaker': member.name,
                    'trueSpeaker': speaker.name,
                    'probe': p.key,
                    'decision': match.decision.name,
                    'attributed': match.speaker?.name,
                  };
                }(),
          ],
        },
    ],
  };
  File(path)
    ..createSync(recursive: true)
    ..writeAsStringSync(const JsonEncoder.withIndent(' ').convert(json));
}

String? _argValue(final List<String> args, final String name) {
  final i = args.indexOf(name);
  return (i >= 0 && i + 1 < args.length) ? args[i + 1] : null;
}
