// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:record/record.dart';

import 'package:saferyes/features/recordings/capture/rolling_audio_buffer.dart';
import 'package:saferyes/features/recordings/capture/streaming_rolling_audio_buffer.dart';

/// The real device microphone as a continuous 16 kHz mono PCM stream — the
/// source that feeds [StreamingRollingAudioBuffer] on hardware (see
/// `docs/sealed_recording_sync.md`). Device-only: it drives the OS mic, so it
/// is exercised through `MANUAL_TESTING_REQUIRED.md`, not `flutter test`
/// (tests inject a synthetic stream instead).
class MicPcmSource {
  MicPcmSource({final AudioRecorder? recorder})
    : _recorder = recorder ?? AudioRecorder();

  /// 16 kHz, 16-bit, mono — matches the on-device safeword pipeline and keeps
  /// clips small enough to replicate over BLE.
  static const int sampleRate = 16000;

  /// Bytes per second at 16-bit mono (2 bytes/sample) — the buffer needs this
  /// to size its window and tail in bytes.
  static const int bytesPerSecond = sampleRate * 2;

  final AudioRecorder _recorder;

  /// Whether mic permission is (or can be) granted.
  Future<bool> hasPermission() => _recorder.hasPermission();

  /// Opens the mic stream. Listening starts capture; cancelling the
  /// subscription (buffer `discard`) stops the mic via the `finally`.
  Stream<Uint8List> open() async* {
    final Stream<Uint8List> stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
      ),
    );
    try {
      yield* stream;
    } finally {
      await _recorder.stop();
    }
  }
}

/// Builds a device rolling buffer backed by the real microphone.
RollingAudioBuffer buildMicRollingBuffer({
  final Duration window = const Duration(seconds: 10),
}) {
  final source = MicPcmSource();
  return StreamingRollingAudioBuffer(
    openSource: source.open,
    bytesPerSecond: MicPcmSource.bytesPerSecond,
    window: window,
  );
}
