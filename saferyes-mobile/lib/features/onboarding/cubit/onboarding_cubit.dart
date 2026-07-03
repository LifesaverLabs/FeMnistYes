// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_copy.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';

/// A snapshot of the couple's plan situation, provided by PartnershipCubit
/// at the composition root (kept as a seam so tests can vary it freely).
typedef PlanSnapshot = ({PlanRole plan, bool paired, bool trialActive});

/// Provides the current [PlanSnapshot].
typedef PlanSnapshotProvider = PlanSnapshot Function();

/// Builds timers — injectable so tests fire them manually.
typedef TimerFactory =
    Timer Function(Duration duration, void Function() callback);

Timer _realTimer(final Duration duration, final void Function() callback) =>
    Timer(duration, callback);

/// The invite-copied toast duration (spec 07 §2.5).
const Duration kInviteCopiedDuration = Duration(milliseconds: 1800);

/// Onboarding / first-run step machine (spec 07 §4.17, spec 06 §3).
///
/// Identity facts live in [IdentityCubit]; plan facts live in
/// PartnershipCubit and are read through the injected [PlanSnapshotProvider].
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({
    required final IdentityCubit identity,
    final PlanSnapshotProvider? planSnapshot,
    final TimerFactory? timerFactory,
    final String storeName = 'the App Store',
  }) : _identity = identity,
       _planSnapshot =
           planSnapshot ??
           (() => (plan: PlanRole.primary, paired: true, trialActive: false)),
       _timerFactory = timerFactory ?? _realTimer,
       _storeName = storeName,
       super(const OnboardingState());

  /// Welcome carousel page count.
  static const int wpTotal = 5;

  static final RegExp _emailRe = RegExp(r'.+@.+\..+');

  final IdentityCubit _identity;
  final PlanSnapshotProvider _planSnapshot;
  final TimerFactory _timerFactory;
  final String _storeName;
  Timer? _inviteTimer;

  @override
  Future<void> close() {
    _inviteTimer?.cancel();
    return super.close();
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────

  void obStart() =>
      emit(state.copyWith(onboard: true, ob: ObStep.welcome, wp: 0));

  void obFinish() => emit(state.copyWith(onboard: false, ob: ObStep.welcome));

  /// Progress dots span the setup steps account…trial.
  bool get obShowProg =>
      state.ob.index >= ObStep.account.index &&
      state.ob.index <= ObStep.trial.index;

  // ── Welcome carousel (spec 06 §3.1) ────────────────────────────────────

  void wpBack() {
    if (state.wp > 0) {
      emit(state.copyWith(wp: state.wp - 1));
    }
  }

  void wpNext() {
    if (state.wp >= wpTotal - 1) {
      emit(state.copyWith(ob: ObStep.account));
    } else {
      emit(state.copyWith(wp: state.wp + 1));
    }
  }

  void wpSkip() => emit(state.copyWith(ob: ObStep.account));

  String get wpBtnLabel =>
      state.wp >= wpTotal - 1 ? kWpBtnGetStarted : kWpBtnNext;

  // ── Account step (spec 06 §3.2) ────────────────────────────────────────

  void tosToggle() =>
      emit(state.copyWith(tosAgree: !state.tosAgree, tosNudge: false));

  void _signIn(final String name, final String email) {
    if (!state.tosAgree) {
      emit(state.copyWith(tosNudge: true));
      return;
    }
    emit(
      state.copyWith(
        acctName: name,
        acctEmail: email,
        obAcct: ObAccountStep.identity,
      ),
    );
  }

  void obAcctApple() => _signIn(kDemoName, kDemoAppleEmail);

  void obAcctGoogle() => _signIn(kDemoName, kDemoGoogleEmail);

  /// Same ToS guard as provider sign-in.
  void obAcctEmailOpen() {
    if (!state.tosAgree) {
      emit(state.copyWith(tosNudge: true));
      return;
    }
    emit(state.copyWith(obAcct: ObAccountStep.email));
  }

  void obAcctEmailBack() => emit(state.copyWith(obAcct: ObAccountStep.pick));

  void obNameChanged(final String value) =>
      emit(state.copyWith(obNameInput: value));

  void obEmailChanged(final String value) =>
      emit(state.copyWith(obEmailInput: value));

  /// Trimmed name length > 1 AND email matches `/.+@.+\..+/`.
  bool get obEmailReady =>
      state.obNameInput.trim().length > 1 &&
      _emailRe.hasMatch(state.obEmailInput);

  void obAcctEmailDone() {
    if (!obEmailReady) {
      return;
    }
    emit(
      state.copyWith(
        acctName: state.obNameInput.trim(),
        acctEmail: state.obEmailInput.trim(),
        obAcct: ObAccountStep.identity,
      ),
    );
  }

  /// Display fallback (spec 07 §1.2).
  String get acctName => state.acctName ?? kDemoName;

  // ── Legal viewer ───────────────────────────────────────────────────────

  void legalOpenTos() => emit(state.copyWith(legalDoc: LegalDoc.tos));

  void legalOpenPrivacy() => emit(state.copyWith(legalDoc: LegalDoc.privacy));

  void legalClose() => emit(state.copyWith(legalDoc: LegalDoc.none));

  String get legalTitle =>
      state.legalDoc == LegalDoc.privacy ? kLegalTitlePrivacy : kLegalTitleTos;

  // ── Identity sub-step (delegates to IdentityCubit) ─────────────────────

  /// Gate: DOB parses, state + sex set, and not under 14 (hard block).
  bool get idReady => _identity.idReady;

  /// `'Too young for Safer Yes'` when under 14, else `'Continue'`.
  String get obIdBtnLabel => _identity.idContinueLabel;

  void obIdContinue() {
    if (!idReady) {
      return;
    }
    emit(state.copyWith(ob: ObStep.how));
  }

  // ── How step (recording-consent gate) ──────────────────────────────────

  void recConsentToggle() =>
      emit(state.copyWith(recConsent: !state.recConsent));

  void obToPerms() {
    if (!state.recConsent) {
      return;
    }
    emit(state.copyWith(ob: ObStep.perms));
  }

  // ── Perms step ─────────────────────────────────────────────────────────

  void pmMicTap() => emit(state.copyWith(pmMic: true));

  void pmBtTap() => emit(state.copyWith(pmBt: true));

  void pmNotifTap() => emit(state.copyWith(pmNotif: true));

  /// Mic AND bluetooth granted — notifications optional. The prototype only
  /// dims the Continue button; [obToLock] itself is unguarded to match.
  bool get permsReady => state.pmMic && state.pmBt;

  void obToLock() => emit(state.copyWith(ob: ObStep.lock));

  // ── Lock step (PIN + biometrics opt-in) ────────────────────────────────

  void obPinDigit() {
    if (state.obPin < 4) {
      emit(state.copyWith(obPin: state.obPin + 1));
    }
  }

  void obPinBackspace() {
    if (state.obPin > 0) {
      emit(state.copyWith(obPin: state.obPin - 1));
    }
  }

  bool get obPinSet => state.obPin >= 4;

  void obBioTap() => emit(state.copyWith(obBio: true));

  String get obBioSub => state.obBio ? kLockBioSubOn : kLockBioSubOff;

  void obToWords() => emit(state.copyWith(ob: ObStep.words));

  // ── Words step ─────────────────────────────────────────────────────────

  void setYellowWord(final String word) => emit(state.copyWith(obYellow: word));

  void setRedWord(final String word) => emit(state.copyWith(obRed: word));

  void obToVoice() => emit(state.copyWith(ob: ObStep.voice));

  // ── Voice step ─────────────────────────────────────────────────────────

  void obVoiceRec() {
    if (state.obVoice < 3) {
      emit(state.copyWith(obVoice: state.obVoice + 1));
    }
  }

  bool get obVoiceDone => state.obVoice >= 3;

  String get obVoicePhrase => switch (state.obVoice) {
    0 => kVoicePhraseFirst,
    1 => '“${state.obYellow}”',
    2 => '“${state.obRed}”',
    _ => kVoicePhraseDone,
  };

  String get obVoiceBtnLabel {
    if (obVoiceDone) {
      return kVoiceBtnReady;
    }
    return state.obVoice == 0 ? kVoiceBtnHold : kVoiceBtnNext;
  }

  // ── Pair step (spec 06 §3.8) ───────────────────────────────────────────

  void obToPair() =>
      emit(state.copyWith(ob: ObStep.pair, opq: PairSubStep.ask));

  void opqSetHas() => emit(state.copyWith(opq: PairSubStep.has));

  void opqSetNeeds() => emit(state.copyWith(opq: PairSubStep.needs));

  void opqBack() => emit(state.copyWith(opq: PairSubStep.ask));

  /// Drops into the real pairing flow (QR); resume onboarding after.
  PairLaunch obPairQr() {
    emit(state.copyWith(onboard: false, obResume: true));
    return PairLaunch.qr;
  }

  /// Drops into the real pairing flow (bump); resume onboarding after.
  PairLaunch obPairBump() {
    emit(state.copyWith(onboard: false, obResume: true));
    return PairLaunch.bump;
  }

  /// Re-enters onboarding after the pairing flow finishes
  /// (PartnershipCubit's resume outcomes decide [needsTrial]).
  void resumeFromPairing({required final bool needsTrial}) => emit(
    state.copyWith(
      onboard: true,
      ob: needsTrial ? ObStep.trial : ObStep.done,
      obResume: false,
    ),
  );

  /// Share fallback: the invite link was copied — show the toast for 1800 ms.
  void showInviteCopiedToast() {
    _inviteTimer?.cancel();
    emit(state.copyWith(inviteCopied: true));
    _inviteTimer = _timerFactory(kInviteCopiedDuration, () {
      if (!isClosed) {
        emit(state.copyWith(inviteCopied: false));
      }
    });
  }

  // ── Trial step (spec 06 §3.9) ──────────────────────────────────────────

  PlanSnapshot get _snap => _planSnapshot();

  /// A plan still needs to be started.
  bool get trialNeeded =>
      _snap.plan == PlanRole.none || _snap.plan == PlanRole.lapsed;

  bool get trialPlanSecondary => _snap.plan == PlanRole.secondary;

  bool get trialPlanChoose => trialNeeded;

  bool get trialPlanHave => _snap.plan == PlanRole.primary;

  bool get trialShowPartnerOpt => _snap.paired && trialNeeded;

  String get trialFinePrintText => trialFinePrint(_storeName);

  void obToTrial() =>
      emit(state.copyWith(ob: trialNeeded ? ObStep.trial : ObStep.done));

  /// Subscribe — caller applies [TrialChoice.subscribe] to PartnershipCubit
  /// (`startTrialAsPrimary`).
  TrialChoice obTrialSubscribe() {
    emit(state.copyWith(ob: ObStep.done));
    return TrialChoice.subscribe;
  }

  /// The partner subscribes instead — caller applies `becomeSecondary`.
  TrialChoice obTrialPartner() {
    emit(state.copyWith(ob: ObStep.done));
    return TrialChoice.partnerCovers;
  }

  TrialChoice obTrialContinue() {
    emit(state.copyWith(ob: ObStep.done));
    return TrialChoice.keep;
  }

  // ── Done step (spec 06 §3.10) ──────────────────────────────────────────

  String get obDoneTrialLine {
    if (_snap.plan == PlanRole.secondary) {
      return kDoneTrialLineSecondary;
    }
    return _snap.trialActive ? kDoneTrialLineTrial : kDoneTrialLineActive;
  }

  // ── Sign out (spec 07 §4.17 `soConfirm`, biometric-gated upstream) ─────

  /// Signing out restarts onboarding at the welcome carousel.
  void restartAfterSignOut() =>
      emit(state.copyWith(onboard: true, ob: ObStep.welcome, wp: 0));
}
