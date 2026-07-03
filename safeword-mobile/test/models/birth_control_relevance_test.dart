// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/birth_control_relevance.dart';

void main() {
  group('inferredNotAConcern', () {
    test('same binary gender infers not a concern', () {
      expect(
        BirthControlRelevance.inferredNotAConcern(
          userGender: 'FEMALE',
          partnerGender: 'female',
        ),
        isTrue,
      );
      expect(
        BirthControlRelevance.inferredNotAConcern(
          userGender: 'MALE',
          partnerGender: 'MALE',
        ),
        isTrue,
      );
    });

    test('differing genders infer it IS a concern (stays in play)', () {
      expect(
        BirthControlRelevance.inferredNotAConcern(
          userGender: 'MALE',
          partnerGender: 'FEMALE',
        ),
        isFalse,
      );
    });

    test('unknown or non-binary defaults to a concern', () {
      expect(BirthControlRelevance.inferredNotAConcern(), isFalse);
      expect(
        BirthControlRelevance.inferredNotAConcern(userGender: 'FEMALE'),
        isFalse,
      );
      expect(
        BirthControlRelevance.inferredNotAConcern(
          userGender: 'NON_BINARY',
          partnerGender: 'NON_BINARY',
        ),
        isFalse,
      );
    });
  });

  group('notAConcern with override', () {
    test('a stored override wins over the inference, either way', () {
      // Inference would say "not a concern" (both female) — override flips.
      expect(
        BirthControlRelevance.notAConcern(
          topicConfigData: {BirthControlRelevance.overrideKey: false},
          userGender: 'FEMALE',
          partnerGender: 'FEMALE',
        ),
        isFalse,
      );
      // Inference would say "a concern" (differing) — override flips.
      expect(
        BirthControlRelevance.notAConcern(
          topicConfigData: {BirthControlRelevance.overrideKey: true},
          userGender: 'MALE',
          partnerGender: 'FEMALE',
        ),
        isTrue,
      );
    });

    test('no override falls back to the inference', () {
      expect(
        BirthControlRelevance.notAConcern(
          topicConfigData: const {},
          userGender: 'MALE',
          partnerGender: 'MALE',
        ),
        isTrue,
      );
    });
  });

  group('scoreWithAutoComplete', () {
    test('credits the contribution when auto-completing an unconfigured '
        'topic', () {
      expect(
        BirthControlRelevance.scoreWithAutoComplete(
          configuredScore: 100,
          topicContribution: 20,
          notAConcern: true,
          alreadyConfigured: false,
        ),
        120,
      );
    });

    test('does not double-credit an already-configured topic', () {
      expect(
        BirthControlRelevance.scoreWithAutoComplete(
          configuredScore: 120,
          topicContribution: 20,
          notAConcern: true,
          alreadyConfigured: true,
        ),
        120,
      );
    });

    test('leaves the score untouched when the topic is a concern', () {
      expect(
        BirthControlRelevance.scoreWithAutoComplete(
          configuredScore: 100,
          topicContribution: 20,
          notAConcern: false,
          alreadyConfigured: false,
        ),
        100,
      );
    });
  });
}
