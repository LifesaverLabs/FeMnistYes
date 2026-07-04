// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/data/services/listening/speaker_discriminator.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/domain/common.dart';

void main() {
  late Directory tempDir;
  late VoiceprintStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('voiceprint_store_test');
    store = VoiceprintStore(directoryProvider: () async => tempDir);
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('VoiceprintStore', () {
    test('loads empty when nothing has been saved', () async {
      expect(await store.load(), isEmpty);
    });

    test('round-trips both speakers through JSON on disk', () async {
      final enrolledAt = DateTime.utc(2026, 7, 3, 9, 15);
      await store.save(
        Voiceprint(
          speaker: Speaker.you,
          embeddings: const [
            [0.1, 0.2, 0.3],
            [0.4, 0.5, 0.6],
          ],
          enrolledAt: enrolledAt,
        ),
      );
      await store.save(
        const Voiceprint(
          speaker: Speaker.partner,
          embeddings: [
            [0.7, 0.8, 0.9],
          ],
        ),
      );

      // A fresh store instance proves the data really hit the disk.
      final reloaded = await VoiceprintStore(
        directoryProvider: () async => tempDir,
      ).load();
      expect(reloaded, hasLength(2));

      final you = reloaded.singleWhere((final v) => v.speaker == Speaker.you);
      expect(you.embeddings, [
        [0.1, 0.2, 0.3],
        [0.4, 0.5, 0.6],
      ]);
      expect(you.enrolledAt, enrolledAt);

      final partner = reloaded.singleWhere(
        (final v) => v.speaker == Speaker.partner,
      );
      expect(partner.embeddings, [
        [0.7, 0.8, 0.9],
      ]);
    });

    test('re-enrolling a speaker replaces their voiceprint', () async {
      await store.save(
        const Voiceprint(
          speaker: Speaker.you,
          embeddings: [
            [1.0, 0.0],
          ],
        ),
      );
      await store.save(
        const Voiceprint(
          speaker: Speaker.you,
          embeddings: [
            [0.0, 1.0],
            [0.5, 0.5],
          ],
        ),
      );

      final loaded = await store.load();
      expect(loaded, hasLength(1));
      expect(loaded.single.embeddings, [
        [0.0, 1.0],
        [0.5, 0.5],
      ]);
    });

    test('remove drops only the given speaker', () async {
      await store.save(
        const Voiceprint(
          speaker: Speaker.you,
          embeddings: [
            [1.0],
          ],
        ),
      );
      await store.save(
        const Voiceprint(
          speaker: Speaker.partner,
          embeddings: [
            [2.0],
          ],
        ),
      );

      await store.remove(Speaker.you);

      final loaded = await store.load();
      expect(loaded.single.speaker, Speaker.partner);
    });

    test('clear deletes everything', () async {
      await store.save(
        const Voiceprint(
          speaker: Speaker.you,
          embeddings: [
            [1.0],
          ],
        ),
      );
      await store.clear();
      expect(await store.load(), isEmpty);
    });

    test('a corrupt file loads as empty instead of crashing', () async {
      final file = File('${tempDir.path}/voiceprints.json');
      await file.writeAsString('{not json[');
      expect(await store.load(), isEmpty);
    });

    test('creates the storage directory when missing', () async {
      final nested = Directory('${tempDir.path}/a/b/c');
      final nestedStore = VoiceprintStore(
        directoryProvider: () async => nested,
      );
      await nestedStore.save(
        const Voiceprint(
          speaker: Speaker.partner,
          embeddings: [
            [3.0],
          ],
        ),
      );
      expect((await nestedStore.load()).single.speaker, Speaker.partner);
    });
  });
}
