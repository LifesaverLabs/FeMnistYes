// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:typed_data';

/// Pure chunk-list windowing for speaker identification audio (APP-311).
///
/// The old probe computed an embedding over the ENTIRE session's stream —
/// both partners' voices, silence, and noise mixed — which resembled
/// nobody. These helpers carve the right audio out of the rolling chunk
/// buffer instead: the trailing few seconds around a detected safeword
/// for probes, and overlapping windows across an enrollment recording
/// for multi-sample voiceprints.
// Intentionally a static-only namespace (same pattern as
// ModelVersionManager): pure functions grouped by domain.
// ignore: avoid_classes_with_only_static_members
abstract final class AudioWindowing {
  /// The trailing [seconds] of audio across [chunks], concatenated.
  /// Returns everything when the buffer holds less than the window.
  static Float32List takeRecent(
    final List<Float32List> chunks, {
    required final int sampleRate,
    required final double seconds,
  }) {
    final wanted = (seconds * sampleRate).round();
    final total = chunks.fold<int>(0, (final sum, final c) => sum + c.length);
    final take = total < wanted ? total : wanted;
    final out = Float32List(take);

    var writeEnd = take;
    for (var i = chunks.length - 1; i >= 0 && writeEnd > 0; i--) {
      final chunk = chunks[i];
      final copy = chunk.length < writeEnd ? chunk.length : writeEnd;
      out.setRange(
        writeEnd - copy,
        writeEnd,
        chunk.sublist(chunk.length - copy),
      );
      writeEnd -= copy;
    }
    return out;
  }

  /// Overlapping windows of [windowSeconds] every [hopSeconds] across all
  /// of [chunks] — enrollment audio becomes several voiceprint samples.
  /// Input shorter than a full window yields one best-effort window if it
  /// reaches [minWindowSeconds], else nothing.
  static List<Float32List> slidingWindows(
    final List<Float32List> chunks, {
    required final int sampleRate,
    required final double windowSeconds,
    required final double hopSeconds,
    final double minWindowSeconds = 1.5,
  }) {
    final total = chunks.fold<int>(0, (final sum, final c) => sum + c.length);
    final window = (windowSeconds * sampleRate).round();
    final hop = (hopSeconds * sampleRate).round();
    final minWindow = (minWindowSeconds * sampleRate).round();

    if (total < minWindow || window <= 0 || hop <= 0) {
      return [];
    }

    // Flatten once; enrollment audio is bounded (about a minute).
    final all = Float32List(total);
    var offset = 0;
    for (final chunk in chunks) {
      all.setRange(offset, offset + chunk.length, chunk);
      offset += chunk.length;
    }

    if (total < window) {
      return [all];
    }

    final windows = <Float32List>[];
    for (var start = 0; start + window <= total; start += hop) {
      windows.add(all.sublist(start, start + window));
    }
    return windows;
  }

  /// Drops whole chunks from the front of [chunks] until the total is at
  /// most [seconds] — a memory cap for the rolling buffer, measured in
  /// audio time rather than chunk count (chunk sizes vary by platform).
  static void trimToSeconds(
    final List<Float32List> chunks, {
    required final int sampleRate,
    required final double seconds,
  }) {
    final cap = (seconds * sampleRate).round();
    var total = chunks.fold<int>(0, (final sum, final c) => sum + c.length);
    while (chunks.length > 1 && total > cap) {
      total -= chunks.first.length;
      chunks.removeAt(0);
    }
  }
}
