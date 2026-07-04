// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Five-nines birth-control math (spec 07 §4.4, spec 03 §3.8).
///
/// NOTE: this is the minimal local stand-in for
/// `package:saferyes/domain/logic/five_nines.dart`, which does not exist yet.
/// When the domain owner lands that file this should be swapped to import it.
library;

import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Profile sex. Pregnancy risk is decided by the SEXES of the two profiles
/// in the pairing, not orientation (spec 03 §3.8).
enum Sex { female, male }

/// True iff the pair is (female, male) or (male, female).
bool pregnancyRisk(final Sex firstSex, final Sex secondSex) =>
    (firstSex == Sex.female && secondSex == Sex.male) ||
    (firstSex == Sex.male && secondSex == Sex.female);

/// Method groups (spec 07 §4.4).
enum BirthControlGroup {
  hormonal,
  iud,
  barrier,
  fertilityAwareness,
  supplemental,
}

/// One contraception method: `annualFailuresPer10k` = annual failures per
/// 10,000 couples.
class BirthControlMethod extends Equatable {
  const BirthControlMethod({
    required this.id,
    required this.group,
    required this.label,
    required this.annualFailuresPer10k,
  });

  final String id;
  final BirthControlGroup group;
  final String label;
  final int annualFailuresPer10k;

  /// The method's own accident rate for display on its chip, e.g.
  /// `'1,300 per 10k / yr'` (spec 07 §4.4 — shown on every method).
  String get rateText => '${_groupInt(annualFailuresPer10k)} per 10k / yr';

  @override
  List<Object?> get props => [id, group, label, annualFailuresPer10k];
}

/// Comma-groups an integer, e.g. `1300 → '1,300'`.
String _groupInt(final int value) {
  final String digits = value.toString();
  final StringBuffer out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      out.write(',');
    }
    out.write(digits[i]);
  }
  return out.toString();
}

/// The method table (spec 07 §4.4, verbatim).
const List<BirthControlMethod> methods = [
  BirthControlMethod(
    id: 'implant',
    group: BirthControlGroup.hormonal,
    label: 'Implant',
    annualFailuresPer10k: 10,
  ),
  BirthControlMethod(
    id: 'pill',
    group: BirthControlGroup.hormonal,
    label: 'Pill / ring / patch',
    annualFailuresPer10k: 700,
  ),
  BirthControlMethod(
    id: 'iudh',
    group: BirthControlGroup.iud,
    label: 'Hormonal IUD',
    annualFailuresPer10k: 20,
  ),
  BirthControlMethod(
    id: 'iudc',
    group: BirthControlGroup.iud,
    label: 'Copper IUD',
    annualFailuresPer10k: 80,
  ),
  BirthControlMethod(
    id: 'condom',
    group: BirthControlGroup.barrier,
    label: 'Condoms',
    annualFailuresPer10k: 1300,
  ),
  BirthControlMethod(
    id: 'ring',
    group: BirthControlGroup.fertilityAwareness,
    label: 'Smart ring + cycle tracking',
    annualFailuresPer10k: 200,
  ),
  BirthControlMethod(
    id: 'withdrawal',
    group: BirthControlGroup.supplemental,
    label: 'Withdrawal',
    annualFailuresPer10k: 2000,
  ),
  BirthControlMethod(
    id: 'spermicide',
    group: BirthControlGroup.supplemental,
    label: 'Spermicide',
    annualFailuresPer10k: 2800,
  ),
];

/// Looks up a method by id; throws if unknown.
BirthControlMethod methodById(final String id) =>
    methods.firstWhere((final method) => method.id == id);

/// The exact Five Nines math (spec 07 §4.4 / spec 03 §3.8, verbatim).
class FiveNines extends Equatable {
  factory FiveNines.fromSelection(final List<String> selectedIds) {
    final annualFailureFactors = methods
        .where((final method) => selectedIds.contains(method.id))
        .map((final method) => method.annualFailuresPer10k / 10000)
        .toList();
    final annualFailureProbability = annualFailureFactors.isEmpty
        ? 0.85
        : annualFailureFactors.fold<double>(
            1,
            (final product, final factor) => product * factor,
          );
    final twelveYearFailureProbability =
        1 -
        math.pow(1 - math.min(annualFailureProbability, 0.9999), 12).toDouble();
    final nines = twelveYearFailureProbability > 0
        ? math.max(
            0,
            (-math.log(twelveYearFailureProbability) / math.ln10).floor(),
          )
        : 7;
    return FiveNines._(
      hasSelection: annualFailureFactors.isNotEmpty,
      annualFailureProbability: annualFailureProbability,
      twelveYearFailureProbability: twelveYearFailureProbability,
      nines: nines,
    );
  }

  const FiveNines._({
    required this.hasSelection,
    required this.annualFailureProbability,
    required this.twelveYearFailureProbability,
    required this.nines,
  });

  final bool hasSelection;
  final double annualFailureProbability;
  final double twelveYearFailureProbability;
  final int nines;

  /// `'<1'` below 1, else rounded with locale grouping.
  String get per10kText {
    final per10k = twelveYearFailureProbability * 10000;
    if (per10k < 1) {
      return '<1';
    }
    return _groupThousands(per10k.round());
  }

  /// `(100 − twelveYearFailureProbability × 100)`, to
  /// `clamp(nines + 1, 2, 5)` decimals, as a percent.
  String get reliability {
    final digits = math.max(2, math.min(nines + 1, 5));
    return '${(100 - twelveYearFailureProbability * 100).toStringAsFixed(digits)}%';
  }

  /// `(100 − twelveYearFailureProbability × 100)` to 2 decimals — used in the
  /// saved summary.
  String get togetherPercent =>
      (100 - twelveYearFailureProbability * 100).toStringAsFixed(2);

  /// Meter fill as a 0–1 fraction.
  double get meterFraction => math.min(nines, 5) / 5;

  static String _groupThousands(final int value) {
    final digits = value.toString();
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        out.write(',');
      }
      out.write(digits[i]);
    }
    return out.toString();
  }

  @override
  List<Object?> get props => [
    hasSelection,
    annualFailureProbability,
    twelveYearFailureProbability,
    nines,
  ];
}
