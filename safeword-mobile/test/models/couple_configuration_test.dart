// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/couple_configuration.dart';

void main() {
  group('Pronouns.parse', () {
    test('recognizes the common sets in varied formatting', () {
      expect(Pronouns.parse('she/her'), Pronouns.sheHer);
      expect(Pronouns.parse('He / Him'), Pronouns.heHim);
      expect(Pronouns.parse('THEY/THEM'), Pronouns.theyThem);
      expect(Pronouns.parse('she'), Pronouns.sheHer);
    });

    test('falls back to they/them on empty or unknown input', () {
      expect(Pronouns.parse(null), Pronouns.theyThem);
      expect(Pronouns.parse(''), Pronouns.theyThem);
      expect(Pronouns.parse('ze/zir'), Pronouns.theyThem);
    });

    test('fills tokens including capitalized forms', () {
      final filled = Pronouns.sheHer.fill(
        '{They} brought {their} phone; ask {them}.',
      );
      expect(filled, 'She brought her phone; ask her.');
    });

    test('they/them keeps singular-they wording grammatical', () {
      final filled = Pronouns.theyThem.fill('{They} set {their} status.');
      expect(filled, 'They set their status.');
    });
  });

  group('CoupleConfiguration.of', () {
    test('uses real names when present', () {
      final config = CoupleConfiguration.of(
        userDisplayName: 'Sam',
        partnerDisplayName: 'Alex',
        partnerPronounsRaw: 'she/her',
      );
      expect(config.greetingName, 'Sam');
      expect(config.partnerLabel, 'Alex');
      expect(config.hasPartner, isTrue);
      expect(config.aboutPartner('{They} are here'), 'She are here');
    });

    test('falls back warmly when names are missing', () {
      final config = CoupleConfiguration.of();
      expect(config.greetingName, 'you');
      expect(config.partnerLabel, 'your partner');
      expect(config.hasPartner, isFalse);
      // Unknown partner pronouns stay neutral.
      expect(
        config.aboutPartner('{They} set {their} lane'),
        'They set their lane',
      );
    });

    test('blank strings are treated as missing', () {
      final config = CoupleConfiguration.of(
        userDisplayName: '   ',
        partnerDisplayName: '',
      );
      expect(config.greetingName, 'you');
      expect(config.hasPartner, isFalse);
    });
  });
}
