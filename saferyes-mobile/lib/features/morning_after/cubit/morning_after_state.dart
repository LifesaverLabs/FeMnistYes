// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/morning_after/cubit/morning_after_copy.dart';

/// Morning-after view (spec 07 §4.12 `ma7`).
enum MaView { form, done, support }

/// Rating chips (spec 07 §4.12 `maRate`).
enum MaRate { unanswered, wonderful, good, notRight }

/// Pressure chips (spec 07 §4.12 `maPressure`).
enum MaPressure { unanswered, none, some }

/// Support detail screen (spec 07 §4.12 `maSup`).
enum MaSupport { none, counselor, police, survivor, record }

/// Tone bucket for the grade badge (`ma7GradeColor` rule).
enum MaGradeTone { best, good, caution }

/// `gradeMap = {Wonderful:'A+', Good:'A', NotRight:'B−'}` — local const
/// standing in for `domain/logic/grades.dart` until it exists.
const Map<MaRate, String> maGradeMap = {
  MaRate.wonderful: 'A+',
  MaRate.good: 'A',
  MaRate.notRight: 'B−',
};

/// Immutable state for morning-after feedback (spec 07 §4.12).
class MorningAfterState extends Equatable {
  const MorningAfterState({
    this.isOpen = false,
    this.view = MaView.form,
    this.rate = MaRate.unanswered,
    this.pressure = MaPressure.unanswered,
    this.overrideGrade = '',
    this.overrideOpen = false,
    this.support = MaSupport.none,
    this.recordSaved = false,
    this.policeRequested = false,
    this.survivorRequested = false,
  });

  final bool isOpen;
  final MaView view;
  final MaRate rate;
  final MaPressure pressure;

  /// `maOv` — manual grade override, `''` when unset.
  final String overrideGrade;

  /// `maOvOpen` — override picker expanded.
  final bool overrideOpen;

  final MaSupport support;
  final bool recordSaved;
  final bool policeRequested;
  final bool survivorRequested;

  /// `ma7SubmitBg` gate — both questions answered.
  bool get submitEnabled =>
      rate != MaRate.unanswered && pressure != MaPressure.unanswered;

  /// `ma7Grade = maOv || gradeMap[maRate] || 'A'`.
  String get grade =>
      overrideGrade.isNotEmpty ? overrideGrade : maGradeMap[rate] ?? 'A';

  /// `ma7GradeColor` rule: A+ → best; other A-grades → good; else caution.
  MaGradeTone get gradeTone {
    if (grade == 'A+') {
      return MaGradeTone.best;
    }
    if (grade.startsWith('A')) {
      return MaGradeTone.good;
    }
    return MaGradeTone.caution;
  }

  /// `ma7OvLogged`.
  bool get overrideLogged => overrideGrade.isNotEmpty;

  /// `ma7DoneTitle` (verbatim).
  String get doneTitle =>
      rate == MaRate.notRight ? maDoneTitleHonest : maDoneTitleClear;

  /// `ma7DoneSub` (verbatim).
  String get doneSub => switch (rate) {
    MaRate.notRight => maDoneSubNotRight,
    MaRate.good => maDoneSubGood,
    MaRate.wonderful || MaRate.unanswered => maDoneSubDefault,
  };

  MorningAfterState copyWith({
    final bool? isOpen,
    final MaView? view,
    final MaRate? rate,
    final MaPressure? pressure,
    final String? overrideGrade,
    final bool? overrideOpen,
    final MaSupport? support,
    final bool? recordSaved,
    final bool? policeRequested,
    final bool? survivorRequested,
  }) => MorningAfterState(
    isOpen: isOpen ?? this.isOpen,
    view: view ?? this.view,
    rate: rate ?? this.rate,
    pressure: pressure ?? this.pressure,
    overrideGrade: overrideGrade ?? this.overrideGrade,
    overrideOpen: overrideOpen ?? this.overrideOpen,
    support: support ?? this.support,
    recordSaved: recordSaved ?? this.recordSaved,
    policeRequested: policeRequested ?? this.policeRequested,
    survivorRequested: survivorRequested ?? this.survivorRequested,
  );

  @override
  List<Object?> get props => [
    isOpen,
    view,
    rate,
    pressure,
    overrideGrade,
    overrideOpen,
    support,
    recordSaved,
    policeRequested,
    survivorRequested,
  ];
}
