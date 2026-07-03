// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/domain/logic/legality.dart';

void main() {
  group('LEGAL table', () {
    test('has exactly the 24 spec states', () {
      expect(LEGAL, hasLength(24));
      expect(
        LEGAL.keys,
        containsAll(<String>[
          'AL', 'AK', 'AZ', 'CA', 'CO', 'CT', 'DC', 'FL', 'GA', 'HI', 'IL',
          'MA', 'MI', 'NV', 'NJ', 'NM', 'NY', 'NC', 'OH', 'OR', 'PA', 'TX',
          'VA', 'WA', //
        ]),
      );
    });

    test('spot-checks aoc/gap/floor against the spec', () {
      void check(
        final String code,
        final int aoc,
        final int gap,
        final int floor,
      ) {
        final law = LEGAL[code]!;
        expect(law.aoc, aoc, reason: '$code aoc');
        expect(law.gap, gap, reason: '$code gap');
        expect(law.floor, floor, reason: '$code floor');
      }

      check('AL', 16, 2, 12);
      check('AK', 16, 3, 13);
      check('AZ', 18, 2, 15);
      check('CA', 18, 3, 14);
      check('CO', 17, 4, 15);
      check('CT', 16, 3, 13);
      check('DC', 16, 4, 13);
      check('FL', 18, 2, 16);
      check('GA', 16, 3, 14);
      check('HI', 16, 5, 14);
      check('IL', 17, 5, 13);
      check('MA', 16, 3, 13);
      check('MI', 16, 3, 13);
      check('NV', 16, 2, 14);
      check('NJ', 16, 4, 13);
      check('NM', 17, 4, 13);
      check('NY', 17, 4, 13);
      check('NC', 16, 4, 13);
      check('OH', 16, 3, 13);
      check('OR', 18, 3, 15);
      check('PA', 16, 4, 13);
      check('TX', 17, 3, 14);
      check('VA', 18, 3, 15);
      check('WA', 16, 2, 14);
    });

    test('DEFAULT_LAW is 16/4/13', () {
      expect(DEFAULT_LAW.aoc, 16);
      expect(DEFAULT_LAW.gap, 4);
      expect(DEFAULT_LAW.floor, 13);
    });

    test('lawFor falls back to DEFAULT_LAW for unknown or unset state', () {
      expect(lawFor('ZZ'), same(DEFAULT_LAW));
      expect(lawFor(null), same(DEFAULT_LAW));
      expect(lawFor(''), same(DEFAULT_LAW));
      expect(lawFor('CA'), same(LEGAL['CA']));
    });
  });

  group('STATE_NAMES', () {
    test('covers every LEGAL state with full names', () {
      expect(STATE_NAMES.keys.toSet(), LEGAL.keys.toSet());
      expect(STATE_NAMES['CA'], 'California');
      expect(STATE_NAMES['NC'], 'North Carolina');
      expect(STATE_NAMES['NM'], 'New Mexico');
    });

    test('DC maps to Washington, D.C.', () {
      expect(STATE_NAMES['DC'], 'Washington, D.C.');
    });
  });

  group('ageFromDob', () {
    final now = DateTime(2026, 7, 3);

    test('birthday today gives an exact whole age', () {
      expect(ageFromDob('2008-07-03', now: now), 18.0);
    });

    test('day before the 18th birthday is 17 + 364/365', () {
      expect(ageFromDob('2008-07-04', now: now), closeTo(17 + 364 / 365, 1e-9));
    });

    test('day after the birthday adds 1/365', () {
      expect(ageFromDob('2008-07-02', now: now), closeTo(18 + 1 / 365, 1e-9));
    });

    test('leap-day DOB (Feb 29) resolves to a Mar 1 birthday', () {
      // 2026 is not a leap year: last birthday normalizes to Mar 1, 2026 →
      // 124 days before Jul 3.
      expect(ageFromDob('2012-02-29', now: now), closeTo(14 + 124 / 365, 1e-9));
    });

    test('mid-year fractional age', () {
      // Jan 1 → Jul 3 is 183 days.
      expect(ageFromDob('2000-01-01', now: now), closeTo(26 + 183 / 365, 1e-9));
    });

    test('returns null on bad input', () {
      expect(ageFromDob(null, now: now), isNull);
      expect(ageFromDob('', now: now), isNull);
      expect(ageFromDob('garbage', now: now), isNull);
      expect(ageFromDob('13/13/2020', now: now), isNull);
    });
  });

  group('fmtAge', () {
    test('formats to one decimal', () {
      expect(fmtAge(14), '14.0');
      expect(fmtAge(16.34), '16.3');
      expect(fmtAge(17.96), '18.0');
      expect(fmtAge(17 + 364 / 365), '18.0');
    });
  });

  group('pairLegal', () {
    test('null when either age is unknown', () {
      expect(pairLegal(null, 20), isNull);
      expect(pairLegal(20, null), isNull);
      expect(pairLegal(null, null), isNull);
    });

    test('true when both at or above the age of consent', () {
      expect(pairLegal(16, 16), isTrue);
      expect(pairLegal(16, 99, law: LEGAL['AL']!), isTrue);
      expect(pairLegal(18, 18, law: LEGAL['CA']!), isTrue);
    });

    test('close-in-age exemption below the aoc', () {
      // Default law: gap 4, floor 13.
      expect(pairLegal(15, 16), isTrue);
      expect(pairLegal(15, 19), isTrue); // gap exactly 4
      expect(pairLegal(15, 19.1), isFalse); // gap exceeded
      expect(pairLegal(13, 17), isTrue); // floor + gap both exact
      expect(pairLegal(12.9, 13), isFalse); // below the floor
    });

    test('CA (18/3/14) boundaries', () {
      final ca = LEGAL['CA']!;
      expect(pairLegal(16, 19, law: ca), isTrue); // gap exactly 3
      expect(pairLegal(16, 20, law: ca), isFalse); // gap 4 > 3
      expect(pairLegal(13.9, 14, law: ca), isFalse); // under floor 14
      expect(pairLegal(14, 14, law: ca), isTrue); // at floor
      expect(pairLegal(17.9, 18, law: ca), isTrue); // via close-in-age
    });
  });

  group('legalRange', () {
    test('null when own age is unknown', () {
      expect(legalRange(null), isNull);
    });

    test('16 in CA: 14–19', () {
      expect(legalRange(16, law: LEGAL['CA']!), (min: 14, max: 19));
    });

    test('adult in CA: 18 and up', () {
      expect(legalRange(25, law: LEGAL['CA']!), (min: 18, max: 99));
    });

    test('16 under the default law reaches everyone 13+', () {
      expect(legalRange(16), (min: 13, max: 99));
    });

    test('17 in FL (18/2/16): 16–19 via close-in-age', () {
      expect(legalRange(17, law: LEGAL['FL']!), (min: 16, max: 19));
    });

    test('under the floor there is no legal partner age', () {
      expect(legalRange(12.5), isNull);
    });
  });

  group('legalRangeText', () {
    test('en-dash range and open-ended forms', () {
      expect(legalRangeText((min: 14, max: 19)), '14–19');
      expect(legalRangeText((min: 18, max: 99)), '18 and older');
      expect(legalRangeText(null), '');
    });
  });

  group('minor flags', () {
    test('myTooYoung is a hard under-14 minimum', () {
      expect(myTooYoung(null), isFalse);
      expect(myTooYoung(13.99), isTrue);
      expect(myTooYoung(14), isFalse);
      expect(myTooYoung(20), isFalse);
    });

    test('myIsMinor is 14 ≤ age < 18', () {
      expect(myIsMinor(null), isFalse);
      expect(myIsMinor(13.99), isFalse);
      expect(myIsMinor(14), isTrue);
      expect(myIsMinor(17.999), isTrue);
      expect(myIsMinor(18), isFalse);
    });
  });
}
