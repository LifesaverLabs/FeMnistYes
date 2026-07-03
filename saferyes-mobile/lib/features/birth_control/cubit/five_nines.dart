// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Five-nines birth-control math (spec 07 §4.4, spec 03 §3.8).
///
/// NOTE: this is the minimal local stand-in for
/// `package:saferyes/domain/logic/five_nines.dart`, which does not exist yet.
/// When the domain owner lands that file this should be swapped to import it.
library;

import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/birth_control/cubit/birth_control_copy.dart';

/// Profile sex. Pregnancy risk is decided by the SEXES of the two profiles
/// in the pairing, not orientation (spec 03 §3.8).
enum Sex { female, male }

/// `pregRisk(a,b)` — true iff (female, male) or (male, female).
bool pregRisk(final Sex a, final Sex b) =>
    (a == Sex.female && b == Sex.male) || (a == Sex.male && b == Sex.female);

/// Method groups (spec 07 §4.4).
enum BcGroup { hormonal, iud, barrier, fam, supp }

/// One contraception method: `f` = annual failures per 10,000 couples.
class BcMethod extends Equatable {
  const BcMethod({
    required this.id,
    required this.group,
    required this.label,
    required this.f,
  });

  final String id;
  final BcGroup group;
  final String label;
  final int f;

  @override
  List<Object?> get props => [id, group, label, f];
}

/// The method table (spec 07 §4.4, verbatim).
const List<BcMethod> bcMethods = [
  BcMethod(id: 'implant', group: BcGroup.hormonal, label: 'Implant', f: 10),
  BcMethod(
    id: 'pill',
    group: BcGroup.hormonal,
    label: 'Pill / ring / patch',
    f: 700,
  ),
  BcMethod(id: 'iudh', group: BcGroup.iud, label: 'Hormonal IUD', f: 20),
  BcMethod(id: 'iudc', group: BcGroup.iud, label: 'Copper IUD', f: 80),
  BcMethod(id: 'condom', group: BcGroup.barrier, label: 'Condoms', f: 1300),
  BcMethod(
    id: 'ring',
    group: BcGroup.fam,
    label: 'Smart ring + cycle tracking',
    f: 200,
  ),
  BcMethod(id: 'withdrawal', group: BcGroup.supp, label: 'Withdrawal', f: 2000),
  BcMethod(id: 'spermicide', group: BcGroup.supp, label: 'Spermicide', f: 2800),
];

/// Looks up a method by id; throws if unknown.
BcMethod bcMethodById(final String id) =>
    bcMethods.firstWhere((final m) => m.id == id);

/// The exact Five Nines math (spec 07 §4.4 / spec 03 §3.8, verbatim).
class FiveNines extends Equatable {
  factory FiveNines.fromSelection(final List<String> selectedIds) {
    final selFs = bcMethods
        .where((final m) => selectedIds.contains(m.id))
        .map((final m) => m.f / 10000)
        .toList();
    final fAnnual = selFs.isEmpty
        ? 0.85
        : selFs.fold<double>(1, (final a, final f) => a * f);
    final f12 = 1 - math.pow(1 - math.min(fAnnual, 0.9999), 12).toDouble();
    final nines = f12 > 0
        ? math.max(0, (-math.log(f12) / math.ln10).floor())
        : 7;
    return FiveNines._(
      hasSelection: selFs.isNotEmpty,
      fAnnual: fAnnual,
      f12: f12,
      nines: nines,
    );
  }

  const FiveNines._({
    required this.hasSelection,
    required this.fAnnual,
    required this.f12,
    required this.nines,
  });

  final bool hasSelection;
  final double fAnnual;
  final double f12;
  final int nines;

  /// `bcPer10k` — `'<1'` below 1, else rounded with locale grouping.
  String get per10kText {
    final per10k = f12 * 10000;
    if (per10k < 1) {
      return '<1';
    }
    return _groupThousands(per10k.round());
  }

  /// `bcReliability` — `(100 − f12×100).toFixed(clamp(nines+1, 2, 5)) + '%'`.
  String get reliability {
    final digits = math.max(2, math.min(nines + 1, 5));
    return '${(100 - f12 * 100).toStringAsFixed(digits)}%';
  }

  /// `(100 − f12×100).toFixed(2)` — used in the saved summary.
  String get togetherPercent => (100 - f12 * 100).toStringAsFixed(2);

  /// `bcNinesLabel`.
  String get ninesLabel =>
      nines >= 5 ? bcFiveNinesLabel : bcNineNames[math.min(nines, 4)];

  /// `bcMeterW` as a 0–1 fraction.
  double get meterFraction => math.min(nines, 5) / 5;

  /// `bcVerdict` (verbatim).
  String get verdict {
    if (!hasSelection) {
      return bcVerdictNoLayers;
    }
    if (nines >= 5) {
      return bcVerdictFiveNines;
    }
    return bcVerdictLayers;
  }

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
  List<Object?> get props => [hasSelection, fAnnual, f12, nines];
}
