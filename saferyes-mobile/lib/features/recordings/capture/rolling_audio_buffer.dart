// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

/// See `docs/sealed_recording_sync.md`. The ephemeral pre-roll buffer that
/// lets a sealed clip include the safeword utterance itself.
///
/// A session runs ONE continuous PCM capture. This buffer keeps only the most
/// recent [window] (~10s) of it; everything older is dropped and nothing is
/// persisted — until a yellow/red safeword seals a clip. Because safeword
/// detection lands a beat *after* the word is spoken, the word (and its lead-up)
/// is already in this buffer; a post-trigger-only recording would miss it.
///
/// Real capture: `StreamingRollingAudioBuffer` fed by `MicPcmSource`.
abstract interface class RollingAudioBuffer {
  /// The pre-roll retained ahead of a trigger (~10s).
  Duration get window;

  bool get isRunning;

  /// Begins continuous capture into the ring (at session start).
  void start();

  /// Ends capture and discards the buffer — a clean/green session persists
  /// nothing.
  Future<void> discard();

  /// Seals a clip at the current instant and returns a SINGLE contiguous PCM
  /// stream: the buffered lead (up to [window], containing the safeword) joined
  /// to [tail] of continued capture that follows the seal boundary.
  ///
  /// Critical contract — **no overlap, no gap**: the lead and the tail are two
  /// slices of the *same* continuous capture, cut at one sample boundary (the
  /// seal instant). No sample appears in both halves (no duplicated audio) and
  /// no sample between them is dropped (no gap). Do NOT implement this by
  /// freezing the ring *and* starting a second recorder — that double-counts or
  /// gaps the audio around the trigger. Keep the one stream; mark the boundary.
  Future<PreRolledCapture> sealFrom({required final Duration tail});
}

/// The contiguous result of [RollingAudioBuffer.sealFrom]: [lead] of pre-roll
/// followed seamlessly by the post-trigger tail, together spanning [total].
class PreRolledCapture {
  const PreRolledCapture({
    required this.pcm,
    required this.lead,
    required this.total,
  });

  /// Raw PCM: the lead and tail already joined into one contiguous stream.
  final Uint8List pcm;

  /// How much of [pcm] precedes the seal boundary (≤ [RollingAudioBuffer.window]).
  final Duration lead;

  /// Total span of [pcm] (lead + tail).
  final Duration total;
}
