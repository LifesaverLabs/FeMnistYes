// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/data/services/listening/speaker_discriminator.dart';
import 'package:saferyes/domain/common.dart';

void main() {
  const discriminator = SpeakerDiscriminator();

  Voiceprint vp(final Speaker speaker, final List<List<double>> samples) =>
      Voiceprint(speaker: speaker, embeddings: samples);

  group('cosineSimilarity', () {
    test('identical vectors score 1', () {
      expect(
        SpeakerDiscriminator.cosineSimilarity([1, 2, 3], [1, 2, 3]),
        closeTo(1, 1e-9),
      );
      // Scale-invariant: same direction, different magnitude.
      expect(
        SpeakerDiscriminator.cosineSimilarity([1, 2, 3], [2, 4, 6]),
        closeTo(1, 1e-9),
      );
    });

    test('orthogonal vectors score 0', () {
      expect(
        SpeakerDiscriminator.cosineSimilarity([1, 0], [0, 1]),
        closeTo(0, 1e-9),
      );
    });

    test('opposite vectors score -1', () {
      expect(
        SpeakerDiscriminator.cosineSimilarity([1, 0], [-1, 0]),
        closeTo(-1, 1e-9),
      );
    });
  });

  group('normalizedCentroid', () {
    test('averages L2-normalized samples', () {
      final centroid = SpeakerDiscriminator.normalizedCentroid([
        [2, 0], // normalizes to [1, 0]
        [0, 10], // normalizes to [0, 1] — magnitude must not dominate
      ]);
      expect(centroid[0], closeTo(0.5, 1e-9));
      expect(centroid[1], closeTo(0.5, 1e-9));
    });
  });

  group('identify with two enrolled voiceprints', () {
    final you = vp(Speaker.you, [
      [1, 0, 0],
    ]);
    final partner = vp(Speaker.partner, [
      [0, 1, 0],
    ]);

    test('clear winner with margin is matched', () {
      final match = discriminator.identify([0.95, 0.05, 0], [you, partner]);
      expect(match.decision, SpeakerDecision.matched);
      expect(match.speaker, Speaker.you);
      expect(match.runnerUp, Speaker.partner);
      expect(match.similarity, greaterThan(0.9));
      expect(match.margin, greaterThan(discriminator.minMargin));
    });

    test('high-but-close race is uncertain, never a coin flip', () {
      // Equidistant from both enrolled voices: similarity ~0.707 each.
      final match = discriminator.identify([1, 1, 0], [you, partner]);
      expect(match.decision, SpeakerDecision.uncertain);
      expect(match.margin, lessThan(discriminator.minMargin));
      // The leader is reported for logging, but decision says don't trust.
      expect(match.speaker, isNotNull);
      expect(match.runnerUp, isNotNull);
    });

    test('a stranger below the floor is unknown', () {
      final match = discriminator.identify([0, 0, 1], [you, partner]);
      expect(match.decision, SpeakerDecision.unknown);
      expect(match.speaker, isNull);
      expect(match.similarity, lessThan(discriminator.minSimilarity));
    });

    test('per-sample max lets a probe match one rendition of a voice', () {
      final multiSampleYou = vp(Speaker.you, [
        [1, 0, 0],
        [0, 0, 1], // A different rendition (e.g. shouted vs whispered).
      ]);
      final match = discriminator.identify(
        [0, 0.05, 0.99],
        [multiSampleYou, partner],
      );
      expect(match.decision, SpeakerDecision.matched);
      expect(match.speaker, Speaker.you);
    });
  });

  group('identify edge cases', () {
    test('no enrolled voiceprints is unknown', () {
      final match = discriminator.identify([1, 0, 0], []);
      expect(match.decision, SpeakerDecision.unknown);
      expect(match.speaker, isNull);
    });

    test('single voiceprint uses the stricter absolute bar', () {
      final you = vp(Speaker.you, [
        [1, 0, 0],
      ]);

      final strong = discriminator.identify([0.9, 0.1, 0], [you]);
      expect(strong.decision, SpeakerDecision.matched);
      expect(strong.speaker, Speaker.you);

      // Similarity ~0.45: above the multi-profile floor (0.40) but below
      // the single-profile bar (0.50) — without margin evidence it must
      // stay unknown.
      final weak = discriminator.identify([0.45, 0.89, 0], [you]);
      expect(weak.similarity, lessThan(discriminator.singleProfileThreshold));
      expect(weak.similarity, greaterThan(discriminator.minSimilarity));
      expect(weak.decision, SpeakerDecision.unknown);
      expect(weak.speaker, isNull);
    });

    test('wrong-dimension and empty samples are skipped, not crashed on', () {
      final corruptYou = vp(Speaker.you, [
        [1, 0], // Wrong dimension for a 3-d probe.
        <double>[], // Empty sample.
      ]);
      final partner = vp(Speaker.partner, [
        [0, 1, 0],
      ]);
      final match = discriminator.identify([0, 1, 0], [corruptYou, partner]);
      // Only partner is scorable → single-profile path, perfect match.
      expect(match.decision, SpeakerDecision.matched);
      expect(match.speaker, Speaker.partner);
    });
  });

  group('Voiceprint serialization', () {
    test('round-trips through JSON', () {
      final original = Voiceprint(
        speaker: Speaker.partner,
        embeddings: const [
          [0.1, 0.2, 0.3],
          [0.4, 0.5, 0.6],
        ],
        enrolledAt: DateTime.utc(2026, 7, 3, 12, 30),
      );
      final restored = Voiceprint.fromJson(original.toJson());
      expect(restored.speaker, Speaker.partner);
      expect(restored.embeddings, original.embeddings);
      expect(restored.enrolledAt, original.enrolledAt);
    });

    test('mean is the normalized centroid of the samples', () {
      final voiceprint = vp(Speaker.you, [
        [2, 0],
        [0, 10],
      ]);
      expect(voiceprint.mean[0], closeTo(0.5, 1e-9));
      expect(voiceprint.mean[1], closeTo(0.5, 1e-9));
      expect(vp(Speaker.you, []).mean, isEmpty);
    });
  });
}
