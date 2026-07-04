// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Birth control — Five Nines math and selection rules (spec 07 §4.4).
/// Pure Dart.
library;

import 'dart:math' as math;

/// Method groups. `supplemental` methods may stack up to 2; every other group
/// is single-select within the group.
enum BirthControlGroup {
  hormonal,
  iud,
  barrier,
  fertilityAwareness,
  supplemental,
}

/// Birth-control mode chips (spec 07 §4.4).
enum BirthControlMode { prevent, tryingToConceive, notApplicable }

/// One birth-control method row.
class BirthControlMethod {
  const BirthControlMethod({
    required this.id,
    required this.group,
    required this.label,
    required this.annualFailuresPer10k,
  });

  final String id;
  final BirthControlGroup group;
  final String label;

  /// Annual failures per 10,000 couples.
  final int annualFailuresPer10k;
}

/// The method table, exactly as spec'd (spec 07 §4.4).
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

/// Lookup by id. Throws [StateError] for an unknown id.
BirthControlMethod methodById(final String id) =>
    methods.firstWhere((final method) => method.id == id);

/// Applies the selection rules for tapping [id] (spec 07 §4.4):
///
/// - Tapping a selected method deselects it.
/// - Group `supplemental`: up to 2 supplemental methods coexist; adding a 3rd
///   drops the oldest selected supplemental method.
/// - Any other group: selecting replaces any other selection in the same
///   group.
/// - Mutual exclusion: `iudh` removes all `hormonal` selections; any
///   `hormonal` removes `iudh`.
///
/// [selected] is in selection order (oldest first) and is not mutated.
List<String> toggleMethod(final List<String> selected, final String id) {
  if (selected.contains(id)) {
    return [
      for (final selectedId in selected)
        if (selectedId != id) selectedId,
    ];
  }
  final group = methodById(id).group;
  final next = List<String>.of(selected);
  if (group == BirthControlGroup.supplemental) {
    final supplementalIds = [
      for (final selectedId in next)
        if (methodById(selectedId).group == BirthControlGroup.supplemental)
          selectedId,
    ];
    if (supplementalIds.length >= 2) {
      next.remove(supplementalIds.first);
    }
  } else {
    next.removeWhere(
      (final selectedId) => methodById(selectedId).group == group,
    );
    if (id == 'iudh') {
      next.removeWhere(
        (final selectedId) =>
            methodById(selectedId).group == BirthControlGroup.hormonal,
      );
    }
    if (group == BirthControlGroup.hormonal) {
      next.remove('iudh');
    }
  }
  next.add(id);
  return next;
}

/// Annual pregnancy probability: `0.85` with no methods selected, else the
/// product of each selected method's `annualFailuresPer10k / 10,000`.
double annualFailureProbability(final List<String> selectedIds) {
  if (selectedIds.isEmpty) {
    return 0.85;
  }
  var product = 1.0;
  for (final id in selectedIds) {
    product *= methodById(id).annualFailuresPer10k / 10000;
  }
  return product;
}

/// 12-year failure probability:
/// `1 − (1 − min(annualFailureProbability, 0.9999))^12`.
double twelveYearFailureProbability(final double annualFailureProbability) =>
    1 - math.pow(1 - math.min(annualFailureProbability, 0.9999), 12).toDouble();

/// Display string for failures per 10,000 over 12 years: `'<1'` when below 1,
/// else rounded with locale (comma) grouping.
String per10kText(final double twelveYearFailureProbability) {
  final per10k = twelveYearFailureProbability * 10000;
  if (per10k < 1) {
    return '<1';
  }
  return _localeInt(per10k.round());
}

String _localeInt(final int n) {
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(s[i]);
  }
  return buf.toString();
}

/// `max(0, floor(−log10(twelveYearFailureProbability)))` when positive, else 7.
int nines(final double twelveYearFailureProbability) {
  if (twelveYearFailureProbability > 0) {
    return math.max(
      0,
      (-(math.log(twelveYearFailureProbability) / math.ln10)).floor(),
    );
  }
  return 7;
}

/// `(100 − twelveYearFailureProbability × 100)`, to `clamp(nines + 1, 2, 5)`
/// decimals, as a percent.
String reliability(final double twelveYearFailureProbability) {
  final digits = (nines(twelveYearFailureProbability) + 1).clamp(2, 5);
  return '${(100 - twelveYearFailureProbability * 100).toStringAsFixed(digits)}%';
}

const List<String> _ninesLabels = [
  'No nines yet',
  'One nine',
  'Two nines',
  'Three nines',
  'Four nines',
];

/// `'Five nines ★'` at 5+ nines, else the graded label.
String ninesLabel(final int nines) =>
    nines >= 5 ? 'Five nines ★' : _ninesLabels[math.min(nines, 4)];

/// Meter fill fraction 0..1 (`min(nines,5)/5`).
double meterFraction(final int nines) => math.min(nines, 5) / 5;

/// Nines label color: `#8FBE97` at 5+ else `#AFC8B2`.
int ninesColor(final int nines) => nines >= 5 ? 0xFF8FBE97 : 0xFFAFC8B2;

/// Meter color: go-green `#55875D` at 5+ else `#8FBE97`.
int meterColor(final int nines) => nines >= 5 ? 0xFF55875D : 0xFF8FBE97;

/// Verdict copy (spec 07 §4.4, verbatim).
String verdict(final List<String> selectedIds) {
  if (selectedIds.isEmpty) {
    return 'No layers yet. With no method, typical couples see ~8,500 '
        'pregnancies per 10,000 in a year.';
  }
  final ninesCount = nines(
    twelveYearFailureProbability(annualFailureProbability(selectedIds)),
  );
  if (ninesCount >= 5) {
    return 'Five nines of care — fewer than 1 surprise per 10,000 couples '
        'over 12 years.';
  }
  return 'Layers multiply. Add another independent layer to climb toward '
      'five nines.';
}

/// Summary saved on save (spec 07 §4.4, verbatim). Returns `null` for
/// prevent-mode with nothing selected (the sheet just closes, not done).
String? saveSummary(
  final BirthControlMode mode,
  final List<String> selectedIds,
) {
  switch (mode) {
    case BirthControlMode.tryingToConceive:
      return 'Trying to conceive — cycle care instead of prevention';
    case BirthControlMode.notApplicable:
      return "Doesn't apply to us";
    case BirthControlMode.prevent:
      if (selectedIds.isEmpty) {
        return null;
      }
      final labels = [
        for (final id in selectedIds) methodById(id).label,
      ].join(' + ');
      final twelveYearFailure = twelveYearFailureProbability(
        annualFailureProbability(selectedIds),
      );
      final tail = nines(twelveYearFailure) >= 5
          ? 'five nines ★'
          : '${(100 - twelveYearFailure * 100).toStringAsFixed(2)}% together';
      return '$labels · $tail';
  }
}

/// Sex-aware pregnancy risk: true iff the pair is (female, male) or
/// (male, female) (spec 07 §4.4).
bool pregnancyRisk(final String? firstSex, final String? secondSex) =>
    (firstSex == 'female' && secondSex == 'male') ||
    (firstSex == 'male' && secondSex == 'female');
