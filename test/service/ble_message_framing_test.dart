// Copyright © 2025 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:convert';
import 'dart:typed_data';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/ble_message_framing.dart';

void main() {
  group('BleMessageFraming.encode', () {
    test('prefixes the message with a 4-byte big-endian length', () {
      final message = Uint8List.fromList(utf8.encode('hello'));
      final chunks = BleMessageFraming.encode(message, chunkSize: 512);
      expect(chunks, hasLength(1));
      expect(chunks.first.sublist(0, 4), [0, 0, 0, 5]);
      expect(utf8.decode(chunks.first.sublist(4)), 'hello');
    });

    test('splits framed bytes into chunks no larger than chunkSize', () {
      final message = Uint8List.fromList(List.generate(100, (final i) => i));
      final chunks = BleMessageFraming.encode(message, chunkSize: 20);
      // 104 framed bytes → 5 chunks of 20 + 1 chunk of 4.
      expect(chunks, hasLength(6));
      for (final chunk in chunks.sublist(0, 5)) {
        expect(chunk.length, 20);
      }
      expect(chunks.last.length, 4);
    });

    test('rejects invalid chunk sizes', () {
      expect(
        () => BleMessageFraming.encode(Uint8List(1), chunkSize: 0),
        throwsArgumentError,
      );
    });

    test('rejects messages over the maximum length', () {
      expect(
        () => BleMessageFraming.encode(
          Uint8List(BleMessageFraming.maxMessageLength + 1),
          chunkSize: 20,
        ),
        throwsArgumentError,
      );
    });
  });

  group('FrameAssembler', () {
    Uint8List roundTripPayload(final int length) =>
        Uint8List.fromList(List.generate(length, (final i) => i % 256));

    for (final chunkSize in [20, 180, 512]) {
      test('reassembles a message chunked at $chunkSize bytes', () {
        final message = roundTripPayload(300);
        final assembler = FrameAssembler();
        final received = <Uint8List>[];
        final chunks = BleMessageFraming.encode(message, chunkSize: chunkSize);
        for (final chunk in chunks) {
          received.addAll(assembler.addChunk(chunk));
        }
        expect(received, hasLength(1));
        expect(received.single, message);
      });
    }

    test('handles a length prefix split across chunk boundaries', () {
      final message = roundTripPayload(10);
      final framed = BleMessageFraming.encode(message, chunkSize: 512).single;
      final assembler = FrameAssembler();
      // Feed 2 bytes at a time so the 4-byte prefix straddles chunks.
      final received = <Uint8List>[];
      for (int i = 0; i < framed.length; i += 2) {
        final end = (i + 2 < framed.length) ? i + 2 : framed.length;
        received.addAll(assembler.addChunk(framed.sublist(i, end)));
      }
      expect(received, hasLength(1));
      expect(received.single, message);
    });

    test('handles two messages back-to-back in one chunk', () {
      final first = Uint8List.fromList(utf8.encode('first'));
      final second = Uint8List.fromList(utf8.encode('second message'));
      final combined = Uint8List.fromList([
        ...BleMessageFraming.encode(first, chunkSize: 512).single,
        ...BleMessageFraming.encode(second, chunkSize: 512).single,
      ]);
      final assembler = FrameAssembler();
      final received = assembler.addChunk(combined);
      expect(received, hasLength(2));
      expect(utf8.decode(received[0]), 'first');
      expect(utf8.decode(received[1]), 'second message');
    });

    test('emits nothing until a message is complete', () {
      final message = roundTripPayload(50);
      final chunks = BleMessageFraming.encode(message, chunkSize: 20);
      final assembler = FrameAssembler();
      for (final chunk in chunks.sublist(0, chunks.length - 1)) {
        expect(assembler.addChunk(chunk), isEmpty);
      }
      expect(assembler.addChunk(chunks.last), hasLength(1));
    });

    test('throws on a declared length over the maximum', () {
      final assembler = FrameAssembler();
      final badPrefix = Uint8List.fromList([0xFF, 0xFF, 0xFF, 0xFF]);
      expect(
        () => assembler.addChunk(badPrefix),
        throwsA(isA<FormatException>()),
      );
    });

    test('reset clears partial state', () {
      final message = roundTripPayload(50);
      final chunks = BleMessageFraming.encode(message, chunkSize: 20);
      final assembler = FrameAssembler()
        ..addChunk(chunks.first)
        ..reset();
      // After reset, a fresh complete message parses cleanly.
      final fresh = BleMessageFraming.encode(message, chunkSize: 512).single;
      final received = assembler.addChunk(fresh);
      expect(received, hasLength(1));
      expect(received.single, message);
    });
  });
}
