// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Cooling-down training copy — verbatim from design spec 07 §4.15
/// (curly quotes, middots and em-dashes preserved).
library;

/// Step titles.
const List<String> t8StepTitles = ['Stop', 'Separate', 'Settle', 'Talk'];

/// `w8StepLabel = 'Step {w8} of 4'`.
String t8StepLabel(final int step) => 'Step $step of 4';

/// Mode labels.
const String t8ModeDrill = 'Drill — do it for real';
const String t8ModeWalk = 'Watch how it works';

/// Walk texts (steps 1–4).
const List<String> t8WalkTexts = [
  '“Yellow heard. Everything pauses. Hands to yourselves — nobody moves for three seconds.”',
  '“Step back — just a few paces, enough to breathe your own air. Get dressed. No arguing on the way.”',
  '“Sit down where you are — cross-legged works. Slow breaths. Let the heat drain away; the next talk needs cool heads, not hot ones.”',
  '“When you’re both breathing slow, talk — one voice at a time, no touching yet. Take all the time you need.”',
];

/// Drill texts (steps 1–4).
const List<String> t8DrillTexts = [
  'Freeze where you are. Count three seconds out loud, together.',
  'Actually move — a few paces back, close enough to stay kind, far enough to think. Get dressed.',
  'Sit — cross-legged or however’s comfortable. Tap the button on each slow breath. Five, together.',
  'Talk in turns: one sentence each about how you’re feeling. Then decide together what’s next.',
];

/// Breath gate labels.
const String t8BreathDone = 'Five slow breaths — done';
String t8BreathLabel(final int n) => 'Breath $n of 5';

/// Button labels.
const String t8Next = 'Next';
const String t8NowDrill = 'Now drill it — for real';
const String t8DoneNext = 'Done — next';
const String t8DrillComplete = 'We talked — drill complete';
