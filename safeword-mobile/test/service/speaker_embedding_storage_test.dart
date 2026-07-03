// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/service/speaker_embedding_storage.dart';

void main() {
  group('SpeakerProfile', () {
    final registeredAt = DateTime(2025, 1, 15, 10, 30);
    final embedding = [0.1, 0.2, 0.3, 0.4, 0.5];

    group('constructor', () {
      test('creates with required fields', () {
        final profile = SpeakerProfile(
          id: 'speaker-123',
          name: 'Test Speaker',
          embedding: embedding,
          registeredAt: registeredAt,
        );

        expect(profile.id, 'speaker-123');
        expect(profile.name, 'Test Speaker');
        expect(profile.embedding, embedding);
        expect(profile.registeredAt, registeredAt);
      });

      test('stores empty embedding', () {
        final profile = SpeakerProfile(
          id: 'speaker-123',
          name: 'Test Speaker',
          embedding: [],
          registeredAt: registeredAt,
        );

        expect(profile.embedding, isEmpty);
      });

      test('stores large embedding', () {
        final largeEmbedding = List.generate(512, (final i) => i * 0.001);
        final profile = SpeakerProfile(
          id: 'speaker-123',
          name: 'Test Speaker',
          embedding: largeEmbedding,
          registeredAt: registeredAt,
        );

        expect(profile.embedding.length, 512);
      });
    });

    group('fromJson factory', () {
      test('creates profile from JSON', () {
        final json = {
          'id': 'json-speaker',
          'name': 'JSON Speaker',
          'embedding': [0.1, 0.2, 0.3],
          'registeredAt': '2025-01-15T10:30:00.000',
        };

        final profile = SpeakerProfile.fromJson(json);

        expect(profile.id, 'json-speaker');
        expect(profile.name, 'JSON Speaker');
        expect(profile.embedding, [0.1, 0.2, 0.3]);
      });

      test('parses registeredAt as DateTime', () {
        final json = {
          'id': 'date-speaker',
          'name': 'Date Speaker',
          'embedding': [0.1],
          'registeredAt': '2025-06-15T14:30:45.000',
        };

        final profile = SpeakerProfile.fromJson(json);

        expect(profile.registeredAt.year, 2025);
        expect(profile.registeredAt.month, 6);
        expect(profile.registeredAt.day, 15);
      });

      test('handles empty embedding in JSON', () {
        final json = {
          'id': 'empty-speaker',
          'name': 'Empty Speaker',
          'embedding': <double>[],
          'registeredAt': '2025-01-15T10:30:00.000',
        };

        final profile = SpeakerProfile.fromJson(json);

        expect(profile.embedding, isEmpty);
      });

      test('handles double embeddings in JSON', () {
        final json = {
          'id': 'double-speaker',
          'name': 'Double Speaker',
          'embedding': [1.0, 2.0, 3.0],
          'registeredAt': '2025-01-15T10:30:00.000',
        };

        final profile = SpeakerProfile.fromJson(json);

        expect(profile.embedding, [1.0, 2.0, 3.0]);
      });
    });

    group('toJson method', () {
      test('converts profile to JSON', () {
        final profile = SpeakerProfile(
          id: 'to-json-speaker',
          name: 'To JSON Speaker',
          embedding: [0.1, 0.2, 0.3],
          registeredAt: registeredAt,
        );

        final json = profile.toJson();

        expect(json['id'], 'to-json-speaker');
        expect(json['name'], 'To JSON Speaker');
        // v2 (APP-311): samples serialize as 'embeddings'.
        expect(json['embeddings'], [
          [0.1, 0.2, 0.3],
        ]);
        expect(json['registeredAt'], contains('2025-01-15'));
      });

      test('converts registeredAt to ISO8601 string', () {
        final profile = SpeakerProfile(
          id: 'iso-speaker',
          name: 'ISO Speaker',
          embedding: [0.1],
          registeredAt: DateTime(2025, 12, 31, 23, 59, 59),
        );

        final json = profile.toJson();

        expect(json['registeredAt'], contains('2025-12-31'));
      });
    });

    group('round-trip serialization', () {
      test('fromJson toJson preserves all data', () {
        final originalJson = {
          'id': 'roundtrip-speaker',
          'name': 'Roundtrip Speaker',
          'embedding': [0.1, 0.2, 0.3, 0.4, 0.5],
          'registeredAt': '2025-01-15T10:30:00.000',
        };

        final profile = SpeakerProfile.fromJson(originalJson);
        final resultJson = profile.toJson();

        expect(resultJson['id'], originalJson['id']);
        expect(resultJson['name'], originalJson['name']);
        // A legacy single 'embedding' migrates to v2 'embeddings' on the
        // way through (APP-311) — the sample itself is preserved.
        expect(resultJson['embeddings'], [originalJson['embedding']]);
      });

      test('constructor toJson fromJson preserves data', () {
        final original = SpeakerProfile(
          id: 'original-speaker',
          name: 'Original Speaker',
          embedding: [0.5, 0.6, 0.7, 0.8, 0.9],
          registeredAt: registeredAt,
        );

        final json = original.toJson();
        final recreated = SpeakerProfile.fromJson(json);

        expect(recreated.id, original.id);
        expect(recreated.name, original.name);
        expect(recreated.embedding, original.embedding);
      });
    });

    group('name scenarios', () {
      test('single word name', () {
        final profile = SpeakerProfile(
          id: 'single-name',
          name: 'Alice',
          embedding: [0.1],
          registeredAt: registeredAt,
        );

        expect(profile.name, 'Alice');
      });

      test('full name', () {
        final profile = SpeakerProfile(
          id: 'full-name',
          name: 'Alice Johnson',
          embedding: [0.1],
          registeredAt: registeredAt,
        );

        expect(profile.name, 'Alice Johnson');
      });

      test('name with special characters', () {
        final profile = SpeakerProfile(
          id: 'special-name',
          name: "O'Connor-Smith",
          embedding: [0.1],
          registeredAt: registeredAt,
        );

        expect(profile.name, "O'Connor-Smith");
      });

      test('owner label', () {
        final profile = SpeakerProfile(
          id: 'owner',
          name: 'Owner',
          embedding: [0.1],
          registeredAt: registeredAt,
        );

        expect(profile.name, 'Owner');
      });

      test('partner label', () {
        final profile = SpeakerProfile(
          id: 'partner',
          name: 'Partner',
          embedding: [0.1],
          registeredAt: registeredAt,
        );

        expect(profile.name, 'Partner');
      });
    });

    group('id scenarios', () {
      test('UUID format id', () {
        final profile = SpeakerProfile(
          id: '550e8400-e29b-41d4-a716-446655440000',
          name: 'UUID Speaker',
          embedding: [0.1],
          registeredAt: registeredAt,
        );

        expect(profile.id, contains('-'));
      });

      test('simple string id', () {
        final profile = SpeakerProfile(
          id: 'speaker_1',
          name: 'Simple Speaker',
          embedding: [0.1],
          registeredAt: registeredAt,
        );

        expect(profile.id, 'speaker_1');
      });

      test('numeric string id', () {
        final profile = SpeakerProfile(
          id: '12345',
          name: 'Numeric Speaker',
          embedding: [0.1],
          registeredAt: registeredAt,
        );

        expect(profile.id, '12345');
      });
    });

    group('embedding scenarios', () {
      test('typical speaker embedding dimension', () {
        final typicalEmbedding = List.generate(256, (final i) => i * 0.001);
        final profile = SpeakerProfile(
          id: 'typical',
          name: 'Typical Speaker',
          embedding: typicalEmbedding,
          registeredAt: registeredAt,
        );

        expect(profile.embedding.length, 256);
      });

      test('normalized embedding values', () {
        final normalizedEmbedding = [0.0, 0.25, 0.5, 0.75, 1.0];
        final profile = SpeakerProfile(
          id: 'normalized',
          name: 'Normalized Speaker',
          embedding: normalizedEmbedding,
          registeredAt: registeredAt,
        );

        for (final value in profile.embedding) {
          expect(value, greaterThanOrEqualTo(0.0));
          expect(value, lessThanOrEqualTo(1.0));
        }
      });

      test('negative embedding values', () {
        final negativeEmbedding = [-0.5, -0.25, 0.0, 0.25, 0.5];
        final profile = SpeakerProfile(
          id: 'negative',
          name: 'Negative Speaker',
          embedding: negativeEmbedding,
          registeredAt: registeredAt,
        );

        expect(profile.embedding.first, lessThan(0));
      });

      test('very small embedding values', () {
        final smallEmbedding = [0.00001, 0.00002, 0.00003];
        final profile = SpeakerProfile(
          id: 'small',
          name: 'Small Speaker',
          embedding: smallEmbedding,
          registeredAt: registeredAt,
        );

        expect(profile.embedding.first, closeTo(0.00001, 0.0000001));
      });
    });
  });

  group('SpeakerEmbeddingStorage', () {
    group('singleton pattern', () {
      test('factory returns same instance', () {
        final storage1 = SpeakerEmbeddingStorage();
        final storage2 = SpeakerEmbeddingStorage();

        expect(identical(storage1, storage2), true);
      });
    });
  });
}
