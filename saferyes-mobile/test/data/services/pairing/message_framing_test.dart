// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/pairing/message_framing.dart';

Uint8List bytes(final List<int> values) => Uint8List.fromList(values);

void main() {
  group('MessageFraming + FrameAssembler', () {
    test('encode → reassemble round trip', () {
      final message = bytes(List<int>.generate(100, (final i) => i % 256));
      final chunks = MessageFraming.encode(message, chunkSize: 20);

      expect(chunks.every((final c) => c.length <= 20), isTrue);

      final assembler = FrameAssembler();
      final received = <Uint8List>[];
      for (final chunk in chunks) {
        received.addAll(assembler.addChunk(chunk));
      }
      expect(received, hasLength(1));
      expect(received.single, equals(message));
    });

    test('round trip with chunkSize 1 (every boundary split)', () {
      final message = bytes([9, 8, 7, 6, 5]);
      final chunks = MessageFraming.encode(message, chunkSize: 1);
      // 4-byte prefix + 5 payload bytes.
      expect(chunks, hasLength(9));

      final assembler = FrameAssembler();
      final received = <Uint8List>[];
      for (final chunk in chunks) {
        received.addAll(assembler.addChunk(chunk));
      }
      expect(received.single, equals(message));
    });

    test('length prefix split across chunks reassembles', () {
      final message = bytes([1, 2, 3]);
      final framed = MessageFraming.encode(message, chunkSize: 1024).single;

      final assembler = FrameAssembler();
      // Deliver 3 bytes of the 4-byte prefix first, then the rest.
      expect(assembler.addChunk(framed.sublist(0, 3)), isEmpty);
      final received = assembler.addChunk(framed.sublist(3));
      expect(received.single, equals(message));
    });

    test('two messages arriving in one chunk both emit', () {
      final first = bytes([1, 1, 1]);
      final second = bytes([2, 2]);
      final wire = [
        ...MessageFraming.encode(first, chunkSize: 1024).single,
        ...MessageFraming.encode(second, chunkSize: 1024).single,
      ];

      final received = FrameAssembler().addChunk(wire);
      expect(received, hasLength(2));
      expect(received[0], equals(first));
      expect(received[1], equals(second));
    });

    test('empty message round trips', () {
      final chunks = MessageFraming.encode(bytes([]), chunkSize: 20);
      final received = FrameAssembler().addChunk(chunks.single);
      expect(received.single, isEmpty);
    });

    test('oversize message is rejected on encode', () {
      expect(
        () => MessageFraming.encode(
          Uint8List(MessageFraming.maxMessageLength + 1),
          chunkSize: 20,
        ),
        throwsArgumentError,
      );
    });

    test('non-positive chunk size is rejected', () {
      expect(
        () => MessageFraming.encode(bytes([1]), chunkSize: 0),
        throwsArgumentError,
      );
    });

    test('malicious declared length throws and resets', () {
      final assembler = FrameAssembler();
      // 0xFFFFFFFF length prefix.
      expect(
        () => assembler.addChunk([0xFF, 0xFF, 0xFF, 0xFF, 0x00]),
        throwsFormatException,
      );
      // After reset the assembler recovers.
      assembler.reset();
      final message = bytes([5, 5, 5]);
      final chunks = MessageFraming.encode(message, chunkSize: 4);
      final received = <Uint8List>[];
      for (final chunk in chunks) {
        received.addAll(assembler.addChunk(chunk));
      }
      expect(received.single, equals(message));
    });
  });

  group('SessionCipher (AES-256-GCM)', () {
    final keyA = List<int>.generate(32, (final i) => i);
    final keyB = List<int>.generate(32, (final i) => 255 - i);

    test('seal → open round trip', () async {
      final cipher = SessionCipher(keyA);
      final plaintext = bytes(List<int>.generate(300, (final i) => i % 251));

      final sealed = (await cipher.seal(plaintext)).bytes;
      expect(
        sealed.length,
        plaintext.length + SessionCipher.nonceLength + SessionCipher.tagLength,
      );
      expect(sealed, isNot(equals(plaintext)));
      expect(await cipher.open(sealed), equals(plaintext));
    });

    test('open with the wrong key fails authentication', () async {
      final sealed = (await SessionCipher(keyA).seal(bytes([1, 2, 3]))).bytes;
      await expectLater(
        SessionCipher(keyB).open(sealed),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    });

    test('tampered ciphertext fails authentication', () async {
      final cipher = SessionCipher(keyA);
      final sealed = (await cipher.seal(bytes([1, 2, 3, 4]))).bytes;
      sealed[SessionCipher.nonceLength] ^= 0x01;
      await expectLater(
        cipher.open(sealed),
        throwsA(isA<SecretBoxAuthenticationError>()),
      );
    });

    test('truncated input is rejected as malformed', () async {
      final cipher = SessionCipher(keyA);
      await expectLater(cipher.open(bytes([1, 2, 3])), throwsArgumentError);
    });

    test('wrong key length is rejected at construction', () {
      expect(() => SessionCipher(List<int>.filled(16, 0)), throwsArgumentError);
    });

    test('nonces are fresh per message', () async {
      final cipher = SessionCipher(keyA);
      final one = (await cipher.seal(bytes([7]))).bytes;
      final two = (await cipher.seal(bytes([7]))).bytes;
      expect(
        one.sublist(0, SessionCipher.nonceLength),
        isNot(equals(two.sublist(0, SessionCipher.nonceLength))),
      );
    });
  });
}
