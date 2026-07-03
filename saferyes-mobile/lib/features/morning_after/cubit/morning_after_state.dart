// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/morning_after/cubit/morning_after_copy.dart';

/// Morning-after view (spec 07 §4.12).
enum MorningAfterView { form, done, support }

/// Rating chips (spec 07 §4.12).
enum MorningAfterRating { unanswered, wonderful, good, notRight }

/// Pressure chips (spec 07 §4.12).
enum MorningAfterPressure { unanswered, none, some }

/// Support detail screen (spec 07 §4.12).
enum MorningAfterSupport { none, counselor, police, survivor, record }

/// Tone bucket for the grade badge (morning-after grade color rule).
enum MorningAfterGradeTone { best, good, caution }

/// Rating → grade `{Wonderful:'A+', Good:'A', NotRight:'B−'}` — local const
/// standing in for `domain/logic/grades.dart` until it exists.
const Map<MorningAfterRating, String> ratingToGrade = {
  MorningAfterRating.wonderful: 'A+',
  MorningAfterRating.good: 'A',
  MorningAfterRating.notRight: 'B−',
};

/// Immutable state for morning-after feedback (spec 07 §4.12).
class MorningAfterState extends Equatable {
  const MorningAfterState({
    this.isOpen = false,
    this.view = MorningAfterView.form,
    this.rate = MorningAfterRating.unanswered,
    this.pressure = MorningAfterPressure.unanswered,
    this.overrideGrade = '',
    this.overrideOpen = false,
    this.support = MorningAfterSupport.none,
    this.recordSaved = false,
    this.policeRequested = false,
    this.survivorRequested = false,
  });

  final bool isOpen;
  final MorningAfterView view;
  final MorningAfterRating rate;
  final MorningAfterPressure pressure;

  /// Manual grade override, `''` when unset.
  final String overrideGrade;

  /// Override picker expanded.
  final bool overrideOpen;

  final MorningAfterSupport support;
  final bool recordSaved;
  final bool policeRequested;
  final bool survivorRequested;

  /// Submit gate — both questions answered.
  bool get submitEnabled =>
      rate != MorningAfterRating.unanswered && pressure != MorningAfterPressure.unanswered;

  /// The morning-after grade: a non-empty override wins, otherwise the
  /// rating's mapped grade, falling back to 'A'.
  String get grade =>
      overrideGrade.isNotEmpty ? overrideGrade : ratingToGrade[rate] ?? 'A';

  /// Grade color rule: A+ → best; other A-grades → good; else caution.
  MorningAfterGradeTone get gradeTone {
    if (grade == 'A+') {
      return MorningAfterGradeTone.best;
    }
    if (grade.startsWith('A')) {
      return MorningAfterGradeTone.good;
    }
    return MorningAfterGradeTone.caution;
  }

  /// Whether a manual override has been logged.
  bool get overrideLogged => overrideGrade.isNotEmpty;

  /// Done-screen title (verbatim).
  String get doneTitle =>
      rate == MorningAfterRating.notRight ? doneTitleHonest : doneTitleClear;

  /// Done-screen sub copy (verbatim).
  String get doneSub => switch (rate) {
    MorningAfterRating.notRight => doneSubNotRight,
    MorningAfterRating.good => doneSubGood,
    MorningAfterRating.wonderful || MorningAfterRating.unanswered => doneSubDefault,
  };

  MorningAfterState copyWith({
    final bool? isOpen,
    final MorningAfterView? view,
    final MorningAfterRating? rate,
    final MorningAfterPressure? pressure,
    final String? overrideGrade,
    final bool? overrideOpen,
    final MorningAfterSupport? support,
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
