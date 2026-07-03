// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/domain/logic/five_nines.dart';

void main() {
  group('method table', () {
    test('has the 8 spec methods with exact ids, groups, labels, f', () {
      expect(bcMethods, hasLength(8));

      void check(
        final String id,
        final BcGroup group,
        final String label,
        final int f,
      ) {
        final m = bcMethodById(id);
        expect(m.group, group, reason: '$id group');
        expect(m.label, label, reason: '$id label');
        expect(m.f, f, reason: '$id f');
      }

      check('implant', BcGroup.hormonal, 'Implant', 10);
      check('pill', BcGroup.hormonal, 'Pill / ring / patch', 700);
      check('iudh', BcGroup.iud, 'Hormonal IUD', 20);
      check('iudc', BcGroup.iud, 'Copper IUD', 80);
      check('condom', BcGroup.barrier, 'Condoms', 1300);
      check('ring', BcGroup.fam, 'Smart ring + cycle tracking', 200);
      check('withdrawal', BcGroup.supp, 'Withdrawal', 2000);
      check('spermicide', BcGroup.supp, 'Spermicide', 2800);
    });
  });

  group('toggleBcMethod', () {
    test('tapping a selected method deselects it', () {
      expect(toggleBcMethod(['condom'], 'condom'), isEmpty);
      expect(toggleBcMethod(['implant', 'condom'], 'implant'), ['condom']);
    });

    test('selecting appends newest at the end', () {
      expect(toggleBcMethod([], 'condom'), ['condom']);
      expect(toggleBcMethod(['condom'], 'implant'), ['condom', 'implant']);
    });

    test('two supplemental methods may coexist', () {
      expect(toggleBcMethod(['withdrawal'], 'spermicide'), [
        'withdrawal',
        'spermicide',
      ]);
      // Adding an unrelated layer disturbs neither supp.
      expect(toggleBcMethod(['withdrawal', 'spermicide'], 'condom'), [
        'withdrawal',
        'spermicide',
        'condom',
      ]);
    });

    test('same-group selection replaces the previous one', () {
      expect(toggleBcMethod(['pill'], 'implant'), ['implant']);
      expect(toggleBcMethod(['iudc'], 'iudh'), ['iudh']);
      expect(toggleBcMethod(['condom', 'iudc'], 'iudh'), ['condom', 'iudh']);
    });

    test('iudh removes all hormonal selections', () {
      expect(toggleBcMethod(['implant'], 'iudh'), ['iudh']);
      expect(toggleBcMethod(['pill', 'condom'], 'iudh'), ['condom', 'iudh']);
    });

    test('any hormonal removes iudh', () {
      expect(toggleBcMethod(['iudh'], 'pill'), ['pill']);
      expect(toggleBcMethod(['iudh', 'condom'], 'implant'), [
        'condom',
        'implant',
      ]);
    });

    test('does not mutate the input list', () {
      final input = ['condom'];
      toggleBcMethod(input, 'implant');
      toggleBcMethod(input, 'condom');
      expect(input, ['condom']);
    });
  });

  group('fAnnual', () {
    test('empty selection is the no-method baseline 0.85', () {
      expect(fAnnual([]), 0.85);
    });

    test('single method is f/10,000', () {
      expect(fAnnual(['condom']), closeTo(0.13, 1e-12));
      expect(fAnnual(['implant']), closeTo(0.001, 1e-12));
    });

    test('layers multiply', () {
      expect(fAnnual(['implant', 'condom']), closeTo(1.3e-4, 1e-15));
      expect(
        fAnnual(['implant', 'iudc', 'condom', 'withdrawal']),
        closeTo(0.001 * 0.008 * 0.13 * 0.2, 1e-18),
      );
    });
  });

  group('f12', () {
    test('compounds 12 years of annual risk', () {
      expect(f12(0.13), closeTo(0.8119683177985023, 1e-12));
      expect(f12(0.001), closeTo(0.0119342195057911, 1e-12));
      expect(f12(0.85), closeTo(0.9999999998702537, 1e-12));
    });

    test('annual risk is capped at 0.9999', () {
      expect(f12(1.5), f12(0.9999));
    });

    test('zero annual risk means zero 12-year risk', () {
      expect(f12(0), 0);
    });
  });

  group('bcPer10k', () {
    test('formats rounded failures per 10,000 with locale grouping', () {
      expect(bcPer10k(f12(0.85)), '10,000');
      expect(bcPer10k(f12(0.13)), '8,120');
      expect(bcPer10k(f12(0.001)), '119');
    });

    test("below one failure shows '<1'", () {
      expect(bcPer10k(f12(0.000008)), '<1'); // implant + copper IUD
      expect(bcPer10k(0.000099), '<1');
      expect(bcPer10k(0.0001), '1'); // exactly one per 10k
    });
  });

  group('bcNines', () {
    test('counts leading nines of reliability', () {
      expect(bcNines(f12(0.13)), 0); // condoms only
      expect(bcNines(f12(0.001)), 1); // implant
      expect(bcNines(f12(1.3e-4)), 2); // implant + condoms
      expect(bcNines(f12(0.000008)), 4); // implant + copper IUD
    });

    test('crosses to five nines with four independent layers', () {
      final annual = fAnnual(['implant', 'iudc', 'condom', 'withdrawal']);
      expect(bcNines(f12(annual)), 5);
    });

    test('zero failure probability pegs at 7', () {
      expect(bcNines(0), 7);
    });

    test('never negative even at near-certain failure', () {
      expect(bcNines(f12(0.85)), 0);
      expect(bcNines(0.999), 0);
    });
  });

  group('bcReliability', () {
    test('decimal places follow clamp(nines+1, 2, 5)', () {
      expect(bcReliability(f12(0.85)), '0.00%'); // 0 nines → 2 dp
      expect(bcReliability(f12(0.13)), '18.80%'); // 0 nines → 2 dp
      expect(bcReliability(f12(0.001)), '98.81%'); // 1 nine → 2 dp
      expect(bcReliability(f12(1.3e-4)), '99.844%'); // 2 nines → 3 dp
      expect(bcReliability(f12(0.000008)), '99.99040%'); // 4 nines → 5 dp
      expect(
        bcReliability(
          f12(fAnnual(['implant', 'iudc', 'condom', 'withdrawal'])),
        ),
        '99.99975%', // 5 nines → clamped to 5 dp
      );
    });
  });

  group('bcNinesLabel', () {
    test('labels each rung, starring at five', () {
      expect(bcNinesLabel(0), 'No nines yet');
      expect(bcNinesLabel(1), 'One nine');
      expect(bcNinesLabel(2), 'Two nines');
      expect(bcNinesLabel(3), 'Three nines');
      expect(bcNinesLabel(4), 'Four nines');
      expect(bcNinesLabel(5), 'Five nines ★');
      expect(bcNinesLabel(7), 'Five nines ★');
    });
  });

  group('meter', () {
    test('fraction is min(nines,5)/5', () {
      expect(bcMeterFraction(0), 0);
      expect(bcMeterFraction(2), closeTo(0.4, 1e-12));
      expect(bcMeterFraction(5), 1);
      expect(bcMeterFraction(7), 1);
    });

    test('colors switch at five nines', () {
      expect(bcNinesColor(4), 0xFFAFC8B2);
      expect(bcNinesColor(5), 0xFF8FBE97);
      expect(bcMeterColor(4), 0xFF8FBE97);
      expect(bcMeterColor(5), 0xFF55875D);
    });
  });

  group('bcVerdict', () {
    test('no layers verdict, verbatim', () {
      expect(
        bcVerdict([]),
        'No layers yet. With no method, typical couples see ~8,500 '
        'pregnancies per 10,000 in a year.',
      );
    });

    test('five nines verdict, verbatim', () {
      expect(
        bcVerdict(['implant', 'iudc', 'condom', 'withdrawal']),
        'Five nines of care — fewer than 1 surprise per 10,000 couples over '
        '12 years.',
      );
    });

    test('in-between verdict, verbatim', () {
      expect(
        bcVerdict(['condom']),
        'Layers multiply. Add another independent layer to climb toward '
        'five nines.',
      );
      expect(
        bcVerdict(['implant', 'iudc']), // four nines — still not five
        'Layers multiply. Add another independent layer to climb toward '
        'five nines.',
      );
    });
  });

  group('bcSaveSummary', () {
    test('ttc summary, verbatim', () {
      expect(
        bcSaveSummary(BcMode.ttc, []),
        'Trying to conceive — cycle care instead of prevention',
      );
    });

    test('na summary, verbatim', () {
      expect(bcSaveSummary(BcMode.na, []), "Doesn't apply to us");
    });

    test('prevent with nothing selected is not done (null)', () {
      expect(bcSaveSummary(BcMode.prevent, []), isNull);
    });

    test('prevent joins labels with the together percentage', () {
      expect(
        bcSaveSummary(BcMode.prevent, ['implant', 'condom']),
        'Implant + Condoms · 99.84% together',
      );
      expect(
        bcSaveSummary(BcMode.prevent, ['condom']),
        'Condoms · 18.80% together',
      );
    });

    test('prevent at five nines uses the star form', () {
      expect(
        bcSaveSummary(BcMode.prevent, [
          'implant',
          'iudc',
          'condom',
          'withdrawal',
        ]),
        'Implant + Copper IUD + Condoms + Withdrawal · five nines ★',
      );
    });
  });

  group('pregRisk', () {
    test('true only for female/male pairs in either order', () {
      expect(pregRisk('female', 'male'), isTrue);
      expect(pregRisk('male', 'female'), isTrue);
      expect(pregRisk('female', 'female'), isFalse);
      expect(pregRisk('male', 'male'), isFalse);
      expect(pregRisk(null, 'male'), isFalse);
      expect(pregRisk('female', null), isFalse);
      expect(pregRisk(null, null), isFalse);
      expect(pregRisk('intersex', 'male'), isFalse);
    });
  });
}
