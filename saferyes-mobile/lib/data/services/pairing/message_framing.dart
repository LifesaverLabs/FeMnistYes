// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Length-prefixed framing for BLE transports.
///
/// A logical message is framed as a 4-byte big-endian length followed by
/// the payload, then split into ATT-sized chunks. The receiver feeds raw
/// chunks into a [FrameAssembler] which emits complete messages
/// regardless of how the bytes were segmented in transit.
///
/// Ported unchanged from safeword-mobile's `BleMessageFraming` — the
/// framing is deliberately identical so both apps' BLE stacks behave the
/// same on the wire (the GATT UUIDs, not the framing, keep them apart).
class MessageFraming {
  MessageFraming._();

  static const int lengthPrefixSize = 4;

  /// Upper bound on a single logical message; anything larger is rejected
  /// to protect against corrupt or malicious length prefixes.
  static const int maxMessageLength = 8192;

  /// Frames [message] and splits it into chunks of at most [chunkSize]
  /// bytes.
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

/// Incrementally reassembles messages framed by [MessageFraming.encode].
class FrameAssembler {
  final List<int> _buffer = [];

  /// Adds incoming [chunk] bytes and returns any complete messages.
  ///
  /// Throws [FormatException] if a declared message length exceeds
  /// [MessageFraming.maxMessageLength]; callers should drop the
  /// connection and [reset].
  List<Uint8List> addChunk(final List<int> chunk) {
    _buffer.addAll(chunk);
    final messages = <Uint8List>[];

    while (_buffer.length >= MessageFraming.lengthPrefixSize) {
      final prefix = Uint8List.fromList(
        _buffer.sublist(0, MessageFraming.lengthPrefixSize),
      );
      final declaredLength = ByteData.view(prefix.buffer).getUint32(0);
      if (declaredLength > MessageFraming.maxMessageLength) {
        _buffer.clear();
        throw FormatException(
          'Declared message length $declaredLength exceeds maximum '
          '${MessageFraming.maxMessageLength}',
        );
      }

      final totalLength = MessageFraming.lengthPrefixSize + declaredLength;
      if (_buffer.length < totalLength) {
        break;
      }

      messages.add(
        Uint8List.fromList(
          _buffer.sublist(MessageFraming.lengthPrefixSize, totalLength),
        ),
      );
      _buffer.removeRange(0, totalLength);
    }
    return messages;
  }

  /// Discards any partially received message.
  void reset() => _buffer.clear();
}

/// A payload that has already been AES-256-GCM sealed by [SessionCipher.seal]
/// — the ONLY way to obtain one (the constructor is private to this library).
///
/// `SyncTransport.send` accepts only a [SealedMessage], so it is impossible to
/// put plaintext on the pairing channel: unsealed sends are a compile error.
class SealedMessage {
  const SealedMessage._(this.bytes);

  /// The on-wire bytes: `nonce (12) || ciphertext || tag (16)`.
  final Uint8List bytes;
}

/// AES-256-GCM sealing of logical messages with the pairing session key.
///
/// Sits above the framing: plaintext → [seal] → framed/chunked over GATT
/// → [FrameAssembler] → [open] → plaintext. The wire format is
/// `nonce (12 bytes) || ciphertext || tag (16 bytes)`, matching
/// safeword-mobile's `PairingCryptoService.aesGcmSeal`/`aesGcmOpen`
/// (ported here as an instance-per-session cipher rather than statics).
class SessionCipher {
  /// [sessionKey] must be the 32-byte key from
  /// `EcdhKeyService.deriveSessionKey`.
  SessionCipher(final List<int> sessionKey)
    : _sessionKey = List.unmodifiable(sessionKey) {
    if (sessionKey.length != 32) {
      throw ArgumentError.value(
        sessionKey.length,
        'sessionKey',
        'must be 32 bytes',
      );
    }
  }

  static const int nonceLength = 12;
  static const int tagLength = 16;

  final List<int> _sessionKey;
  final AesGcm _algorithm = AesGcm.with256bits();

  /// Encrypts [plaintext] into a [SealedMessage] (`nonce || ciphertext ||
  /// tag`) — the only way to produce something `SyncTransport.send` will take.
  Future<SealedMessage> seal(final List<int> plaintext) async {
    final nonce = _algorithm.newNonce();
    final secretBox = await _algorithm.encrypt(
      plaintext,
      secretKey: SecretKey(_sessionKey),
      nonce: nonce,
    );
    return SealedMessage._(
      Uint8List.fromList(nonce + secretBox.cipherText + secretBox.mac.bytes),
    );
  }

  /// Decrypts the output of [seal].
  ///
  /// Throws [ArgumentError] on malformed input and
  /// [SecretBoxAuthenticationError] when authentication fails (wrong key
  /// or tampered bytes).
  Future<Uint8List> open(final List<int> sealed) async {
    if (sealed.length < nonceLength + tagLength) {
      throw ArgumentError.value(
        sealed.length,
        'sealed',
        'too short to hold nonce and tag',
      );
    }
    final nonce = sealed.sublist(0, nonceLength);
    final cipherText = sealed.sublist(nonceLength, sealed.length - tagLength);
    final mac = Mac(sealed.sublist(sealed.length - tagLength));
    final clearText = await _algorithm.decrypt(
      SecretBox(cipherText, nonce: nonce, mac: mac),
      secretKey: SecretKey(_sessionKey),
    );
    return Uint8List.fromList(clearText);
  }
}
