// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:typed_data';

/// Length-prefixed framing for BLE transports.
///
/// A logical message is framed as a 4-byte big-endian length followed by the
/// payload, then split into ATT-sized chunks. The receiver feeds raw chunks
/// into a [FrameAssembler] which emits complete messages regardless of how
/// the bytes were segmented in transit.
class BleMessageFraming {
  BleMessageFraming._();

  static const int lengthPrefixSize = 4;

  /// Upper bound on a single logical message; anything larger is rejected to
  /// protect against corrupt or malicious length prefixes.
  static const int maxMessageLength = 8192;

  /// Frames [message] and splits it into chunks of at most [chunkSize] bytes.
  static List<Uint8List> encode(
    final Uint8List message, {
    required final int chunkSize,
  }) {
    if (chunkSize <= 0) {
      throw ArgumentError.value(chunkSize, 'chunkSize', 'must be positive');
    }
    if (message.length > maxMessageLength) {
      throw ArgumentError.value(
        message.length,
        'message',
        'exceeds maxMessageLength ($maxMessageLength)',
      );
    }

    final framed = Uint8List(lengthPrefixSize + message.length);
    ByteData.view(framed.buffer).setUint32(0, message.length);
    framed.setRange(lengthPrefixSize, framed.length, message);

    final chunks = <Uint8List>[];
    for (int offset = 0; offset < framed.length; offset += chunkSize) {
      final end = (offset + chunkSize < framed.length)
          ? offset + chunkSize
          : framed.length;
      chunks.add(framed.sublist(offset, end));
    }
    return chunks;
  }
}

/// Incrementally reassembles messages framed by [BleMessageFraming.encode].
class FrameAssembler {
  final List<int> _buffer = [];

  /// Adds incoming [chunk] bytes and returns any complete messages.
  ///
  /// Throws [FormatException] if a declared message length exceeds
  /// [BleMessageFraming.maxMessageLength]; callers should drop the
  /// connection and [reset].
  List<Uint8List> addChunk(final List<int> chunk) {
    _buffer.addAll(chunk);
    final messages = <Uint8List>[];

    while (_buffer.length >= BleMessageFraming.lengthPrefixSize) {
      final prefix = Uint8List.fromList(
        _buffer.sublist(0, BleMessageFraming.lengthPrefixSize),
      );
      final declaredLength = ByteData.view(prefix.buffer).getUint32(0);
      if (declaredLength > BleMessageFraming.maxMessageLength) {
        _buffer.clear();
        throw FormatException(
          'Declared message length $declaredLength exceeds maximum '
          '${BleMessageFraming.maxMessageLength}',
        );
      }

      final totalLength = BleMessageFraming.lengthPrefixSize + declaredLength;
      if (_buffer.length < totalLength) {
        break;
      }

      messages.add(
        Uint8List.fromList(
          _buffer.sublist(BleMessageFraming.lengthPrefixSize, totalLength),
        ),
      );
      _buffer.removeRange(0, totalLength);
    }
    return messages;
  }

  /// Discards any partially received message.
  void reset() => _buffer.clear();
}
