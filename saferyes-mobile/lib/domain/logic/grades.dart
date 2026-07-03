// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Session grades and safeword grade rules (spec 07 §4.9) and the
/// morning-after grade map (spec 07 §4.12). Pure Dart.
library;

import 'dart:math' as math;

import 'package:saferyes/domain/common.dart';

/// Live-session grade ladder, index 0..4 (note the Unicode minus in `'A−'`).
const List<String> sessionGrades = ['B', 'A−', 'A', 'A+', 'A++'];

/// `gi = ls7 ?? 2` — grade index with the neutral default.
int gradeIndex(final int? ls7) => ls7 ?? 2;

/// `grades[gi]`.
String ls7Grade(final int? ls7) => sessionGrades[gradeIndex(ls7)];

/// A clear green ("Yes, yes") raises the grade one step, capped at A++.
int goStep(final int gi) => math.min(4, gi + 1);

/// A yellow costs 2 grade steps, floored at 0.
int yellowStep(final int gi) => math.max(0, gi - 2);

/// Grade bar fill fraction 0..1 (`(gi+1)/5`).
double ls7BarFraction(final int gi) => (gi + 1) / 5;

/// Grade color: `gi>=3` → `#8FBE97`; `gi==2` → `#CBD4C9`; else `#D9A648`.
int ls7Color(final int gi) {
  if (gi >= 3) {
    return 0xFF8FBE97;
  }
  if (gi == 2) {
    return 0xFFCBD4C9;
  }
  return 0xFFD9A648;
}

/// Grade note copy (spec 07 §4.9, verbatim).
String ls7Note({required final int gi, required final bool caution}) {
  if (caution) {
    return 'Yellow heard — slowing down, checking in';
  }
  if (gi >= 4) {
    return 'Ovation — both phones heard a clear yes';
  }
  if (gi == 3) {
    return 'Enthusiasm heard — score rising';
  }
  if (gi == 2) {
    return 'All green · steady';
  }
  return 'Recovering — keep talking to each other';
}

/// Only the person who called a yellow can lift it: a green from anyone else
/// while a yellow is active is blocked (spec 07 §4.9).
bool greenBlocked({
  required final bool cautionActive,
  required final Speaker actor,
  final Speaker? by,
}) => cautionActive && by != null && by != actor;

/// Morning-after rating → grade (spec 07 §4.12; note the Unicode minus).
const Map<String, String> gradeMap = {
  'Wonderful': 'A+',
  'Good': 'A',
  'NotRight': 'B−',
};

/// `ma7Grade = maOv || gradeMap[maRate] || 'A'`.
String ma7Grade({final String? maOv, final String? maRate}) {
  if (maOv != null && maOv.isNotEmpty) {
    return maOv;
  }
  return gradeMap[maRate] ?? 'A';
}

/// `'A+'` → `#55875D`; starts with `'A'` → sage `#5E7B60`; else `#C1902F`.
int ma7GradeColor(final String grade) {
  if (grade == 'A+') {
    return 0xFF55875D;
  }
  if (grade.startsWith('A')) {
    return 0xFF5E7B60;
  }
  return 0xFFC1902F;
}

/// Done-screen title (spec 07 §4.12, verbatim).
String ma7DoneTitle(final String maRate) => maRate == 'NotRight'
    ? 'Logged — thanks for being honest'
    : 'Logged — all clear';

/// Done-screen sub copy (spec 07 §4.12, verbatim).
String ma7DoneSub(final String maRate) {
  if (maRate == 'NotRight') {
    return '“Not right” caps last night at B− before session cues — yellows '
        'or a red pull it lower. Honest scores keep the whole system honest.';
  }
  if (maRate == 'Good') {
    return "A solid A. Last night's score blends your check-in, the session "
        'cues, and both morning answers.';
  }
  return "Last night's score blends your check-in, the session itself, and "
      "both morning answers. It's in your journal now.";
}
