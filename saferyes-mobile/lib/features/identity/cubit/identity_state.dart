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
    this.samSex = 'male',
    this.orient = 'straight',
    this.soloDob,
    this.soloAtt = false,
    this.soloOk = false,
  });

  /// My date of birth (ISO `yyyy-MM-dd`), unset until entered.
  final String? dob;

  /// Home state code (jurisdiction); empty when unset.
  final String myState;

  /// My sex — drives pregnancy-risk auto-mode elsewhere.
  final String mySex;

  /// Partner's sex.
  final String samSex;

  /// Orientation chip — identity only, no behavior.
  final String orient;

  /// Attested other-person DOB in the solo gate.
  final String? soloDob;

  /// Solo-gate attestation checkbox.
  final bool soloAtt;

  /// Solo gate passed — the gate never re-shows this run.
  final bool soloOk;

  IdentityState copyWith({
    final String? dob,
    final String? myState,
    final String? mySex,
    final String? samSex,
    final String? orient,
    final String? soloDob,
    final bool? soloAtt,
    final bool? soloOk,
  }) => IdentityState(
    dob: dob ?? this.dob,
    myState: myState ?? this.myState,
    mySex: mySex ?? this.mySex,
    samSex: samSex ?? this.samSex,
    orient: orient ?? this.orient,
    soloDob: soloDob ?? this.soloDob,
    soloAtt: soloAtt ?? this.soloAtt,
    soloOk: soloOk ?? this.soloOk,
  );

  @override
  List<Object?> get props => <Object?>[
    dob,
    myState,
    mySex,
    samSex,
    orient,
    soloDob,
    soloAtt,
    soloOk,
  ];
}
