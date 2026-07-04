// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/domain/logic/five_nines.dart';

void main() {
  group('method table', () {
    test('has the 8 spec methods with exact ids, groups, labels, failures', () {
      expect(methods, hasLength(8));

      void check(
        final String id,
        final BirthControlGroup group,
        final String label,
        final int annualFailuresPer10k,
      ) {
        final method = methodById(id);
        expect(method.group, group, reason: '$id group');
        expect(method.label, label, reason: '$id label');
        expect(
          method.annualFailuresPer10k,
          annualFailuresPer10k,
          reason: '$id annualFailuresPer10k',
        );
      }

      check('implant', BirthControlGroup.hormonal, 'Implant', 10);
      check('pill', BirthControlGroup.hormonal, 'Pill / ring / patch', 700);
      check('iudh', BirthControlGroup.iud, 'Hormonal IUD', 20);
      check('iudc', BirthControlGroup.iud, 'Copper IUD', 80);
      check('condom', BirthControlGroup.barrier, 'Condoms', 1300);
      check(
        'ring',
        BirthControlGroup.fertilityAwareness,
        'Smart ring + cycle tracking',
        200,
      );
      check('withdrawal', BirthControlGroup.supplemental, 'Withdrawal', 2000);
      check('spermicide', BirthControlGroup.supplemental, 'Spermicide', 2800);
    });
  });

  group('toggleMethod', () {
    test('tapping a selected method deselects it', () {
      expect(toggleMethod(['condom'], 'condom'), isEmpty);
      expect(toggleMethod(['implant', 'condom'], 'implant'), ['condom']);
    });

    test('selecting appends newest at the end', () {
      expect(toggleMethod([], 'condom'), ['condom']);
      expect(toggleMethod(['condom'], 'implant'), ['condom', 'implant']);
    });

    test('two supplemental methods may coexist', () {
      expect(toggleMethod(['withdrawal'], 'spermicide'), [
        'withdrawal',
        'spermicide',
      ]);
      // Adding an unrelated layer disturbs neither supplemental method.
      expect(toggleMethod(['withdrawal', 'spermicide'], 'condom'), [
        'withdrawal',
        'spermicide',
        'condom',
      ]);
    });

    test('same-group selection replaces the previous one', () {
      expect(toggleMethod(['pill'], 'implant'), ['implant']);
      expect(toggleMethod(['iudc'], 'iudh'), ['iudh']);
      expect(toggleMethod(['condom', 'iudc'], 'iudh'), ['condom', 'iudh']);
    });

    test('iudh removes all hormonal selections', () {
      expect(toggleMethod(['implant'], 'iudh'), ['iudh']);
      expect(toggleMethod(['pill', 'condom'], 'iudh'), ['condom', 'iudh']);
    });

    test('any hormonal removes iudh', () {
      expect(toggleMethod(['iudh'], 'pill'), ['pill']);
      expect(toggleMethod(['iudh', 'condom'], 'implant'), [
        'condom',
        'implant',
      ]);
    });

    test('does not mutate the input list', () {
      final input = ['condom'];
      toggleMethod(input, 'implant');
      toggleMethod(input, 'condom');
      expect(input, ['condom']);
    });
  });

  group('annualFailureProbability', () {
    test('empty selection is the no-method baseline 0.85', () {
      expect(annualFailureProbability([]), 0.85);
    });

    test('single method is annualFailuresPer10k / 10,000', () {
      expect(annualFailureProbability(['condom']), closeTo(0.13, 1e-12));
      expect(annualFailureProbability(['implant']), closeTo(0.001, 1e-12));
    });

    test('layers multiply', () {
      expect(
        annualFailureProbability(['implant', 'condom']),
        closeTo(1.3e-4, 1e-15),
      );
      expect(
        annualFailureProbability(['implant', 'iudc', 'condom', 'withdrawal']),
        closeTo(0.001 * 0.008 * 0.13 * 0.2, 1e-18),
      );
    });
  });

  group('twelveYearFailureProbability', () {
    test('compounds 12 years of annual risk', () {
      expect(
        twelveYearFailureProbability(0.13),
        closeTo(0.8119683177985023, 1e-12),
      );
      expect(
        twelveYearFailureProbability(0.001),
        closeTo(0.0119342195057911, 1e-12),
      );
      expect(
        twelveYearFailureProbability(0.85),
        closeTo(0.9999999998702537, 1e-12),
      );
    });

    test('annual risk is capped at 0.9999', () {
      expect(
        twelveYearFailureProbability(1.5),
        twelveYearFailureProbability(0.9999),
      );
    });

    test('zero annual risk means zero 12-year risk', () {
      expect(twelveYearFailureProbability(0), 0);
    });
  });

  group('per10kText', () {
    test('formats rounded failures per 10,000 with locale grouping', () {
      expect(per10kText(twelveYearFailureProbability(0.85)), '10,000');
      expect(per10kText(twelveYearFailureProbability(0.13)), '8,120');
      expect(per10kText(twelveYearFailureProbability(0.001)), '119');
    });

    test("below one failure shows '<1'", () {
      expect(
        per10kText(twelveYearFailureProbability(0.000008)),
        '<1',
      ); // implant + copper IUD
      expect(per10kText(0.000099), '<1');
      expect(per10kText(0.0001), '1'); // exactly one per 10k
    });
  });

  group('nines', () {
    test('counts leading nines of reliability', () {
      expect(nines(twelveYearFailureProbability(0.13)), 0); // condoms only
      expect(nines(twelveYearFailureProbability(0.001)), 1); // implant
      expect(
        nines(twelveYearFailureProbability(1.3e-4)),
        2,
      ); // implant + condoms
      expect(
        nines(twelveYearFailureProbability(0.000008)),
        4,
      ); // implant + copper IUD
    });

    test('crosses to five nines with four independent layers', () {
      final annual = annualFailureProbability([
        'implant',
        'iudc',
        'condom',
        'withdrawal',
      ]);
      expect(nines(twelveYearFailureProbability(annual)), 5);
    });

    test('zero failure probability pegs at 7', () {
      expect(nines(0), 7);
    });

    test('never negative even at near-certain failure', () {
      expect(nines(twelveYearFailureProbability(0.85)), 0);
      expect(nines(0.999), 0);
    });
  });

  group('reliability', () {
    test('decimal places follow clamp(nines+1, 2, 5)', () {
      expect(
        reliability(twelveYearFailureProbability(0.85)),
        '0.00%',
      ); // 0 nines → 2 dp
      expect(
        reliability(twelveYearFailureProbability(0.13)),
        '18.80%',
      ); // 0 nines → 2 dp
      expect(
        reliability(twelveYearFailureProbability(0.001)),
        '98.81%',
      ); // 1 nine → 2 dp
      expect(
        reliability(twelveYearFailureProbability(1.3e-4)),
        '99.844%',
      ); // 2 nines → 3 dp
      expect(
        reliability(twelveYearFailureProbability(0.000008)),
        '99.99040%',
      ); // 4 nines → 5 dp
      expect(
        reliability(
          twelveYearFailureProbability(
            annualFailureProbability([
              'implant',
              'iudc',
              'condom',
              'withdrawal',
            ]),
          ),
        ),
        '99.99975%', // 5 nines → clamped to 5 dp
      );
    });
  });

  group('ninesLabel', () {
    test('labels each rung, starring at five', () {
      expect(ninesLabel(0), 'No nines yet');
      expect(ninesLabel(1), 'One nine');
      expect(ninesLabel(2), 'Two nines');
      expect(ninesLabel(3), 'Three nines');
      expect(ninesLabel(4), 'Four nines');
      expect(ninesLabel(5), 'Five nines ★');
      expect(ninesLabel(7), 'Five nines ★');
    });
  });

  group('meter', () {
    test('fraction is min(nines,5)/5', () {
      expect(meterFraction(0), 0);
      expect(meterFraction(2), closeTo(0.4, 1e-12));
      expect(meterFraction(5), 1);
      expect(meterFraction(7), 1);
    });

    test('colors switch at five nines', () {
      expect(ninesColor(4), 0xFFAFC8B2);
      expect(ninesColor(5), 0xFF8FBE97);
      expect(meterColor(4), 0xFF8FBE97);
      expect(meterColor(5), 0xFF55875D);
    });
  });

  group('verdict', () {
    test('no layers verdict, verbatim', () {
      expect(
        verdict([]),
        'No layers yet. With no method, typical couples see ~8,500 '
        'pregnancies per 10,000 in a year.',
      );
    });

    test('five nines verdict, verbatim', () {
      expect(
        verdict(['implant', 'iudc', 'condom', 'withdrawal']),
        'Five nines of care — fewer than 1 surprise per 10,000 couples over '
        '12 years.',
      );
    });

    test('in-between verdict, verbatim', () {
      expect(
        verdict(['condom']),
        'Layers multiply. Add another independent layer to climb toward '
        'five nines.',
      );
      expect(
        verdict(['implant', 'iudc']), // four nines — still not five
        'Layers multiply. Add another independent layer to climb toward '
        'five nines.',
      );
    });
  });

  group('saveSummary', () {
    test('trying-to-conceive summary, verbatim', () {
      expect(
        saveSummary(BirthControlMode.tryingToConceive, []),
        'Trying to conceive — cycle care instead of prevention',
      );
    });

    test('not-applicable summary, verbatim', () {
      expect(
        saveSummary(BirthControlMode.notApplicable, []),
        "Doesn't apply to us",
      );
    });

    test('prevent with nothing selected is not done (null)', () {
      expect(saveSummary(BirthControlMode.prevent, []), isNull);
    });

    test('prevent joins labels with the together percentage', () {
      expect(
        saveSummary(BirthControlMode.prevent, ['implant', 'condom']),
        'Implant + Condoms · 99.84% together',
      );
      expect(
        saveSummary(BirthControlMode.prevent, ['condom']),
        'Condoms · 18.80% together',
      );
    });

    test('prevent at five nines uses the star form', () {
      expect(
        saveSummary(BirthControlMode.prevent, [
          'implant',
          'iudc',
          'condom',
          'withdrawal',
        ]),
        'Implant + Copper IUD + Condoms + Withdrawal · five nines ★',
      );
    });
  });

  group('pregnancyRisk', () {
    test('true only for female/male pairs in either order', () {
      expect(pregnancyRisk('female', 'male'), isTrue);
      expect(pregnancyRisk('male', 'female'), isTrue);
      expect(pregnancyRisk('female', 'female'), isFalse);
      expect(pregnancyRisk('male', 'male'), isFalse);
      expect(pregnancyRisk(null, 'male'), isFalse);
      expect(pregnancyRisk('female', null), isFalse);
      expect(pregnancyRisk(null, null), isFalse);
      expect(pregnancyRisk('intersex', 'male'), isFalse);
    });
  });
}
