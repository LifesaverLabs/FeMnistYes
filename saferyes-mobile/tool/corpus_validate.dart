// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Corpus intake validator — checks an incoming speaker corpus BEFORE
// evaluation, so recording-day mistakes surface as actionable errors
// instead of silent eval skew. Recordings come off phones, so imperfect
// naming and wrong formats are the expected case, not the exception.
//
// Checks:
//   - manifest.json present and well-formed (couples, safewords, speakers,
//     optional impostors / source fields);
//   - every WAV is 16 kHz mono PCM16 (the pipeline's native format) —
//     reports the actual sample rate / channels / bits / duration per file
//     and prints sox/ffmpeg conversion hints on mismatch;
//   - enrollment prompts present per speaker (the app's three recordings);
//   - probe coverage against the condition taxonomy (word × style ×
//     distance × env, plus cross-talk and an impostor row) — missing
//     coverage is REPORTED, not fatal (partial corpora still evaluate);
//   - probe labels parse against the canonical pattern
//     `[crosstalk_]<word>_<style>_<distance>_<env>[_<take>].wav`.
//
// Exit codes: 0 = evaluable (warnings allowed), 1 = format/manifest errors
// that must be fixed first, 2 = usage / corpus not found.
//
// Usage (from saferyes-mobile/):
//   dart run tool/corpus_validate.dart --corpus <dir>
//   mise run speaker-validate -- --corpus <dir>
//
// Recording-day instructions that produce exactly this layout:
// docs/recording_protocol.md. This is a dev tool: it never ships. It is
// deliberately pure Dart (no ONNX, no packages) so it runs anywhere
// instantly.

// A CLI's stdout IS its interface.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const List<String> kWords = ['yellow', 'red'];
const List<String> kStyles = ['normal', 'whisper', 'shout', 'midsentence'];
const List<String> kDistances = ['near', 'far'];
const List<String> kEnvs = ['quiet', 'noise'];

/// The app's three enrollment recordings (VoiceEnrollmentScript).
const List<String> kEnrollFiles = ['1_passage', '2_yellow', '3_red'];

void main(final List<String> args) {
  final corpusDir = _argValue(args, '--corpus');
  if (corpusDir == null) {
    stderr.writeln('Usage: dart run tool/corpus_validate.dart --corpus <dir>');
    exit(2);
  }
  if (!Directory(corpusDir).existsSync()) {
    stderr.writeln('No such directory: $corpusDir');
    exit(2);
  }

  final v = _Validator(corpusDir);
  v.run();
  exit(v.errors.isEmpty ? 0 : 1);
}

class _Validator {
  _Validator(this.corpusDir);

  final String corpusDir;
  final List<String> errors = [];
  final List<String> warnings = [];
  var _formatProblems = false;

  void run() {
    print('Validating corpus at $corpusDir ...');
    final manifest = _readManifest();
    if (manifest == null) {
      _finish();
      return;
    }

    final source = manifest['source'] as String? ?? 'real';
    if (source == 'tts') {
      print('  manifest source=tts — pipeline-verification corpus, numbers '
          'never calibrate thresholds.');
    } else if (manifest['source'] == null) {
      warnings.add(
        'manifest.json has no "source" field — add "source": "real" (or '
        '"tts") so reports label their provenance',
      );
    }

    final couples = manifest['couples'];
    if (couples is! List || couples.isEmpty) {
      errors.add('manifest.json: "couples" must be a non-empty list');
      _finish();
      return;
    }
    for (final raw in couples) {
      if (raw is! Map<String, dynamic>) {
        errors.add('manifest.json: couple entry is not an object: $raw');
        continue;
      }
      _validateCouple(raw);
    }
    _finish();
  }

  Map<String, dynamic>? _readManifest() {
    final file = File('$corpusDir/manifest.json');
    if (!file.existsSync()) {
      errors.add(
        'manifest.json missing — see docs/recording_protocol.md for the '
        'template',
      );
      return null;
    }
    try {
      final decoded = jsonDecode(file.readAsStringSync());
      if (decoded is! Map<String, dynamic>) {
        errors.add('manifest.json: top level must be a JSON object');
        return null;
      }
      return decoded;
    } on FormatException catch (e) {
      errors.add('manifest.json is not valid JSON: ${e.message}');
      return null;
    }
  }

  void _validateCouple(final Map<String, dynamic> couple) {
    final id = couple['id'];
    final yellow = couple['yellow'];
    final red = couple['red'];
    final speakers = couple['speakers'];
    if (id is! String || yellow is! String || red is! String) {
      errors.add(
        'manifest.json: couple needs string "id", "yellow", "red" — got '
        '$couple',
      );
      return;
    }
    if (speakers is! List || speakers.length != 2) {
      errors.add(
        'manifest.json: couple "$id" needs exactly two "speakers" — got '
        '$speakers',
      );
      return;
    }
    final impostors =
        (couple['impostors'] as List?)?.cast<String>() ?? const <String>[];

    print('\ncouple "$id" (yellow="$yellow", red="$red")');
    for (final speaker in speakers.cast<String>()) {
      _validateSpeaker(id, speaker);
    }
    if (impostors.isEmpty) {
      warnings.add(
        'couple "$id": no "impostors" in manifest.json — the acceptance '
        "criteria need at least one unrelated visitor's voice",
      );
    }
    for (final impostor in impostors) {
      _validateImpostor(id, impostor);
    }
  }

  void _validateSpeaker(final String coupleId, final String speaker) {
    final dir = '$corpusDir/$coupleId/$speaker';
    print('  speaker "$speaker"');
    if (!Directory(dir).existsSync()) {
      errors.add('$coupleId/$speaker: directory missing');
      return;
    }

    // Enrollment: the app's three prompts.
    final enroll = _checkAudioDir('$dir/enroll', '$coupleId/$speaker/enroll');
    for (final expected in kEnrollFiles) {
      if (!enroll.contains(expected)) {
        warnings.add(
          '$coupleId/$speaker/enroll: missing $expected.wav (the harness '
          'uses every enroll WAV it finds, but the three app prompts are '
          'the enrollment contract — see docs/recording_protocol.md §2)',
        );
      }
    }

    // Probes: coverage against the condition taxonomy.
    final probes = _checkAudioDir('$dir/probe', '$coupleId/$speaker/probe');
    final covered = <String>{};
    var crosstalkCount = 0;
    var hasOther = false;
    for (final label in probes) {
      final parsed = _parseLabel(label);
      if (parsed == null) {
        warnings.add(
          '$coupleId/$speaker/probe/$label.wav: unrecognized name — '
          'expected [crosstalk_]<word>_<style>_<distance>_<env>[_<take>].wav '
          '(word: yellow|red|other; '
          'style: normal|whisper|shout|midsentence; '
          'distance: near|far; env: quiet|noise). The harness will still '
          'embed it, but it cannot be bucketed by condition.',
        );
        continue;
      }
      if (parsed.crosstalk) {
        crosstalkCount++;
      } else if (parsed.word == 'other') {
        hasOther = true;
      } else {
        covered.add(
          '${parsed.word}_${parsed.style}_${parsed.distance}_${parsed.env}',
        );
      }
    }
    final missing = <String>[];
    for (final word in kWords) {
      for (final style in kStyles) {
        for (final distance in kDistances) {
          for (final env in kEnvs) {
            final key = '${word}_${style}_${distance}_$env';
            if (!covered.contains(key)) {
              missing.add(key);
            }
          }
        }
      }
    }
    final expectedTotal = kWords.length *
        kStyles.length *
        kDistances.length *
        kEnvs.length;
    print('    probe coverage: ${covered.length}/$expectedTotal condition '
        'combinations, $crosstalkCount cross-talk, '
        '${hasOther ? 'has' : 'NO'} "other" (conversational) probe');
    if (missing.isNotEmpty) {
      warnings.add(
        '$coupleId/$speaker/probe: ${missing.length} condition '
        'combination(s) missing — evaluation still runs, those rows are '
        'just absent:\n      ${missing.join('\n      ')}',
      );
    }
    if (crosstalkCount == 0) {
      warnings.add(
        '$coupleId/$speaker/probe: no crosstalk_* probes — the acceptance '
        "criteria include each partner speaking the other's probes",
      );
    }
  }

  void _validateImpostor(final String coupleId, final String impostor) {
    print('  impostor "$impostor"');
    final dir = '$corpusDir/$coupleId/$impostor/probe';
    if (!Directory(dir).existsSync()) {
      errors.add(
        '$coupleId/$impostor/probe: directory missing (impostors need '
        'probe/ only, no enroll/)',
      );
      return;
    }
    final probes = _checkAudioDir(dir, '$coupleId/$impostor/probe');
    if (probes.isEmpty) {
      errors.add('$coupleId/$impostor/probe: no WAV files');
    }
  }

  /// Verifies every audio file in [dir]: WAV container, PCM16, 16 kHz,
  /// mono, plausible duration. Returns the labels (basenames sans .wav)
  /// of the .wav files found.
  List<String> _checkAudioDir(final String dir, final String rel) {
    final directory = Directory(dir);
    if (!directory.existsSync()) {
      errors.add('$rel: directory missing');
      return const [];
    }
    final labels = <String>[];
    final entries = directory.listSync().whereType<File>().toList()
      ..sort((final x, final y) => x.path.compareTo(y.path));
    for (final file in entries) {
      final name = file.uri.pathSegments.last;
      if (name.startsWith('.')) {
        continue; // .DS_Store and friends.
      }
      if (!name.endsWith('.wav')) {
        _formatProblems = true;
        errors.add(
          '$rel/$name: not a .wav file — phones usually record .m4a/.caf; '
          'convert it (hints below) and use lowercase .wav',
        );
        continue;
      }
      labels.add(name.substring(0, name.length - 4));
      final info = _WavInfo.read(file);
      if (info.error != null) {
        _formatProblems = true;
        errors.add('$rel/$name: ${info.error}');
        continue;
      }
      final problems = <String>[
        if (info.sampleRate != 16000) '${info.sampleRate} Hz (need 16000)',
        if (info.channels != 1) '${info.channels} ch (need mono)',
        if (info.bits != 16) '${info.bits}-bit (need 16)',
        if (info.audioFormat != 1) 'format ${info.audioFormat} (need PCM)',
      ];
      final desc = '${info.sampleRate} Hz  ${info.channels} ch  '
          '${info.bits}-bit  ${info.seconds.toStringAsFixed(1)} s';
      if (problems.isNotEmpty) {
        _formatProblems = true;
        errors.add('$rel/$name: $desc — ${problems.join(', ')}');
      } else {
        print('    $rel/$name  $desc');
        if (info.seconds < 0.3) {
          warnings.add(
            '$rel/$name: only ${info.seconds.toStringAsFixed(2)} s — '
            'probably a truncated take; re-record if possible',
          );
        }
      }
    }
    if (labels.isEmpty) {
      warnings.add('$rel: no WAV files found');
    }
    return labels;
  }

  void _finish() {
    if (_formatProblems) {
      print('\nConversion hints (either tool works):');
      print('  ffmpeg -i IN -ac 1 -ar 16000 -sample_fmt s16 OUT.wav');
      print('  sox IN -r 16000 -c 1 -b 16 OUT.wav');
      print('  batch: for f in *.m4a; do'
          r' ffmpeg -i "$f" -ac 1 -ar 16000 -sample_fmt s16'
          r' "${f%.m4a}.wav"; done');
    }
    if (warnings.isNotEmpty) {
      print('\n${warnings.length} warning(s):');
      for (final w in warnings) {
        print('  ⚠ $w');
      }
    }
    if (errors.isNotEmpty) {
      print('\n${errors.length} error(s) — fix before evaluating:');
      for (final e in errors) {
        print('  ✗ $e');
      }
      print('\nRESULT: INVALID');
    } else {
      print('\nRESULT: OK — evaluate with '
          'tool/speaker_eval.zsh --corpus $corpusDir --acceptance');
    }
  }
}

/// A probe label parsed against the canonical taxonomy; null when a token
/// is unknown or the word is missing (imperfect phone naming).
class _ParsedLabel {
  _ParsedLabel(
    this.word,
    this.style,
    this.distance,
    this.env, {
    required this.crosstalk,
  });

  final String word;
  final String style;
  final String distance;
  final String env;
  final bool crosstalk;
}

_ParsedLabel? _parseLabel(final String label) {
  String? word;
  String? style;
  String? distance;
  String? env;
  var crosstalk = false;
  for (final token in label.toLowerCase().split('_')) {
    if (kWords.contains(token) || token == 'other') {
      word = token;
    } else if (kStyles.contains(token)) {
      style = token;
    } else if (kDistances.contains(token)) {
      distance = token;
    } else if (kEnvs.contains(token)) {
      env = token;
    } else if (token == 'crosstalk') {
      crosstalk = true;
    } else if (RegExp(r'^\d+$').hasMatch(token)) {
      // take number — fine.
    } else if (const ['solo', 'slow', 'fast', 'sentence', 'content']
        .contains(token)) {
      // Legacy TTS-corpus aliases; the evaluator maps them.
      style ??= token == 'sentence' ? 'midsentence' : 'normal';
    } else {
      return null; // unknown token → unrecognized name.
    }
  }
  if (word == null) {
    return null;
  }
  return _ParsedLabel(
    word,
    style ?? 'normal',
    distance ?? '-',
    env ?? '-',
    crosstalk: crosstalk,
  );
}

/// Minimal RIFF/WAVE header reader — enough to report the format facts the
/// pipeline cares about without pulling in any audio dependency.
class _WavInfo {
  _WavInfo._({
    this.audioFormat = 0,
    this.channels = 0,
    this.sampleRate = 0,
    this.bits = 0,
    this.seconds = 0,
    this.error,
  });

  factory _WavInfo.read(final File file) {
    final Uint8List bytes;
    try {
      bytes = file.readAsBytesSync();
    } on FileSystemException catch (e) {
      return _WavInfo._(error: 'unreadable: ${e.message}');
    }
    if (bytes.length < 44) {
      return _WavInfo._(error: 'too small to be a WAV (${bytes.length} B)');
    }
    String tag(final int offset) =>
        String.fromCharCodes(bytes.sublist(offset, offset + 4));
    if (tag(4) == 'ftyp' || tag(4) == '\x00\x00\x00\x18') {
      return _WavInfo._(
        error: 'MP4/M4A container, not WAV — convert it (hints below)',
      );
    }
    if (tag(0) != 'RIFF' || tag(8) != 'WAVE') {
      return _WavInfo._(error: 'not a RIFF/WAVE file — convert it '
          '(hints below)');
    }
    final data = ByteData.sublistView(bytes);
    var audioFormat = 0;
    var channels = 0;
    var sampleRate = 0;
    var bits = 0;
    var dataBytes = 0;
    var offset = 12;
    while (offset + 8 <= bytes.length) {
      final chunkId = tag(offset);
      final chunkSize = data.getUint32(offset + 4, Endian.little);
      if (chunkId == 'fmt ' && offset + 24 <= bytes.length) {
        audioFormat = data.getUint16(offset + 8, Endian.little);
        channels = data.getUint16(offset + 10, Endian.little);
        sampleRate = data.getUint32(offset + 12, Endian.little);
        bits = data.getUint16(offset + 22, Endian.little);
      } else if (chunkId == 'data') {
        dataBytes = chunkSize;
      }
      offset += 8 + chunkSize + (chunkSize & 1); // chunks are word-aligned.
    }
    if (sampleRate == 0) {
      return _WavInfo._(error: 'no fmt chunk found — corrupt WAV?');
    }
    final bytesPerSecond = sampleRate * channels * (bits ~/ 8);
    return _WavInfo._(
      audioFormat: audioFormat,
      channels: channels,
      sampleRate: sampleRate,
      bits: bits,
      seconds: bytesPerSecond == 0 ? 0 : dataBytes / bytesPerSecond,
    );
  }

  final int audioFormat;
  final int channels;
  final int sampleRate;
  final int bits;
  final double seconds;
  final String? error;
}

String? _argValue(final List<String> args, final String name) {
  final i = args.indexOf(name);
  return (i >= 0 && i + 1 < args.length) ? args[i + 1] : null;
}
