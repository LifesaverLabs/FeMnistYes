// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/division_disclosure.dart';
import 'package:safeword/models/experience_preferences.dart';

void main() {
  group('DivisionDisclosure', () {
    test('matching divisions celebrate and stay at that level', () {
      const disclosure = DivisionDisclosure(
        mine: ExperienceDivision.liberal,
        theirs: ExperienceDivision.liberal,
        partnerName: 'Alex',
      );
      expect(disclosure.matches, isTrue);
      expect(disclosure.effective, ExperienceDivision.liberal);
      expect(disclosure.headline, 'You two match!');
      expect(disclosure.body, contains('Open Waters'));
    });

    test('differing divisions resolve to the cozier one and name both', () {
      const disclosure = DivisionDisclosure(
        mine: ExperienceDivision.liberal,
        theirs: ExperienceDivision.centripetal,
        partnerName: 'Alex',
      );
      expect(disclosure.matches, isFalse);
      expect(disclosure.effective, ExperienceDivision.centripetal);
      expect(disclosure.body, contains('Alex: Safe Harbor'));
      expect(disclosure.body, contains('You: Open Waters'));
      expect(disclosure.body, contains('Together: Safe Harbor'));
    });

    test('the effective division is always the most conservative', () {
      for (final mine in ExperienceDivision.values) {
        for (final theirs in ExperienceDivision.values) {
          final disclosure = DivisionDisclosure(
            mine: mine,
            theirs: theirs,
            partnerName: 'X',
          );
          expect(
            disclosure.effective,
            ExperienceDivision.mostConservative(mine, theirs),
          );
        }
      }
    });

    test('a blank partner name falls back gracefully', () {
      const disclosure = DivisionDisclosure(
        mine: ExperienceDivision.libertine,
        theirs: ExperienceDivision.conservative,
        partnerName: '',
      );
      expect(disclosure.body, startsWith('Your partner: Conservative'));
    });
  });
}
