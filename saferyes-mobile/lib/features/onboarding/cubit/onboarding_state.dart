// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/onboarding/cubit/onboarding_copy.dart';

/// Onboarding step machine order (spec 07 §4.17 `OB_STEPS`).
enum ObStep {
  welcome,
  account,
  how,
  perms,
  lock,
  words,
  voice,
  pair,
  trial,
  done,
}

/// Account sub-step.
enum ObAccountStep { pick, email, identity }

/// Legal document viewer.
enum LegalDoc { none, tos, privacy }

/// Pair-step sub-state (`opq`).
enum PairSubStep { ask, has, needs }

/// Which real pairing flow an onboarding pair option launches.
enum PairLaunch { qr, bump }

/// The user's choice on the trial gate — the caller applies it to
/// PartnershipCubit (`startTrialAsPrimary` / `becomeSecondary`).
enum TrialChoice { subscribe, partnerCovers, keep }

/// Onboarding / first-run state (spec 07 §1.2 "Onboarding / first run").
class OnboardingState extends Equatable {
  const OnboardingState({
    this.onboard = false,
    this.ob = ObStep.welcome,
    this.wp = 0,
    this.obAcct = ObAccountStep.pick,
    this.acctName,
    this.acctEmail,
    this.tosAgree = false,
    this.tosNudge = false,
    this.legalDoc = LegalDoc.none,
    this.obNameInput = '',
    this.obEmailInput = '',
    this.recConsent = false,
    this.pmMic = false,
    this.pmBt = false,
    this.pmNotif = false,
    this.obPin = 0,
    this.obBio = false,
    this.obYellow = kDefaultYellowWord,
    this.obRed = kDefaultRedWord,
    this.obVoice = 0,
    this.opq = PairSubStep.ask,
    this.inviteCopied = false,
    this.obResume = false,
  });

  /// Onboarding overlay active.
  final bool onboard;

  /// Current step.
  final ObStep ob;

  /// Welcome carousel page 0–4.
  final int wp;

  /// Account sub-step.
  final ObAccountStep obAcct;

  /// Account identity from sign-in or the email form.
  final String? acctName;
  final String? acctEmail;

  /// Terms & Privacy accepted (required to continue).
  final bool tosAgree;

  /// Highlighted nudge after trying to continue without agreeing.
  final bool tosNudge;

  /// Legal viewer.
  final LegalDoc legalDoc;

  /// Email sign-up form fields.
  final String obNameInput;
  final String obEmailInput;

  /// Recording-consent checkbox on the "how" step (required for perms).
  final bool recConsent;

  /// Permission grants — mic + bluetooth required, notifications optional.
  final bool pmMic;
  final bool pmBt;
  final bool pmNotif;

  /// Onboarding PIN digit count (0–4).
  final int obPin;

  /// Biometric unlock enabled at onboarding.
  final bool obBio;

  /// Chosen yellow / red words.
  final String obYellow;
  final String obRed;

  /// Voice-enrollment recordings captured (0–3).
  final int obVoice;

  /// Pair-step sub-state.
  final PairSubStep opq;

  /// "Copied" toast for the invite link (1800 ms).
  final bool inviteCopied;

  /// Pairing was launched from onboarding; resume onboarding after.
  final bool obResume;

  OnboardingState copyWith({
    final bool? onboard,
    final ObStep? ob,
    final int? wp,
    final ObAccountStep? obAcct,
    final String? acctName,
    final String? acctEmail,
    final bool? tosAgree,
    final bool? tosNudge,
    final LegalDoc? legalDoc,
    final String? obNameInput,
    final String? obEmailInput,
    final bool? recConsent,
    final bool? pmMic,
    final bool? pmBt,
    final bool? pmNotif,
    final int? obPin,
    final bool? obBio,
    final String? obYellow,
    final String? obRed,
    final int? obVoice,
    final PairSubStep? opq,
    final bool? inviteCopied,
    final bool? obResume,
  }) => OnboardingState(
    onboard: onboard ?? this.onboard,
    ob: ob ?? this.ob,
    wp: wp ?? this.wp,
    obAcct: obAcct ?? this.obAcct,
    acctName: acctName ?? this.acctName,
    acctEmail: acctEmail ?? this.acctEmail,
    tosAgree: tosAgree ?? this.tosAgree,
    tosNudge: tosNudge ?? this.tosNudge,
    legalDoc: legalDoc ?? this.legalDoc,
    obNameInput: obNameInput ?? this.obNameInput,
    obEmailInput: obEmailInput ?? this.obEmailInput,
    recConsent: recConsent ?? this.recConsent,
    pmMic: pmMic ?? this.pmMic,
    pmBt: pmBt ?? this.pmBt,
    pmNotif: pmNotif ?? this.pmNotif,
    obPin: obPin ?? this.obPin,
    obBio: obBio ?? this.obBio,
    obYellow: obYellow ?? this.obYellow,
    obRed: obRed ?? this.obRed,
    obVoice: obVoice ?? this.obVoice,
    opq: opq ?? this.opq,
    inviteCopied: inviteCopied ?? this.inviteCopied,
    obResume: obResume ?? this.obResume,
  );

  @override
  List<Object?> get props => <Object?>[
    onboard,
    ob,
    wp,
    obAcct,
    acctName,
    acctEmail,
    tosAgree,
    tosNudge,
    legalDoc,
    obNameInput,
    obEmailInput,
    recConsent,
    pmMic,
    pmBt,
    pmNotif,
    obPin,
    obBio,
    obYellow,
    obRed,
    obVoice,
    opq,
    inviteCopied,
    obResume,
  ];
}
