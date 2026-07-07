// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';
import 'package:saferyes/features/bond/cubit/bond_copy.dart';

/// Why a bond was severed — picks the severed message (spec 07 §1.2/§4.11).
enum BondSeverCause {
  /// No cause on record (also used for SOS-from-stop → generic message).
  none,

  /// A red-ended session severed a certified bond.
  red,

  /// The couple revoked the bond themselves.
  revoke,
}

/// Cross-feature inputs the Bedroom Bond requirements depend on. They are
/// supplied by the UI (owned by the topics/setup features), never imported —
/// spec 07 §4.7/§4.11.
class BondInputs extends Equatable {
  const BondInputs({
    required this.birthControlAutoOrDone,
    required this.stiDone,
    required this.doneCount,
  });

  /// Birth control counts when done OR auto-N/A (`bcAuto || bcDone`).
  final bool birthControlAutoOrDone;

  /// STI topic completed (`stiDone`).
  final bool stiDone;

  /// Setup-progress `doneCount` (§4.7: `4 + bc + sti` in the demo).
  final int doneCount;

  @override
  List<Object?> get props => <Object?>[
    birthControlAutoOrDone,
    stiDone,
    doneCount,
  ];
}

/// The computed bond requirement groups (spec 07 §4.11).
class BondRequirements extends Equatable {
  const BondRequirements({
    required this.topicsMet,
    required this.greensMet,
    required this.verificationsMet,
    required this.allMet,
    required this.topicsCount,
    required this.greensCount,
    required this.verificationsCount,
    required this.groupsCount,
    required this.verifications,
  });

  /// Requirement 1: `(bcAuto || bcDone) && stiDone`.
  final bool topicsMet;

  /// Requirement 2: `bondGreens >= 5`.
  final bool greensMet;

  /// Requirement 3: all five verifications done.
  final bool verificationsMet;

  /// `topicsMet && greensMet && verificationsMet`.
  final bool allMet;

  /// `reqTopicsCount` — '{doneCount} of 6'.
  final String topicsCount;

  /// `reqGreensCount` — '{min(greens, 5)} of 5'.
  final String greensCount;

  /// `reqVerifsCount` — '{count(V)} of 5'.
  final String verificationsCount;

  /// `bondGroupsCount` — '{groupsMet} of 3 met'.
  final String groupsCount;

  /// `V = [true, true, true, drill, greens >= 1]` — done flags per
  /// verification item (see [BondCopy.verifications] for the copy).
  final List<bool> verifications;

  @override
  List<Object?> get props => <Object?>[
    topicsMet,
    greensMet,
    verificationsMet,
    allMet,
    topicsCount,
    greensCount,
    verificationsCount,
    groupsCount,
    verifications,
  ];
}

/// Bedroom Bond state (spec 07 §1.1 bond fields + §1.2 severance fields).
class BondState extends Equatable {
  const BondState({
    required this.certified,
    required this.journaled,
    required this.greens,
    required this.drill,
    required this.severed,
    required this.severCause,
    this.wordsLearned = false,
    this.pauseHonored = false,
    this.hadRed = false,
    this.cameBack = false,
  });

  /// Prototype-initial state; [greens] is injectable (demo starts at 4 so one
  /// more green completes the 5-streak).
  factory BondState.initial({final int greens = 4}) => BondState(
    certified: false,
    journaled: false,
    greens: greens,
    drill: false,
    severed: false,
    severCause: BondSeverCause.none,
  );

  /// Consecutive green-ended sessions are capped at 9 (spec 07 §1.1).
  static const int greensCap = 9;

  /// Bond has been certified by the couple (`bondCertified`).
  final bool certified;

  /// Bond milestone saved to journal (`bondJournaled`).
  final bool journaled;

  /// Consecutive green-ended session count, capped at [greensCap]
  /// (`bondGreens`).
  final int greens;

  /// Stop · Separate · Settle · Talk drill completed (`bondDrill`).
  final bool drill;

  /// Severed banner shown (`bondSevered`).
  final bool severed;

  /// Picks the severed message (`bondSeverCause`).
  final BondSeverCause severCause;

  /// REAL verification evidence (previously hardcoded true in the demo):
  /// the safewords passed the speak-check ([wordsLearned]); a yellow was
  /// raised and lifted in a real session ([pauseHonored]); a red happened
  /// ([hadRed], internal) and a later real session followed ([cameBack] —
  /// "you came back on your terms").
  final bool wordsLearned;
  final bool pauseHonored;
  final bool hadRed;
  final bool cameBack;

  /// `bondSeveredMsg` (spec 07 §4.11) — the red cause gets its own message,
  /// everything else the generic one.
  String get severedMessage => severCause == BondSeverCause.red
      ? BondCopy.severedRed
      : BondCopy.severedGeneric;

  BondState copyWith({
    final bool? certified,
    final bool? journaled,
    final int? greens,
    final bool? drill,
    final bool? severed,
    final BondSeverCause? severCause,
    final bool? wordsLearned,
    final bool? pauseHonored,
    final bool? hadRed,
    final bool? cameBack,
  }) => BondState(
    certified: certified ?? this.certified,
    journaled: journaled ?? this.journaled,
    greens: greens ?? this.greens,
    drill: drill ?? this.drill,
    severed: severed ?? this.severed,
    severCause: severCause ?? this.severCause,
    wordsLearned: wordsLearned ?? this.wordsLearned,
    pauseHonored: pauseHonored ?? this.pauseHonored,
    hadRed: hadRed ?? this.hadRed,
    cameBack: cameBack ?? this.cameBack,
  );

  @override
  List<Object?> get props => <Object?>[
    certified,
    journaled,
    greens,
    drill,
    severed,
    severCause,
    wordsLearned,
    pauseHonored,
    hadRed,
    cameBack,
  ];
}
