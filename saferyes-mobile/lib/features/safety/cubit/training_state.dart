// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

part of 'training_cubit.dart';

/// `t8` — training mode (spec 07 §4.15).
enum TrainingMode { intro, walk, drill, done }

class TrainingState extends Equatable {
  const TrainingState({
    this.mode = TrainingMode.intro,
    this.step = 1,
    this.breaths = 0,
  });

  final TrainingMode mode;

  /// `w8` — step 1–4 (Stop/Separate/Settle/Talk).
  final int step;

  /// `b8` — breath counter in drill step 3 (0–5).
  final int breaths;

  TrainingState copyWith({
    final TrainingMode? mode,
    final int? step,
    final int? breaths,
  }) => TrainingState(
    mode: mode ?? this.mode,
    step: step ?? this.step,
    breaths: breaths ?? this.breaths,
  );

  bool get isIntro => mode == TrainingMode.intro;
  bool get isWalk => mode == TrainingMode.walk;
  bool get isDrill => mode == TrainingMode.drill;
  bool get isDone => mode == TrainingMode.done;

  /// `'Stop'` / `'Separate'` / `'Settle'` / `'Talk'`.
  String get stepTitle => t8StepTitles[step - 1];

  /// `'Step {w8} of 4'`.
  String get stepLabel => t8StepLabel(step);

  /// `'Drill — do it for real'` / `'Watch how it works'`.
  String get modeLabel => isDrill ? t8ModeDrill : t8ModeWalk;

  /// The walk or drill text for the current step ('' outside those modes).
  String get stepText {
    if (isWalk) {
      return t8WalkTexts[step - 1];
    }
    if (isDrill) {
      return t8DrillTexts[step - 1];
    }
    return '';
  }

  /// `w8Breath = drill && step 3`.
  bool get isBreathStep => isDrill && step == 3;

  /// `'Five slow breaths — done'` at 5 else `'Breath {n} of 5'`.
  String get breathLabel =>
      breaths >= 5 ? t8BreathDone : t8BreathLabel(breaths);

  /// `w8Ready = !(drill && step 3 && b8 < 5)` — button dimmed otherwise.
  bool get ready => !(isBreathStep && breaths < 5);

  /// Walk → `'Next'` / `'Now drill it — for real'`;
  /// drill → `'Done — next'` / `'We talked — drill complete'`.
  String get buttonLabel {
    if (isWalk) {
      return step < 4 ? t8Next : t8NowDrill;
    }
    if (isDrill) {
      return step < 4 ? t8DoneNext : t8DrillComplete;
    }
    return '';
  }

  @override
  List<Object?> get props => [mode, step, breaths];
}
