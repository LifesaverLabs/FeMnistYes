// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

/// Identity + solo-gate state (spec 07 §1.2 "Identity / legality", §4.5).
///
/// Sexes and orientation are kept as the prototype's lowercase strings
/// (`'female'`/`'male'`, `'straight'/'gay'/'lesbian'/'bi'`) for design
/// fidelity with the chip handlers.
class IdentityState extends Equatable {
  const IdentityState({
    this.dob,
    this.myState = '',
    this.mySex = 'female',
    this.partnerSex = 'male',
    this.orientation = 'straight',
    this.soloDob,
    this.soloAttested = false,
    this.soloGatePassed = false,
  });

  /// My date of birth (ISO `yyyy-MM-dd`), unset until entered.
  final String? dob;

  /// Home state code (jurisdiction); empty when unset.
  final String myState;

  /// My sex — drives pregnancy-risk auto-mode elsewhere.
  final String mySex;

  /// Partner's sex.
  final String partnerSex;

  /// Orientation chip — identity only, no behavior.
  final String orientation;

  /// Attested other-person DOB in the solo gate.
  final String? soloDob;

  /// Solo-gate attestation checkbox.
  final bool soloAttested;

  /// Solo gate passed — the gate never re-shows this run.
  final bool soloGatePassed;

  IdentityState copyWith({
    final String? dob,
    final String? myState,
    final String? mySex,
    final String? partnerSex,
    final String? orientation,
    final String? soloDob,
    final bool? soloAttested,
    final bool? soloGatePassed,
  }) => IdentityState(
    dob: dob ?? this.dob,
    myState: myState ?? this.myState,
    mySex: mySex ?? this.mySex,
    partnerSex: partnerSex ?? this.partnerSex,
    orientation: orientation ?? this.orientation,
    soloDob: soloDob ?? this.soloDob,
    soloAttested: soloAttested ?? this.soloAttested,
    soloGatePassed: soloGatePassed ?? this.soloGatePassed,
  );

  @override
  List<Object?> get props => <Object?>[
    dob,
    myState,
    mySex,
    partnerSex,
    orientation,
    soloDob,
    soloAttested,
    soloGatePassed,
  ];
}
