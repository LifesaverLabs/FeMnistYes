// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Cooling-down training copy — verbatim from design spec 07 §4.15
/// (curly quotes, middots and em-dashes preserved).
library;

/// Step titles.
const List<String> trainingStepTitles = ['Stop', 'Separate', 'Settle', 'Talk'];

/// `'Step {step} of 4'`.
String trainingStepLabel(final int step) => 'Step $step of 4';

/// Mode labels.
const String trainingModeDrill = 'Drill — do it for real';
const String trainingModeWalk = 'Watch how it works';

/// Walk texts (steps 1–4).
const List<String> trainingWalkTexts = [
  '“Yellow heard. Everything pauses. Hands to yourselves — nobody moves for three seconds.”',
  '“Step back — just a few paces, enough to breathe your own air. Get dressed. No arguing on the way.”',
  '“Sit down where you are — cross-legged works. Slow breaths. Let the heat drain away; the next talk needs cool heads, not hot ones.”',
  '“When you’re both breathing slow, talk — one voice at a time, no touching yet. Take all the time you need.”',
];

/// Drill texts (steps 1–4).
const List<String> trainingDrillTexts = [
  'Freeze where you are. Count three seconds out loud, together.',
  'Actually move — a few paces back, close enough to stay kind, far enough to think. Get dressed.',
  'Sit — cross-legged or however’s comfortable. Tap the button on each slow breath. Five, together.',
  'Talk in turns: one sentence each about how you’re feeling. Then decide together what’s next.',
];

/// Breath gate labels.
const String trainingBreathDone = 'Five slow breaths — done';
String trainingBreathLabel(final int n) => 'Breath $n of 5';

/// Button labels.
const String trainingNext = 'Next';
const String trainingNowDrill = 'Now drill it — for real';
const String trainingDoneNext = 'Done — next';
const String trainingDrillComplete = 'We talked — drill complete';
