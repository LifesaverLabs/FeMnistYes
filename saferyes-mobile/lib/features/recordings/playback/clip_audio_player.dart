// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:io';
import 'dart:typed_data';

import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Playback seam for decrypted sealed clips, so the cubit stays
/// platform-free (tests inject a fake; the app injects
/// [JustAudioClipPlayer]).
abstract interface class ClipAudioPlayer {
  /// Starts playing [pcm16] (16 kHz mono PCM16 — the sealed clips' plaintext
  /// format). Resolves when playback has STARTED, not finished.
  Future<void> play(final Uint8List pcm16);

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();

  /// Fires when a clip finishes on its own.
  Stream<void> get completed;

  Future<void> dispose();
}

/// Real player: wraps the PCM in a WAV header, writes it to a temp file
/// (decrypted audio only ever exists transiently — never stored), and plays
/// it with `just_audio`.
class JustAudioClipPlayer implements ClipAudioPlayer {
  JustAudioClipPlayer({final AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  static const int _sampleRate = 16000;

  final AudioPlayer _player;
  File? _tempFile;

  @override
  Stream<void> get completed => _player.processingStateStream
      .where((final s) => s == ProcessingState.completed)
      .map((final _) {});

  @override
  Future<void> play(final Uint8List pcm16) async {
    await stop();
    final Directory dir = await getTemporaryDirectory();
    final File file = File(
      p.join(dir.path, 'clip_${DateTime.now().microsecondsSinceEpoch}.wav'),
    );
    await file.writeAsBytes(wavFromPcm16(pcm16, sampleRate: _sampleRate));
    _tempFile = file;
    await _player.setFilePath(file.path);
    await _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.play();

  @override
  Future<void> stop() async {
    await _player.stop();
    final File? file = _tempFile;
    _tempFile = null;
    if (file != null && file.existsSync()) {
      try {
        await file.delete();
      } on Object {
        // Best-effort cleanup; the OS clears the temp dir regardless.
      }
    }
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _player.dispose();
  }
}

/// Wraps raw 16-bit little-endian mono PCM in a standard 44-byte WAV header.
Uint8List wavFromPcm16(
  final Uint8List pcm16, {
  required final int sampleRate,
}) {
  const int channels = 1;
  const int bitsPerSample = 16;
  final int byteRate = sampleRate * channels * bitsPerSample ~/ 8;
  final int dataLength = pcm16.length;
  final ByteData header = ByteData(44);

  void ascii(final int offset, final String s) {
    for (var i = 0; i < s.length; i++) {
      header.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  header.setUint32(4, 36 + dataLength, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  header.setUint32(16, 16, Endian.little); // PCM fmt chunk size
  header.setUint16(20, 1, Endian.little); // PCM
  header.setUint16(22, channels, Endian.little);
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, byteRate, Endian.little);
  header.setUint16(32, channels * bitsPerSample ~/ 8, Endian.little);
  header.setUint16(34, bitsPerSample, Endian.little);
  ascii(36, 'data');
  header.setUint32(40, dataLength, Endian.little);

  final out = Uint8List(44 + dataLength);
  out.setRange(0, 44, header.buffer.asUint8List());
  out.setRange(44, out.length, pcm16);
  return out;
}
