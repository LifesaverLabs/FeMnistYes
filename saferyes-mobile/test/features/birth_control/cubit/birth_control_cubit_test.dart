// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_state.dart';
import 'package:saferyes/features/birth_control/cubit/five_nines.dart';

void main() {
  group('Five Nines math (spec 07 §4.4, exact)', () {
    test('no layers: annual failure probability 0.85 → ~10,000 per 10k, no '
        'nines', () {
      final n = FiveNines.fromSelection(const []);
      expect(n.hasSelection, isFalse);
      expect(n.annualFailureProbability, 0.85);
      expect(n.per10kText, '10,000');
      expect(n.nines, 0);
      expect(n.meterFraction, 0);
    });

    test('condoms alone: 87% reliable per year → 8,120 per 10k over 12y', () {
      final n = FiveNines.fromSelection(const ['condom']);
      expect(n.annualFailureProbability, closeTo(0.13, 1e-12));
      expect(n.per10kText, '8,120');
      expect(n.nines, 0);
      expect(n.reliability, '18.80%');
    });

    test('hormonal IUD + condoms → two nines', () {
      final n = FiveNines.fromSelection(const ['iudh', 'condom']);
      expect(n.nines, 2);
      expect(n.reliability, '99.688%');
      expect(n.togetherPercent, '99.69');
      expect(n.meterFraction, closeTo(0.4, 1e-12));
    });

    test('four independent layers reach five nines', () {
      final n = FiveNines.fromSelection(const [
        'implant',
        'iudc',
        'withdrawal',
        'spermicide',
      ]);
      expect(n.nines, 5);
      expect(n.per10kText, '<1');
      expect(n.meterFraction, 1);
    });

    test('reliability digit count clamps between 2 and 5', () {
      // nines = 0 → 2 digits.
      expect(FiveNines.fromSelection(const ['condom']).reliability, '18.80%');
      // nines = 5 → 5 digits.
      final five = FiveNines.fromSelection(const [
        'implant',
        'iudc',
        'withdrawal',
        'spermicide',
      ]);
      expect(five.reliability, endsWith('%'));
      final digits = five.reliability.split('.')[1].replaceAll('%', '').length;
      expect(digits, 5);
    });
  });

  group('selection rules', () {
    blocTest<BirthControlCubit, BirthControlState>(
      'tapping a selected method deselects it',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..methodTap('condom')
        ..methodTap('condom'),
      verify: (final cubit) => expect(cubit.state.selectedIds, isEmpty),
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'non-supp groups are radio-style: pill replaces implant',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..methodTap('implant')
        ..methodTap('pill'),
      verify: (final cubit) => expect(cubit.state.selectedIds, ['pill']),
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'selecting the hormonal IUD removes all hormonal selections',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..methodTap('pill')
        ..methodTap('iudh'),
      verify: (final cubit) => expect(cubit.state.selectedIds, ['iudh']),
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'selecting a hormonal method removes the hormonal IUD',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..methodTap('iudh')
        ..methodTap('implant'),
      verify: (final cubit) => expect(cubit.state.selectedIds, ['implant']),
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'copper IUD may coexist with a hormonal method',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..methodTap('implant')
        ..methodTap('iudc'),
      verify: (final cubit) =>
          expect(cubit.state.selectedIds, ['implant', 'iudc']),
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'two supplemental methods may coexist',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..methodTap('withdrawal')
        ..methodTap('spermicide'),
      verify: (final cubit) =>
          expect(cubit.state.selectedIds, ['withdrawal', 'spermicide']),
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'supp reselect preserves insertion order (oldest-first, which the '
      'third-layer eviction rule keys on)',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..methodTap('withdrawal')
        ..methodTap('spermicide')
        ..methodTap('withdrawal') // deselect → spermicide is now oldest
        ..methodTap('withdrawal'),
      verify: (final cubit) =>
          expect(cubit.state.selectedIds, ['spermicide', 'withdrawal']),
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'supp methods stack with other groups instead of replacing them',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..methodTap('condom')
        ..methodTap('withdrawal')
        ..methodTap('spermicide'),
      verify: (final cubit) => expect(cubit.state.selectedIds, [
        'condom',
        'withdrawal',
        'spermicide',
      ]),
    );
  });

  group('mode and sex-aware auto', () {
    blocTest<BirthControlCubit, BirthControlState>(
      'mode chips set the mode',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit.modeTap(BirthControlMode.tryingToConceive),
      verify: (final cubit) =>
          expect(cubit.state.mode, BirthControlMode.tryingToConceive),
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'same-sex pairing auto-switches mode to na and flags auto',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit.setPartnerSex(Sex.female),
      verify: (final cubit) {
        expect(cubit.state.mode, BirthControlMode.notApplicable);
        expect(cubit.state.auto, isTrue);
        expect(cubit.state.autoRow, isTrue);
        expect(cubit.state.notDone, isFalse);
      },
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'switching back to a different-sex pairing restores prevent',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..setPartnerSex(Sex.female)
        ..setMySex(Sex.male),
      verify: (final cubit) {
        expect(cubit.state.mode, BirthControlMode.prevent);
        expect(cubit.state.auto, isFalse);
        expect(cubit.state.notDone, isTrue);
      },
    );

    test('pregnancyRisk truth table', () {
      expect(pregnancyRisk(Sex.female, Sex.male), isTrue);
      expect(pregnancyRisk(Sex.male, Sex.female), isTrue);
      expect(pregnancyRisk(Sex.female, Sex.female), isFalse);
      expect(pregnancyRisk(Sex.male, Sex.male), isFalse);
    });
  });

  group('save() branches (spec 07 §4.4, verbatim)', () {
    blocTest<BirthControlCubit, BirthControlState>(
      'ttc saves the cycle-care summary',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..modeTap(BirthControlMode.tryingToConceive)
        ..save(),
      verify: (final cubit) {
        expect(cubit.state.detailOpen, isFalse);
        expect(cubit.state.done, isTrue);
        expect(
          cubit.state.summary,
          'Trying to conceive — cycle care instead of prevention',
        );
      },
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'na saves the doesn’t-apply summary',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..modeTap(BirthControlMode.notApplicable)
        ..save(),
      verify: (final cubit) {
        expect(cubit.state.done, isTrue);
        expect(cubit.state.summary, "Doesn't apply to us");
      },
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'prevent with selections joins labels in table order with the '
      'together percentage',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..methodTap('condom')
        ..methodTap('iudh')
        ..save(),
      verify: (final cubit) {
        expect(cubit.state.done, isTrue);
        expect(cubit.state.summary, 'Hormonal IUD + Condoms · 99.69% together');
      },
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'prevent at five nines saves the starred summary',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..methodTap('implant')
        ..methodTap('iudc')
        ..methodTap('withdrawal')
        ..methodTap('spermicide')
        ..save(),
      verify: (final cubit) => expect(
        cubit.state.summary,
        'Implant + Copper IUD + Withdrawal + Spermicide · five nines ★',
      ),
    );

    blocTest<BirthControlCubit, BirthControlState>(
      'prevent with nothing selected just closes — not done',
      build: BirthControlCubit.new,
      act: (final cubit) => cubit
        ..open()
        ..save(),
      verify: (final cubit) {
        expect(cubit.state.detailOpen, isFalse);
        expect(cubit.state.done, isFalse);
        expect(cubit.state.summary, '');
      },
    );

    test('save gate: enabled when mode ≠ prevent OR ≥1 method selected', () {
      expect(const BirthControlState().saveEnabled, isFalse);
      expect(
        const BirthControlState(
          mode: BirthControlMode.tryingToConceive,
        ).saveEnabled,
        isTrue,
      );
      expect(
        const BirthControlState(selectedIds: ['condom']).saveEnabled,
        isTrue,
      );
    });
  });

  group('per-method accident rate (shown on every method chip)', () {
    test('formats annualFailuresPer10k as "N per 10k / yr" with grouping', () {
      expect(methodById('implant').rateText, '10 per 10k / yr');
      expect(methodById('condom').rateText, '1,300 per 10k / yr');
      expect(methodById('spermicide').rateText, '2,800 per 10k / yr');
    });

    test('every method exposes its own accident rate', () {
      for (final BirthControlMethod m in methods) {
        expect(m.rateText, endsWith(' per 10k / yr'));
        expect(m.rateText, startsWith(_grouped(m.annualFailuresPer10k)));
      }
    });
  });
}

/// Mirrors the display grouping so the test is independent of the widget.
String _grouped(final int value) {
  final String s = value.toString();
  final StringBuffer out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      out.write(',');
    }
    out.write(s[i]);
  }
  return out.toString();
}
