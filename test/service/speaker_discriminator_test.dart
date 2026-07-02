// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/speaker_discriminator.dart';
import 'package:safeword/service/speaker_embedding_storage.dart';

void main() {
  final registeredAt = DateTime(2026, 7, 2, 9);

  SpeakerProfile profile(
    final String name,
    final List<List<double>> embeddings,
  ) => SpeakerProfile(
    id: name.toLowerCase(),
    name: name,
    embeddings: embeddings,
    registeredAt: registeredAt,
  );

  const discriminator = SpeakerDiscriminator();

  group('SpeakerDiscriminator (APP-311)', () {
    // Two same-register voices: close in embedding space, but separable.
    final owner = profile('Dana', [
      [1.0, 0.05, 0.0, 0.0],
      [0.98, 0.10, 0.05, 0.0],
      [0.99, 0.0, 0.08, 0.02],
    ]);
    final partner = profile('Alex', [
      [0.80, 0.60, 0.0, 0.0],
      [0.78, 0.62, 0.04, 0.0],
    ]);

    test('a probe near the owner matches the owner with a real margin', () {
      final match = discriminator.identify(
        [0.99, 0.06, 0.02, 0.0],
        [owner, partner],
      );

      expect(match.decision, SpeakerDecision.matched);
      expect(match.profile?.name, 'Dana');
      expect(match.margin, greaterThanOrEqualTo(0.10));
    });

    test('a probe near the partner matches the partner', () {
      final match = discriminator.identify(
        [0.79, 0.61, 0.02, 0.0],
        [owner, partner],
      );

      expect(match.decision, SpeakerDecision.matched);
      expect(match.profile?.name, 'Alex');
    });

    test('a probe between two similar voices is UNCERTAIN — never a '
        'coin flip', () {
      // Halfway between Dana and Alex: both similarities are high, the
      // margin is tiny. Guessing here would misattribute a safeword.
      final match = discriminator.identify(
        [0.93, 0.36, 0.0, 0.0],
        [owner, partner],
      );

      expect(match.decision, SpeakerDecision.uncertain);
      expect(match.profile, isNotNull); // the leader is still reported…
      expect(match.runnerUp, isNotNull); // …alongside who it might be.
    });

    test('a voice unlike anyone enrolled is unknown', () {
      final match = discriminator.identify(
        [0.0, 0.0, 1.0, 0.0],
        [owner, partner],
      );

      expect(match.decision, SpeakerDecision.unknown);
      expect(match.profile, isNull);
    });

    test('multiple enrollment samples rescue an off-centroid probe', () {
      // The probe matches Dana's third sample far better than her
      // centroid — per-sample max scoring is what makes short safeword
      // utterances workable.
      final match = discriminator.identify(
        [0.97, 0.0, 0.12, 0.04],
        [owner, partner],
      );

      expect(match.decision, SpeakerDecision.matched);
      expect(match.profile?.name, 'Dana');
    });

    test('scoring is scale-invariant (embedding magnitude is irrelevant)', () {
      final unscaled = discriminator.identify(
        [0.99, 0.06, 0.02, 0.0],
        [owner, partner],
      );
      final scaled = discriminator.identify(
        [6.93, 0.42, 0.14, 0.0], // same direction, 7x magnitude
        [owner, partner],
      );

      expect(scaled.decision, unscaled.decision);
      expect(scaled.profile?.name, unscaled.profile?.name);
      expect(scaled.similarity, closeTo(unscaled.similarity, 1e-9));
    });

    test('a single enrolled profile uses the stricter absolute rule', () {
      final alone = discriminator.identify(
        [0.99, 0.06, 0.02, 0.0],
        [owner],
      );
      expect(alone.decision, SpeakerDecision.matched);

      // Similar-ish but below the single-profile bar (cosine ≈ 0.34):
      // unknown, because with nobody to compare against there is no
      // margin evidence.
      final weak = discriminator.identify(
        [0.3, 0.7, 0.5, 0.4],
        [owner],
      );
      expect(weak.decision, SpeakerDecision.unknown);
    });

    test('no enrolled profiles: unknown, never a crash', () {
      final match = discriminator.identify([1.0, 0.0, 0.0, 0.0], <SpeakerProfile>[]);
      expect(match.decision, SpeakerDecision.unknown);
    });

    test('an empty or mismatched-dimension sample is skipped, not fatal', () {
      final broken = profile('Broken', [
        <double>[],
        [1.0, 0.0], // wrong dimension
        [0.0, 1.0, 0.0, 0.0], // valid
      ]);
      final match = discriminator.identify(
        [0.0, 1.0, 0.0, 0.0],
        [broken],
      );

      expect(match.decision, SpeakerDecision.matched);
      expect(match.profile?.name, 'Broken');
    });
  });
}
