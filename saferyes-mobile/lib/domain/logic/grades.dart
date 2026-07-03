// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Session grades and safeword grade rules (spec 07 §4.9) and the
/// morning-after grade map (spec 07 §4.12). Pure Dart.
library;

import 'dart:math' as math;

import 'package:saferyes/domain/common.dart';

/// Live-session grade ladder, index 0..4 (note the Unicode minus in `'A−'`).
const List<String> sessionGrades = ['B', 'A−', 'A', 'A+', 'A++'];

/// Grade index with the neutral default.
int resolveGradeIndex(final int? storedIndex) => storedIndex ?? 2;

/// The grade label for a stored index.
String sessionGradeLabel(final int? gradeIndex) =>
    sessionGrades[resolveGradeIndex(gradeIndex)];

/// A clear green ("Yes, yes") raises the grade one step, capped at A++.
int raiseGrade(final int gradeIndex) => math.min(4, gradeIndex + 1);

/// A yellow costs 2 grade steps, floored at 0.
int lowerGradeForYellow(final int gradeIndex) => math.max(0, gradeIndex - 2);

/// Grade bar fill fraction 0..1 (`(gradeIndex+1)/5`).
double gradeBarFraction(final int gradeIndex) => (gradeIndex + 1) / 5;

/// Grade color: `gradeIndex>=3` → `#8FBE97`; `gradeIndex==2` → `#CBD4C9`;
/// else `#D9A648`.
int gradeColor(final int gradeIndex) {
  if (gradeIndex >= 3) {
    return 0xFF8FBE97;
  }
  if (gradeIndex == 2) {
    return 0xFFCBD4C9;
  }
  return 0xFFD9A648;
}

/// Grade note copy (spec 07 §4.9, verbatim).
String gradeNote({required final int gradeIndex, required final bool caution}) {
  if (caution) {
    return 'Yellow heard — slowing down, checking in';
  }
  if (gradeIndex >= 4) {
    return 'Ovation — both phones heard a clear yes';
  }
  if (gradeIndex == 3) {
    return 'Enthusiasm heard — score rising';
  }
  if (gradeIndex == 2) {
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
const Map<String, String> ratingToGradeMap = {
  'Wonderful': 'A+',
  'Good': 'A',
  'NotRight': 'B−',
};

/// The morning-after grade: a non-empty override wins, otherwise the rating's
/// mapped grade, falling back to 'A'.
String morningAfterGrade({final String? overrideGrade, final String? rating}) {
  if (overrideGrade != null && overrideGrade.isNotEmpty) {
    return overrideGrade;
  }
  return ratingToGradeMap[rating] ?? 'A';
}

/// `'A+'` → `#55875D`; starts with `'A'` → sage `#5E7B60`; else `#C1902F`.
int morningAfterGradeColor(final String grade) {
  if (grade == 'A+') {
    return 0xFF55875D;
  }
  if (grade.startsWith('A')) {
    return 0xFF5E7B60;
  }
  return 0xFFC1902F;
}

/// Done-screen title (spec 07 §4.12, verbatim).
String morningAfterDoneTitle(final String rating) => rating == 'NotRight'
    ? 'Logged — thanks for being honest'
    : 'Logged — all clear';

/// Done-screen sub copy (spec 07 §4.12, verbatim).
String morningAfterDoneSub(final String rating) {
  if (rating == 'NotRight') {
    return '“Not right” caps last night at B− before session cues — yellows '
        'or a red pull it lower. Honest scores keep the whole system honest.';
  }
  if (rating == 'Good') {
    return "A solid A. Last night's score blends your check-in, the session "
        'cues, and both morning answers.';
  }
  return "Last night's score blends your check-in, the session itself, and "
      "both morning answers. It's in your journal now.";
}
