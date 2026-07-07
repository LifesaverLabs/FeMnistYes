// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';
import 'package:saferyes/data/repositories/settings_store.dart'
    show SettingsStore;
import 'package:saferyes/data/services/listening/safeword_trial_service.dart'
    show SafewordTrialOutcome;

import 'package:saferyes/features/onboarding/cubit/onboarding_copy.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_host.dart'
    show OnboardingHost;

/// Onboarding step machine order (spec 07 §4.17 `OB_STEPS`).
enum OnboardingStep {
  welcome,
  account,
  how,
  perms,
  lock,
  words,
  voice,
  check,
  pair,
  trial,
  done,
}

/// Account sub-step.
enum OnboardingAccountStep { pick, email, identity }

/// Legal document viewer.
enum LegalDoc { none, tos, privacy }

/// Pair-step sub-state.
enum PairSubStep { ask, has, needs }

/// Which real pairing flow an onboarding pair option launches.
enum PairLaunch { qr, bump }

/// The user's choice on the trial gate — the caller applies it to
/// PartnershipCubit (`startTrialAsPrimary` / `becomeSecondary`).
enum TrialChoice { subscribe, partnerCovers, keep }

const Object _unsetOutcome = Object();

/// Onboarding / first-run state (spec 07 §1.2 "Onboarding / first run").
class OnboardingState extends Equatable {
  const OnboardingState({
    this.onboard = false,
    this.step = OnboardingStep.welcome,
    this.welcomePage = 0,
    this.accountStep = OnboardingAccountStep.pick,
    this.accountName,
    this.accountEmail,
    this.termsAgreed = false,
    this.legalDoc = LegalDoc.none,
    this.nameInput = '',
    this.emailInput = '',
    this.recordingAcknowledged = false,
    this.permissionMic = false,
    this.permissionBluetooth = false,
    this.permissionNotif = false,
    this.pinDigits = 0,
    this.biometricEnabled = false,
    this.yellowWord = kDefaultYellowWord,
    this.redWord = kDefaultRedWord,
    this.voiceRecordings = 0,
    this.voiceRecording = false,
    this.voiceEnrolling = false,
    this.voiceEnrollFailed = false,
    this.checkYellowPassed = false,
    this.checkRedPassed = false,
    this.checkListening = false,
    this.checkOutcome,
    this.pairSubStep = PairSubStep.ask,
    this.inviteUrl,
    this.pendingInviteCode,
    this.inviteCopied = false,
    this.resumeAfterPairing = false,
    this.pendingTrialChoice,
    this.pendingPairLaunch,
    this.hydrated = false,
    this.completed = false,
  });

  /// Onboarding overlay active.
  final bool onboard;

  /// Current step.
  final OnboardingStep step;

  /// Welcome carousel page 0–4.
  final int welcomePage;

  /// Account sub-step.
  final OnboardingAccountStep accountStep;

  /// Account identity from sign-in or the email form.
  final String? accountName;
  final String? accountEmail;

  /// Terms & Privacy accepted — recorded when the user proceeds past the account
  /// pick screen (a provider sign-in or the email form). This IS the
  /// conflict-recording consent; the screen discloses that proceeding agrees.
  final bool termsAgreed;

  /// Legal viewer.
  final LegalDoc legalDoc;

  /// Email sign-up form fields.
  final String nameInput;
  final String emailInput;

  /// Acknowledgement on the "how" step that the user understands Safer Yes
  /// records around a yellow/red safeword. This is NOT a separate consent —
  /// consent to conflict recording is a strict, always-present requirement of
  /// the general Terms & Conditions and Privacy Policy the user already
  /// accepted at the account step; this is a deliberate "I understand" gate
  /// before continuing (see `docs/sealed_recording_sync.md`).
  final bool recordingAcknowledged;

  /// Permission grants — mic + bluetooth required, notifications optional.
  final bool permissionMic;
  final bool permissionBluetooth;
  final bool permissionNotif;

  /// Onboarding PIN digit count (0–4).
  final int pinDigits;

  /// Biometric unlock enabled at onboarding.
  final bool biometricEnabled;

  /// Chosen yellow / red words.
  final String yellowWord;
  final String redWord;

  /// Voice-enrollment recordings captured (0–3).
  final int voiceRecordings;

  /// A prompt is being recorded right now (mic live).
  final bool voiceRecording;

  /// The captured samples are being turned into the stored voiceprint.
  final bool voiceEnrolling;

  /// Enrolment finished but produced no usable voiceprint (too short/quiet) —
  /// the UI offers a re-record.
  final bool voiceEnrollFailed;

  /// The mandatory safeword speak-check (check step): each chosen word must
  /// be spoken aloud, heard by the ASR, AND attributed to this user by the
  /// voiceprint before the words are confirmed. Yellow is checked first,
  /// then red; both true unlocks continue.
  final bool checkYellowPassed;
  final bool checkRedPassed;

  /// A speak-check trial is live right now (mic listening).
  final bool checkListening;

  /// How the LAST trial ended — null before the first attempt and while one
  /// is running; [SafewordTrialOutcome.passed] clears to null on advance.
  final SafewordTrialOutcome? checkOutcome;

  /// Pair-step sub-state.
  final PairSubStep pairSubStep;

  /// This user's real personalized invite URL, loaded from the injected
  /// `InviteService` when the "needs the app" sub-step opens; null until
  /// then (and always null in demo / tests, which show the prototype's
  /// placeholder link).
  final String? inviteUrl;

  /// An invite code RECEIVED via a deep link (`/j/<CODE>` opened with the
  /// app installed) — this user is the invited partner. The pair step shows
  /// it so they know the invite landed; pairing itself stays face-to-face.
  final String? pendingInviteCode;

  /// "Copied" toast for the invite link (1800 ms).
  final bool inviteCopied;

  /// Pairing was launched from onboarding; resume onboarding after.
  final bool resumeAfterPairing;

  /// The trial-gate choice the user just made (subscribe / partner-covers /
  /// keep), latched here so [OnboardingHost] can apply it to the ambient
  /// PartnershipCubit (`startTrialAsPrimary` / `becomeSecondary`). Null until a
  /// choice is made; a one-shot signal — the host reacts to each change.
  final TrialChoice? pendingTrialChoice;

  /// Which real pairing flow the onboarding pair step launched (qr / bump),
  /// latched so the first-run gate can open the matching pairing sub-screen.
  final PairLaunch? pendingPairLaunch;

  /// The persisted onboarding state has been loaded (device only; stays false
  /// in the demo / tests, which run without a [SettingsStore]).
  final bool hydrated;

  /// Onboarding has been completed at least once on this install. Persisted;
  /// the first-run gate shows onboarding until this is true.
  final bool completed;

  OnboardingState copyWith({
    final bool? onboard,
    final OnboardingStep? step,
    final int? welcomePage,
    final OnboardingAccountStep? accountStep,
    final String? accountName,
    final String? accountEmail,
    final bool? termsAgreed,
    final LegalDoc? legalDoc,
    final String? nameInput,
    final String? emailInput,
    final bool? recordingAcknowledged,
    final bool? permissionMic,
    final bool? permissionBluetooth,
    final bool? permissionNotif,
    final int? pinDigits,
    final bool? biometricEnabled,
    final String? yellowWord,
    final String? redWord,
    final int? voiceRecordings,
    final bool? voiceRecording,
    final bool? voiceEnrolling,
    final bool? voiceEnrollFailed,
    final bool? checkYellowPassed,
    final bool? checkRedPassed,
    final bool? checkListening,
    final Object? checkOutcome = _unsetOutcome,
    final PairSubStep? pairSubStep,
    final String? inviteUrl,
    final String? pendingInviteCode,
    final bool? inviteCopied,
    final bool? resumeAfterPairing,
    final TrialChoice? pendingTrialChoice,
    final PairLaunch? pendingPairLaunch,
    final bool? hydrated,
    final bool? completed,
  }) => OnboardingState(
    onboard: onboard ?? this.onboard,
    step: step ?? this.step,
    welcomePage: welcomePage ?? this.welcomePage,
    accountStep: accountStep ?? this.accountStep,
    accountName: accountName ?? this.accountName,
    accountEmail: accountEmail ?? this.accountEmail,
    termsAgreed: termsAgreed ?? this.termsAgreed,
    legalDoc: legalDoc ?? this.legalDoc,
    nameInput: nameInput ?? this.nameInput,
    emailInput: emailInput ?? this.emailInput,
    recordingAcknowledged: recordingAcknowledged ?? this.recordingAcknowledged,
    permissionMic: permissionMic ?? this.permissionMic,
    permissionBluetooth: permissionBluetooth ?? this.permissionBluetooth,
    permissionNotif: permissionNotif ?? this.permissionNotif,
    pinDigits: pinDigits ?? this.pinDigits,
    biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    yellowWord: yellowWord ?? this.yellowWord,
    redWord: redWord ?? this.redWord,
    voiceRecordings: voiceRecordings ?? this.voiceRecordings,
    voiceRecording: voiceRecording ?? this.voiceRecording,
    voiceEnrolling: voiceEnrolling ?? this.voiceEnrolling,
    voiceEnrollFailed: voiceEnrollFailed ?? this.voiceEnrollFailed,
    checkYellowPassed: checkYellowPassed ?? this.checkYellowPassed,
    checkRedPassed: checkRedPassed ?? this.checkRedPassed,
    checkListening: checkListening ?? this.checkListening,
    checkOutcome: identical(checkOutcome, _unsetOutcome)
        ? this.checkOutcome
        : checkOutcome as SafewordTrialOutcome?,
    pairSubStep: pairSubStep ?? this.pairSubStep,
    inviteUrl: inviteUrl ?? this.inviteUrl,
    pendingInviteCode: pendingInviteCode ?? this.pendingInviteCode,
    inviteCopied: inviteCopied ?? this.inviteCopied,
    resumeAfterPairing: resumeAfterPairing ?? this.resumeAfterPairing,
    pendingTrialChoice: pendingTrialChoice ?? this.pendingTrialChoice,
    pendingPairLaunch: pendingPairLaunch ?? this.pendingPairLaunch,
    hydrated: hydrated ?? this.hydrated,
    completed: completed ?? this.completed,
  );

  /// The durable in-progress fields, for resuming onboarding after the app is
  /// backgrounded and the OS kills the process. Transient UI (legal viewer,
  /// live-recording flags, toasts, one-shot latches) is deliberately excluded —
  /// it should reset on relaunch. Enums are stored by name (stable across
  /// reordering). See `OnboardingCubit` hydrate/persist.
  Map<String, Object?> toProgressJson() => <String, Object?>{
    'step': step.name,
    'welcomePage': welcomePage,
    'accountStep': accountStep.name,
    'accountName': accountName,
    'accountEmail': accountEmail,
    'termsAgreed': termsAgreed,
    'nameInput': nameInput,
    'emailInput': emailInput,
    'recordingAcknowledged': recordingAcknowledged,
    'permissionMic': permissionMic,
    'permissionBluetooth': permissionBluetooth,
    'permissionNotif': permissionNotif,
    'pinDigits': pinDigits,
    'biometricEnabled': biometricEnabled,
    'yellowWord': yellowWord,
    'redWord': redWord,
    'voiceRecordings': voiceRecordings,
    'checkYellowPassed': checkYellowPassed,
    'checkRedPassed': checkRedPassed,
    'pairSubStep': pairSubStep.name,
    'pendingInviteCode': pendingInviteCode,
  };

  @override
  List<Object?> get props => <Object?>[
    onboard,
    step,
    welcomePage,
    accountStep,
    accountName,
    accountEmail,
    termsAgreed,
    legalDoc,
    nameInput,
    emailInput,
    recordingAcknowledged,
    permissionMic,
    permissionBluetooth,
    permissionNotif,
    pinDigits,
    biometricEnabled,
    yellowWord,
    redWord,
    voiceRecordings,
    voiceRecording,
    voiceEnrolling,
    voiceEnrollFailed,
    checkYellowPassed,
    checkRedPassed,
    checkListening,
    checkOutcome,
    pairSubStep,
    inviteUrl,
    pendingInviteCode,
    inviteCopied,
    resumeAfterPairing,
    pendingTrialChoice,
    pendingPairLaunch,
    hydrated,
    completed,
  ];
}
