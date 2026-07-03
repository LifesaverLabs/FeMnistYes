// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Birth control — Five Nines math and selection rules (spec 07 §4.4).
/// Pure Dart.
library;

import 'dart:math' as math;

/// Method groups. `supp` (supplemental) methods may stack up to 2; every
/// other group is single-select within the group.
enum BcGroup { hormonal, iud, barrier, fam, supp }

/// Birth-control mode chips (spec 07 §4.4).
enum BcMode { prevent, ttc, na }

/// One birth-control method row.
class BcMethod {
  const BcMethod({
    required this.id,
    required this.group,
    required this.label,
    required this.f,
  });

  final String id;
  final BcGroup group;
  final String label;

  /// Annual failures per 10,000 couples.
  final int f;
}

/// The method table, exactly as spec'd (spec 07 §4.4).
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

/// Lookup by id. Throws [StateError] for an unknown id.
BcMethod bcMethodById(final String id) =>
    bcMethods.firstWhere((final m) => m.id == id);

/// Applies the selection rules for tapping [id] (spec 07 §4.4):
///
/// - Tapping a selected method deselects it.
/// - Group `supp`: up to 2 supplemental methods coexist; adding a 3rd drops
///   the oldest selected supp.
/// - Any other group: selecting replaces any other selection in the same
///   group.
/// - Mutual exclusion: `iudh` removes all `hormonal` selections; any
///   `hormonal` removes `iudh`.
///
/// [selected] is in selection order (oldest first) and is not mutated.
List<String> toggleBcMethod(final List<String> selected, final String id) {
  if (selected.contains(id)) {
    return [
      for (final s in selected)
        if (s != id) s,
    ];
  }
  final group = bcMethodById(id).group;
  final next = List<String>.of(selected);
  if (group == BcGroup.supp) {
    final supps = [
      for (final s in next)
        if (bcMethodById(s).group == BcGroup.supp) s,
    ];
    if (supps.length >= 2) {
      next.remove(supps.first);
    }
  } else {
    next.removeWhere((final s) => bcMethodById(s).group == group);
    if (id == 'iudh') {
      next.removeWhere((final s) => bcMethodById(s).group == BcGroup.hormonal);
    }
    if (group == BcGroup.hormonal) {
      next.remove('iudh');
    }
  }
  next.add(id);
  return next;
}

/// Annual pregnancy probability: `0.85` with no methods selected, else the
/// product of each selected method's `f / 10,000`.
double fAnnual(final List<String> selectedIds) {
  if (selectedIds.isEmpty) {
    return 0.85;
  }
  var product = 1.0;
  for (final id in selectedIds) {
    product *= bcMethodById(id).f / 10000;
  }
  return product;
}

/// 12-year failure probability: `1 − (1 − min(fAnnual, 0.9999))^12`.
double f12(final double annual) =>
    1 - math.pow(1 - math.min(annual, 0.9999), 12).toDouble();

/// Display string for failures per 10,000 over 12 years: `'<1'` when below 1,
/// else rounded with locale (comma) grouping.
String bcPer10k(final double f12Value) {
  final per10k = f12Value * 10000;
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

/// `f12 > 0 ? max(0, floor(−log10(f12))) : 7`.
int bcNines(final double f12Value) {
  if (f12Value > 0) {
    return math.max(0, (-(math.log(f12Value) / math.ln10)).floor());
  }
  return 7;
}

/// `(100 − f12×100).toFixed(clamp(nines+1, 2, 5)) + '%'`.
String bcReliability(final double f12Value) {
  final digits = (bcNines(f12Value) + 1).clamp(2, 5);
  return '${(100 - f12Value * 100).toStringAsFixed(digits)}%';
}

const List<String> _ninesLabels = [
  'No nines yet',
  'One nine',
  'Two nines',
  'Three nines',
  'Four nines',
];

/// `'Five nines ★'` at 5+ nines, else the graded label.
String bcNinesLabel(final int nines) =>
    nines >= 5 ? 'Five nines ★' : _ninesLabels[math.min(nines, 4)];

/// Meter fill fraction 0..1 (`min(nines,5)/5`).
double bcMeterFraction(final int nines) => math.min(nines, 5) / 5;

/// Nines label color: `#8FBE97` at 5+ else `#AFC8B2`.
int bcNinesColor(final int nines) => nines >= 5 ? 0xFF8FBE97 : 0xFFAFC8B2;

/// Meter color: go-green `#55875D` at 5+ else `#8FBE97`.
int bcMeterColor(final int nines) => nines >= 5 ? 0xFF55875D : 0xFF8FBE97;

/// Verdict copy (spec 07 §4.4, verbatim).
String bcVerdict(final List<String> selectedIds) {
  if (selectedIds.isEmpty) {
    return 'No layers yet. With no method, typical couples see ~8,500 '
        'pregnancies per 10,000 in a year.';
  }
  final nines = bcNines(f12(fAnnual(selectedIds)));
  if (nines >= 5) {
    return 'Five nines of care — fewer than 1 surprise per 10,000 couples '
        'over 12 years.';
  }
  return 'Layers multiply. Add another independent layer to climb toward '
      'five nines.';
}

/// Summary saved by `saveBC` (spec 07 §4.4, verbatim). Returns `null` for
/// prevent-mode with nothing selected (the sheet just closes, not done).
String? bcSaveSummary(final BcMode mode, final List<String> selectedIds) {
  switch (mode) {
    case BcMode.ttc:
      return 'Trying to conceive — cycle care instead of prevention';
    case BcMode.na:
      return "Doesn't apply to us";
    case BcMode.prevent:
      if (selectedIds.isEmpty) {
        return null;
      }
      final labels = [
        for (final id in selectedIds) bcMethodById(id).label,
      ].join(' + ');
      final f = f12(fAnnual(selectedIds));
      final tail = bcNines(f) >= 5
          ? 'five nines ★'
          : '${(100 - f * 100).toStringAsFixed(2)}% together';
      return '$labels · $tail';
  }
}

/// Sex-aware pregnancy risk: true iff the pair is (female, male) or
/// (male, female) (spec 07 §4.4).
bool pregRisk(final String? a, final String? b) =>
    (a == 'female' && b == 'male') || (a == 'male' && b == 'female');
