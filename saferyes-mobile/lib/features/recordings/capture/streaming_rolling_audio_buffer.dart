// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:typed_data';

import 'package:saferyes/features/recordings/capture/rolling_audio_buffer.dart';

/// [RollingAudioBuffer] over a single continuous PCM stream (the device mic on
/// hardware; a synthetic stream in tests). See `docs/sealed_recording_sync.md`.
///
/// One stream feeds everything. While idle, bytes accrue into a ring trimmed to
/// [window]; older audio falls off and is never persisted. [sealFrom] flips a
/// switch — from that instant, incoming bytes go to the tail instead of the
/// ring — so the lead (the ring at the seal instant) and the tail (bytes after
/// it) are two slices of the same stream cut at ONE boundary: no byte is in
/// both (no overlap) and none between them is dropped (no gap).
class StreamingRollingAudioBuffer implements RollingAudioBuffer {
  StreamingRollingAudioBuffer({
    required final Stream<Uint8List> Function() openSource,
    required final int bytesPerSecond,
    final Duration window = const Duration(seconds: 10),
  }) : _openSource = openSource,
       _bytesPerSecond = bytesPerSecond,
       _window = window,
       _windowBytes = (bytesPerSecond * window.inMicroseconds / 1000000)
           .round();

  final Stream<Uint8List> Function() _openSource;
  final int _bytesPerSecond;
  final Duration _window;
  final int _windowBytes;

  StreamSubscription<Uint8List>? _subscription;

  // Ring of the most recent <= [_windowBytes] bytes.
  final List<Uint8List> _ring = [];
  int _ringLength = 0;

  // Active tail collection during a seal.
  _TailCollector? _tail;

  @override
  Duration get window => _window;

  @override
  bool get isRunning => _subscription != null;

  @override
  void start() {
    if (_subscription != null) {
      return;
    }
    _subscription = _openSource().listen(_onData);
  }

  void _onData(final Uint8List chunk) {
    final tail = _tail;
    if (tail != null) {
      if (tail.add(chunk)) {
        _finishSeal(tail);
      }
      return;
    }
    _ring.add(chunk);
    _ringLength += chunk.length;
    var excess = _ringLength - _windowBytes;
    while (excess > 0) {
      final first = _ring.first;
      if (first.length <= excess) {
        _ring.removeAt(0);
        _ringLength -= first.length;
        excess -= first.length;
      } else {
        _ring[0] = Uint8List.sublistView(first, excess);
        _ringLength -= excess;
        excess = 0;
      }
    }
  }

  @override
  Future<PreRolledCapture> sealFrom({required final Duration tail}) {
    if (_subscription == null) {
      throw StateError('sealFrom() before start()');
    }
    if (_tail != null) {
      throw StateError('a seal is already in progress');
    }
    // Snapshot the ring as the lead; every later byte becomes the tail.
    final Uint8List lead = _concat(_ring, _ringLength);
    final int tailBytes = (_bytesPerSecond * tail.inMicroseconds / 1000000)
        .round();
    final collector = _TailCollector(lead: lead, tailBytes: tailBytes);
    _tail = collector;
    if (tailBytes == 0) {
      _finishSeal(collector);
    }
    return collector.completer.future;
  }

  void _finishSeal(final _TailCollector collector) {
    _tail = null;
    final Uint8List tailBytes = _concat(
      collector.chunks,
      collector.collected,
    ).sublist(0, collector.tailBytes.clamp(0, collector.collected));
    final builder = BytesBuilder(copy: false)
      ..add(collector.lead)
      ..add(tailBytes);
    final Uint8List pcm = builder.toBytes();
    collector.completer.complete(
      PreRolledCapture(
        pcm: pcm,
        lead: _durationOf(collector.lead.length),
        total: _durationOf(pcm.length),
      ),
    );
  }

  Duration _durationOf(final int bytes) =>
      Duration(microseconds: (bytes * 1000000 / _bytesPerSecond).round());

  static Uint8List _concat(
    final List<Uint8List> chunks,
    final int totalLength,
  ) {
    final out = Uint8List(totalLength);
    var offset = 0;
    for (final chunk in chunks) {
      out.setRange(offset, offset + chunk.length, chunk);
      offset += chunk.length;
    }
    return out;
  }

  @override
  Future<void> discard() async {
    await _subscription?.cancel();
    _subscription = null;
    _ring.clear();
    _ringLength = 0;
    final tail = _tail;
    _tail = null;
    if (tail != null && !tail.completer.isCompleted) {
      tail.completer.completeError(StateError('buffer discarded mid-seal'));
    }
  }
}

class _TailCollector {
  _TailCollector({required this.lead, required this.tailBytes});

  final Uint8List lead;
  final int tailBytes;
  final List<Uint8List> chunks = [];
  int collected = 0;
  final Completer<PreRolledCapture> completer = Completer<PreRolledCapture>();

  /// Adds a chunk; returns true once at least [tailBytes] have been collected.
  bool add(final Uint8List chunk) {
    chunks.add(chunk);
    collected += chunk.length;
    return collected >= tailBytes;
  }
}
