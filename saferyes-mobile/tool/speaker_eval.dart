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
// macOS TTS voices; real couple recordings drop into the same layout —
// recording-day instructions: docs/recording_protocol.md):
//
//   corpus/manifest.json                       couples + their safewords;
//                                              optional "source": "tts",
//                                              optional per-couple "impostors"
//   corpus/<couple>/<speaker>/enroll/*.wav     enrollment recordings
//   corpus/<couple>/<speaker>/probe/<label>.wav  safeword-length probes
//   corpus/<couple>/<impostor>/probe/*.wav     impostor probes (no enroll)
//
// Probe labels carry condition tags (see _Condition):
//   [crosstalk_]<word>_<style>_<distance>_<env>[_<take>].wav
//   word: yellow|red|other   style: normal|whisper|shout|midsentence
//   distance: near|far       env: quiet|noise
// Legacy TTS labels (yellow_solo, red_fast, yellow_sentence, other_content)
// parse via aliases; unspecified dimensions report as '-'.
//
// Usage (from saferyes-mobile/):
//   tool/speaker_eval.zsh                # generate corpus if missing + run
//   dart run tool/speaker_eval.dart --corpus build/speaker_eval/corpus \
//       [--sweep] [--asr] [--acceptance] \
//       [--write-fixtures test/fixtures/speaker_embeddings.json]
//
// --acceptance evaluates the real-couple criteria from
// docs/speaker_id_verification.md (zero wrong-partner attributions, zero
// impostor accepts, ≥90% correct on normal-voice probes) and exits 1 on
// FAIL. Validate an incoming corpus first: tool/corpus_validate.dart.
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
  final runAcceptance = args.contains('--acceptance');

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
  final isTts = (manifest['source'] as String? ?? 'real') == 'tts';
  if (isTts) {
    print('NOTE: manifest source=tts — these numbers VERIFY THE PIPELINE '
        'only.\nSame-engine voices inflate cross-speaker similarity; never '
        'calibrate thresholds from them.');
  }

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

  // ── Per-condition breakdown: where does the margin erode? ─────────────
  print('\n=== Per-condition breakdown ===');
  report.printPerCondition();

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

  // ── Acceptance gate: the doc's real-couple criteria, mechanically ─────
  var accepted = true;
  if (runAcceptance) {
    accepted = _acceptanceGate(report, isTts: isTts);
  }

  // ── CI fixtures ────────────────────────────────────────────────────────
  if (fixturesPath != null) {
    _writeFixtures(embedded, fixturesPath);
    print('\nFixtures written to $fixturesPath');
  }

  extractor.free();
  if (!accepted) {
    exit(1);
  }
}

/// Evaluates the real-couple acceptance criteria from
/// docs/speaker_id_verification.md: ZERO wrong-partner attributions, ZERO
/// impostor accepts, and ≥90% correct attribution on normal-voice probes.
/// Returns false (→ exit 1) on FAIL, listing every failing row.
bool _acceptanceGate(final _Result r, {required final bool isTts}) {
  final normal = r.rows
      .where((final row) => row.condition.style == 'normal')
      .toList();
  final normalCorrect =
      normal.where((final row) => row.kind == _Outcome.correct).length;
  final normalRate = normal.isEmpty ? 0.0 : normalCorrect / normal.length;
  final pass = r.misattributed == 0 &&
      r.impostorAccepted == 0 &&
      normal.isNotEmpty &&
      normalRate >= 0.90;

  print('\n=== Acceptance gate (docs/speaker_id_verification.md, '
      'real-couple criteria) ===');
  print('  wrong-partner attributions: ${r.misattributed}'
      '${r.misattributed == 0 ? ' ✓' : ' ✗ (must be 0)'}');
  print('  impostor accepts:           ${r.impostorAccepted}'
      '${r.impostorAccepted == 0 ? ' ✓' : ' ✗ (must be 0)'}');
  print('  normal-voice correct:       $normalCorrect/${normal.length} '
      '(${(100 * normalRate).toStringAsFixed(1)}%)'
      '${normalRate >= 0.90 && normal.isNotEmpty ? ' ✓' : ' ✗ (must be ≥90%)'}');
  if (normal.isEmpty) {
    print('  (no normal-voice probes found — cannot pass)');
  }
  for (final f in [...r.wrongPartner, ...r.impostorAcceptDetails]) {
    print('    ✗ $f');
  }
  if (normalRate < 0.90) {
    final failing = normal.where((final row) => row.kind != _Outcome.correct);
    for (final row in failing.take(20)) {
      print('    ✗ normal-voice ${row.kind.name}: ${row.where}');
    }
  }
  print(pass ? '  → PASS' : '  → FAIL');
  if (isTts) {
    print('  (TTS-sourced corpus: this exercises the gate MECHANICS only — '
        'pass/fail here\n   says nothing about real voices; see the doc '
        'caveats.)');
  }
  return pass;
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

/// Conditions parsed out of a probe label. The canonical real-corpus name is
///
///   `[crosstalk_]<word>_<style>_<distance>_<env>[_<take>].wav`
///
/// with word ∈ {yellow, red, other}, style ∈ {normal, whisper, shout,
/// midsentence}, distance ∈ {near, far}, env ∈ {quiet, noise}, and an
/// optional numeric take suffix. Parsing is token-based and tolerant:
/// legacy TTS labels map via aliases (solo/slow/fast → normal, sentence →
/// midsentence), unknown tokens are ignored, and unspecified dimensions
/// report as '-' so old and new corpora share one report.
class _Condition {
  _Condition._(this.word, this.style, this.distance, this.env, this.crosstalk);

  factory _Condition.parse(final String label) {
    var word = 'other';
    var style = 'normal';
    var distance = '-';
    var env = '-';
    var crosstalk = false;
    for (final token in label.toLowerCase().split('_')) {
      switch (token) {
        case 'yellow' || 'red' || 'other':
          word = token;
        case 'normal' || 'solo' || 'slow' || 'fast':
          style = 'normal';
        case 'whisper' || 'whispered':
          style = 'whisper';
        case 'shout' || 'shouted' || 'loud':
          style = 'shout';
        case 'midsentence' || 'sentence':
          style = 'midsentence';
        case 'near' || 'arm':
          distance = 'near';
        case 'far' || 'room':
          distance = 'far';
        case 'quiet':
          env = 'quiet';
        case 'noise' || 'noisy':
          env = 'noise';
        case 'crosstalk' || 'cross':
          crosstalk = true;
        default:
          break; // take numbers and legacy filler ("content") are ignored.
      }
    }
    return _Condition._(word, style, distance, env, crosstalk);
  }

  final String word;
  final String style;
  final String distance;
  final String env;

  /// True when the speaker is deliberately speaking the OTHER partner's
  /// probe script — attribution must still name the actual speaker.
  final bool crosstalk;
}

/// The outcome of one probe through the discriminator.
enum _Outcome { correct, misattributed, uncertain, unknown }

/// One evaluated probe, kept for per-condition reporting + the acceptance
/// gate.
class _ProbeRow {
  _ProbeRow(this.where, this.condition, this.kind);

  final String where; // couple/speaker/label
  final _Condition condition;
  final _Outcome kind;
}

class _CoupleSpec {
  _CoupleSpec(this.id, this.yellow, this.red, this.speakers, this.impostors);

  factory _CoupleSpec.fromJson(final Map<String, dynamic> j) => _CoupleSpec(
    j['id'] as String,
    j['yellow'] as String,
    j['red'] as String,
    (j['speakers'] as List).cast<String>(),
    (j['impostors'] as List?)?.cast<String>() ?? const [],
  );

  final String id;
  final String yellow;
  final String red;
  final List<String> speakers;

  /// Unrelated-visitor voices recorded for this couple (probe/ only, no
  /// enrollment) — every probe must be rejected against the couple's prints.
  final List<String> impostors;
}

class _EmbeddedSpeaker {
  _EmbeddedSpeaker(this.name, this.enrollment, this.probes);

  final String name;
  final List<List<double>> enrollment;

  /// probe label → embedding.
  final Map<String, List<double>> probes;
}

class _EmbeddedCouple {
  _EmbeddedCouple(this.spec, this.a, this.b, this.impostors);

  /// Embeds every enrollment window and probe for both members (plus any
  /// impostor speakers' probes), through the production windowing.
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

    return _EmbeddedCouple(
      spec,
      build(spec.speakers[0]),
      build(spec.speakers[1]),
      // Impostor dirs hold probe/ only; `build` tolerates the missing
      // enroll/ (an impostor is never enrolled).
      [for (final name in spec.impostors) build(name)],
    );
  }

  final _CoupleSpec spec;
  final _EmbeddedSpeaker a;
  final _EmbeddedSpeaker b;

  /// Unrelated-visitor voices: probes only, never enrolled.
  final List<_EmbeddedSpeaker> impostors;
}

List<File> _wavs(final String dir) {
  final directory = Directory(dir);
  if (!directory.existsSync()) {
    return const []; // e.g. an impostor's absent enroll/.
  }
  return directory
      .listSync()
      .whereType<File>()
      .where((final f) => f.path.endsWith('.wav'))
      .toList()
    ..sort((final x, final y) => x.path.compareTo(y.path));
}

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

  /// Misattribution details only (a subset of [failures]) — the acceptance
  /// gate lists these without the uncertain/unknown noise.
  final List<String> wrongPartner = [];

  /// Impostor-accept details only.
  final List<String> impostorAcceptDetails = [];

  /// Every couple-member probe with its parsed condition, for the
  /// per-condition breakdown and the acceptance gate.
  final List<_ProbeRow> rows = [];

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

  /// Correct/uncertain/unknown/misattributed split along every condition
  /// dimension, so threshold calibration can see WHERE the margin erodes
  /// (whisper vs normal, far vs near, noise vs quiet) instead of one
  /// aggregate number. '-' rows are probes whose label didn't tag that
  /// dimension (the legacy TTS corpus, for example).
  void printPerCondition() {
    if (rows.isEmpty) {
      print('  (no probes)');
      return;
    }
    final dims = <String, String Function(_Condition)>{
      'word': (final c) => c.word,
      'style': (final c) => c.style,
      'distance': (final c) => c.distance,
      'env': (final c) => c.env,
      'crosstalk': (final c) => c.crosstalk ? 'yes' : 'no',
    };
    print('  ${'condition'.padRight(22)}${'n'.padLeft(4)}'
        '${'corr'.padLeft(7)}${'unc'.padLeft(5)}${'unk'.padLeft(5)}'
        '${'MIS'.padLeft(5)}');
    for (final dim in dims.entries) {
      final values = {for (final r in rows) dim.value(r.condition)}.toList()
        ..sort();
      if (values.length < 2 && (values.singleOrNull == '-')) {
        continue; // dimension entirely untagged in this corpus.
      }
      for (final value in values) {
        final selected = rows
            .where((final r) => dim.value(r.condition) == value)
            .toList();
        int n(final _Outcome k) =>
            selected.where((final r) => r.kind == k).length;
        final correctPct =
            (100 * n(_Outcome.correct) / selected.length).toStringAsFixed(0);
        final mis = n(_Outcome.misattributed);
        print('  ${'${dim.key}=$value'.padRight(22)}'
            '${selected.length.toString().padLeft(4)}'
            '${'${n(_Outcome.correct)} $correctPct%'.padLeft(7)}'
            '${n(_Outcome.uncertain).toString().padLeft(5)}'
            '${n(_Outcome.unknown).toString().padLeft(5)}'
            '${mis.toString().padLeft(5)}${mis > 0 ? ' ←' : ''}');
      }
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
        final where = '${couple.spec.id}/${member.name}/${entry.key}';
        final condition = _Condition.parse(entry.key);
        final match = discriminator.identify(entry.value, prints);
        switch (match.decision) {
          case SpeakerDecision.matched:
            if (match.speaker == expected) {
              result.correct++;
              result.rows.add(_ProbeRow(where, condition, _Outcome.correct));
            } else {
              result.misattributed++;
              result.rows.add(
                _ProbeRow(where, condition, _Outcome.misattributed),
              );
              final detail =
                  '$where: attributed to ${match.speaker!.name} '
                  '(sim ${match.similarity.toStringAsFixed(3)}, '
                  'margin ${match.margin.toStringAsFixed(3)})';
              result.failures.add(detail);
              result.wrongPartner.add(detail);
            }
          case SpeakerDecision.uncertain:
            result.uncertain++;
            result.rows.add(_ProbeRow(where, condition, _Outcome.uncertain));
            result.failures.add(
              '$where: uncertain '
              '(sim ${match.similarity.toStringAsFixed(3)}, '
              'margin ${match.margin.toStringAsFixed(3)})',
            );
          case SpeakerDecision.unknown:
            result.unknown++;
            result.rows.add(_ProbeRow(where, condition, _Outcome.unknown));
            result.failures.add(
              '$where: unknown '
              '(sim ${match.similarity.toStringAsFixed(3)})',
            );
        }
      }
    }

    probeMember(couple.a, Speaker.you);
    probeMember(couple.b, Speaker.partner);

    void probeImpostor(final _EmbeddedSpeaker impostor, final String origin) {
      for (final entry in impostor.probes.entries) {
        final match = discriminator.identify(entry.value, prints);
        if (match.decision == SpeakerDecision.matched) {
          result.impostorAccepted++;
          final detail =
              '${couple.spec.id}: impostor $origin/${entry.key} '
              'ACCEPTED as ${match.speaker!.name} '
              '(sim ${match.similarity.toStringAsFixed(3)}, '
              'margin ${match.margin.toStringAsFixed(3)})';
          result.failures.add(detail);
          result.impostorAcceptDetails.add(detail);
        } else {
          result.impostorRejected++;
        }
      }
    }

    // Impostor row 1: this couple's own recorded visitor(s), every probe.
    for (final impostor in couple.impostors) {
      probeImpostor(impostor, impostor.name);
    }

    // Impostor row 2: one solo-red probe from every speaker of every OTHER
    // couple (the multi-couple TTS corpus's built-in impostor set).
    for (final other in couples) {
      if (other.spec.id == couple.spec.id) {
        continue;
      }
      for (final impostor in [other.a, other.b]) {
        final probe = impostor.probes['red_solo'] ??
            impostor.probes['red_normal_near_quiet'];
        if (probe == null) {
          continue;
        }
        probeImpostor(
          _EmbeddedSpeaker(impostor.name, const [], {'red_solo': probe}),
          '${other.spec.id}/${impostor.name}',
        );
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
        final condition = _Condition.parse(label);
        final SafewordKind expected;
        final String word;
        switch (condition.word) {
          case 'yellow':
            expected = SafewordKind.yellow;
            word = couple.yellow;
          case 'red':
            expected = SafewordKind.red;
            word = couple.red;
          default:
            continue; // "other" content has no safeword to hear.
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
