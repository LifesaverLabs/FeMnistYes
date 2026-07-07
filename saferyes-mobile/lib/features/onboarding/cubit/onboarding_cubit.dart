// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';

import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:saferyes/data/services/listening/safeword_trial_service.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_script.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_service.dart';
import 'package:saferyes/data/services/listening_service.dart'
    show SafewordKind;
import 'package:saferyes/data/services/pairing/invite_service.dart';
import 'package:saferyes/data/services/permissions/permission_service.dart';
import 'package:saferyes/data/services/security/biometric_authenticator.dart';
import 'package:saferyes/data/services/security/pin_store.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_copy.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_state.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_host.dart'
    show OnboardingHost;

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
    final AuthService? authService,
    final PlanSnapshotProvider? planSnapshot,
    final TimerFactory? timerFactory,
    final String storeName = 'the App Store',
    final SettingsStore? store,
    final PermissionService? permissions,
    final BiometricAuthenticator? biometric,
    final VoiceEnrollmentService? voiceEnrollment,
    final SafewordTrialService? safewordTrial,
    final InviteService? invite,
    final PinStore? pins,
    this.onTermsAccepted,
  }) : _identity = identity,
       _pins = pins,
       _permissions = permissions,
       _biometric = biometric,
       _voiceEnrollment = voiceEnrollment,
       _safewordTrial = safewordTrial,
       _invite = invite,
       _authService = authService ?? LocalAuthService(),
       _planSnapshot =
           planSnapshot ??
           (() => (plan: PlanRole.primary, paired: true, trialActive: false)),
       _timerFactory = timerFactory ?? _realTimer,
       _storeName = storeName,
       _store = store,
       super(const OnboardingState()) {
    if (_store != null) {
      unawaited(_hydrate());
    }
  }

  /// Persisted-completion key. Once onboarding finishes, the first-run gate
  /// stops showing it on subsequent launches.
  static const String _kCompleted = 'onboarding.completed';

  /// Persisted in-progress snapshot ([OnboardingState.toProgressJson]), so a
  /// backgrounded-then-killed app resumes onboarding where it left off.
  static const String _kProgress = 'onboarding.progress';

  /// Loads persisted state on device. If onboarding was completed, stays on the
  /// app shell. Otherwise it resumes at the saved in-progress position (a
  /// backgrounded app the OS killed mid-onboarding), or starts at welcome on a
  /// true first run. No-op in the demo / tests (no [SettingsStore]).
  Future<void> _hydrate() async {
    final bool done = await _store!.getBool(_kCompleted);
    if (isClosed) {
      return;
    }
    if (done) {
      emit(state.copyWith(hydrated: true, completed: true, onboard: false));
      return;
    }
    final String? saved = await _store.getString(_kProgress);
    if (isClosed) {
      return;
    }
    OnboardingState resumed = state.copyWith(
      hydrated: true,
      completed: false,
      onboard: true,
      step: OnboardingStep.welcome,
      welcomePage: 0,
    );
    if (saved != null) {
      try {
        final Object? decoded = jsonDecode(saved);
        if (decoded is Map<String, Object?>) {
          resumed = _applyProgress(resumed, decoded);
        }
      } on FormatException {
        // Corrupt snapshot — fall back to a fresh welcome start.
      }
    }
    emit(resumed);
    if (resumed.step == OnboardingStep.pair &&
        resumed.pairSubStep == PairSubStep.needs) {
      _ensureInviteUrl();
    }
  }

  /// Restores the durable progress fields from a persisted snapshot onto [base].
  OnboardingState _applyProgress(
    final OnboardingState base,
    final Map<String, Object?> j,
  ) => base.copyWith(
    step: _byName(OnboardingStep.values, j['step'], OnboardingStep.welcome),
    welcomePage: (j['welcomePage'] as num?)?.toInt() ?? 0,
    accountStep: _byName(
      OnboardingAccountStep.values,
      j['accountStep'],
      OnboardingAccountStep.pick,
    ),
    accountName: j['accountName'] as String?,
    accountEmail: j['accountEmail'] as String?,
    termsAgreed: j['termsAgreed'] as bool? ?? false,
    nameInput: j['nameInput'] as String? ?? '',
    emailInput: j['emailInput'] as String? ?? '',
    recordingAcknowledged: j['recordingAcknowledged'] as bool? ?? false,
    permissionMic: j['permissionMic'] as bool? ?? false,
    permissionBluetooth: j['permissionBluetooth'] as bool? ?? false,
    permissionNotif: j['permissionNotif'] as bool? ?? false,
    pinDigits: (j['pinDigits'] as num?)?.toInt() ?? 0,
    biometricEnabled: j['biometricEnabled'] as bool? ?? false,
    yellowWord: j['yellowWord'] as String? ?? kDefaultYellowWord,
    redWord: j['redWord'] as String? ?? kDefaultRedWord,
    voiceRecordings: (j['voiceRecordings'] as num?)?.toInt() ?? 0,
    checkYellowPassed: j['checkYellowPassed'] as bool? ?? false,
    checkRedPassed: j['checkRedPassed'] as bool? ?? false,
    pairSubStep: _byName(PairSubStep.values, j['pairSubStep'], PairSubStep.ask),
    pendingInviteCode: j['pendingInviteCode'] as String?,
  );

  static T _byName<T extends Enum>(
    final List<T> values,
    final Object? name,
    final T fallback,
  ) {
    for (final T v in values) {
      if (v.name == name) {
        return v;
      }
    }
    return fallback;
  }

  /// Persists the in-progress snapshot after each change while onboarding is
  /// live (device only). Cleared on [finish].
  @override
  void onChange(final Change<OnboardingState> change) {
    super.onChange(change);
    final OnboardingState s = change.nextState;
    if (_store != null && s.hydrated && s.onboard && !s.completed) {
      unawaited(_store.setString(_kProgress, jsonEncode(s.toProgressJson())));
    }
  }

  /// Welcome carousel page count.
  static const int welcomePageCount = 5;

  static final RegExp _emailRe = RegExp(r'.+@.+\..+');

  final IdentityCubit _identity;
  final AuthService _authService;

  /// OS runtime-permission seam and biometric seam. Both are optional: `null`
  /// keeps the simulated demo/test behaviour (the grant just succeeds), while
  /// the composition root injects the real platform implementations so the OS
  /// prompts actually appear and their real result drives the step.
  final PermissionService? _permissions;
  final BiometricAuthenticator? _biometric;

  /// Voiceprint enrolment seam; `null` keeps the simulated counter (demo /
  /// tests). The captured sample paths accumulate here until the third, which
  /// triggers the real enrolment.
  final VoiceEnrollmentService? _voiceEnrollment;
  final List<String> _voiceSamples = <String>[];

  /// The live speak-check seam; `null` simulates an instant pass (demo /
  /// tests). The check step refuses to confirm the chosen safewords until a
  /// trial for EACH word reports [SafewordTrialOutcome.passed].
  final SafewordTrialService? _safewordTrial;

  /// The real partner-invite system; `null` keeps the prototype's placeholder
  /// link + copied-toast affordance (demo / tests).
  final InviteService? _invite;

  /// Real backup-PIN storage (salted hash in the keychain); `null` keeps the
  /// prototype's count-only lock step (demo / tests).
  final PinStore? _pins;
  final StringBuffer _pinInput = StringBuffer();
  final PlanSnapshotProvider _planSnapshot;
  final TimerFactory _timerFactory;
  final String _storeName;
  final SettingsStore? _store;
  Timer? _inviteTimer;

  /// Invoked when the user accepts the Terms & Conditions + Privacy Policy —
  /// which establishes their conflict-recording consent. The composition root
  /// wires this to persist the consent on device; null in tests/demo.
  final void Function()? onTermsAccepted;

  @override
  Future<void> close() {
    _inviteTimer?.cancel();
    unawaited(_safewordTrial?.cancel());
    return super.close();
  }

  // ── Lifecycle ──────────────────────────────────────────────────────────

  void start() => emit(
    state.copyWith(onboard: true, step: OnboardingStep.welcome, welcomePage: 0),
  );

  void finish() {
    // Persist completion so the first-run gate stops showing onboarding, and
    // drop the in-progress snapshot (no longer resuming).
    unawaited(
      _store?.setBool(_kCompleted, value: true) ?? Future<void>.value(),
    );
    unawaited(_store?.remove(_kProgress) ?? Future<void>.value());
    emit(
      state.copyWith(
        onboard: false,
        completed: true,
        step: OnboardingStep.welcome,
      ),
    );
  }

  /// Progress dots span the setup steps account…trial.
  bool get showProgress =>
      state.step.index >= OnboardingStep.account.index &&
      state.step.index <= OnboardingStep.trial.index;

  // ── Welcome carousel (spec 06 §3.1) ────────────────────────────────────

  void welcomeBack() {
    if (state.welcomePage > 0) {
      emit(state.copyWith(welcomePage: state.welcomePage - 1));
    }
  }

  void welcomeNext() {
    if (state.welcomePage >= welcomePageCount - 1) {
      emit(state.copyWith(step: OnboardingStep.account));
    } else {
      emit(state.copyWith(welcomePage: state.welcomePage + 1));
    }
  }

  void welcomeSkip() => emit(state.copyWith(step: OnboardingStep.account));

  String get welcomeButtonLabel => state.welcomePage >= welcomePageCount - 1
      ? kWelcomeBtnGetStarted
      : kWelcomeBtnNext;

  // ── Account step (spec 06 §3.2) ────────────────────────────────────────

  /// Records the T&C + Privacy Policy agreement — which IS the conflict-recording
  /// consent (a strict, always-present term). There is no separate checkbox:
  /// proceeding past the account "pick" screen (completing a provider sign-in or
  /// the email form) is the affirmative act, and the screen discloses this. Fires
  /// [onTermsAccepted] once, the first time consent is recorded.
  void _recordTermsAgreement() {
    if (state.termsAgreed) {
      return;
    }
    emit(state.copyWith(termsAgreed: true));
    onTermsAccepted?.call();
  }

  /// Runs a real provider sign-in through the injected [AuthService] (Firebase
  /// on device; local/fake in demo + tests). A non-null [AuthUser] records the
  /// terms agreement (proceeding = consent), adopts its name/email, and advances
  /// to the identity sub-step; a null result (the user cancelled the provider
  /// sheet) leaves the account step put and records nothing.
  Future<void> _providerSignIn(
    final Future<AuthUser?> Function() signIn,
  ) async {
    final AuthUser? user = await signIn();
    if (user == null) {
      return;
    }
    _recordTermsAgreement();
    emit(
      state.copyWith(
        accountName: user.name,
        accountEmail: user.email,
        accountStep: OnboardingAccountStep.identity,
      ),
    );
  }

  Future<void> accountApple() => _providerSignIn(_authService.signInWithApple);

  Future<void> accountGoogle() =>
      _providerSignIn(_authService.signInWithGoogle);

  /// Opens the email sub-form. Agreement is recorded when the form is completed
  /// (`accountEmailDone`), not on open — see the account screen's disclosure.
  void accountEmailOpen() =>
      emit(state.copyWith(accountStep: OnboardingAccountStep.email));

  void accountEmailBack() =>
      emit(state.copyWith(accountStep: OnboardingAccountStep.pick));

  void nameChanged(final String value) =>
      emit(state.copyWith(nameInput: value));

  void emailChanged(final String value) =>
      emit(state.copyWith(emailInput: value));

  /// Trimmed name length > 1 AND email matches `/.+@.+\..+/`.
  bool get emailReady =>
      state.nameInput.trim().length > 1 && _emailRe.hasMatch(state.emailInput);

  void accountEmailDone() {
    if (!emailReady) {
      return;
    }
    _recordTermsAgreement();
    emit(
      state.copyWith(
        accountName: state.nameInput.trim(),
        accountEmail: state.emailInput.trim(),
        accountStep: OnboardingAccountStep.identity,
      ),
    );
  }

  /// Display fallback (spec 07 §1.2).
  String get accountName => state.accountName ?? kDemoName;

  // ── Legal viewer ───────────────────────────────────────────────────────

  void legalOpenTos() => emit(state.copyWith(legalDoc: LegalDoc.tos));

  void legalOpenPrivacy() => emit(state.copyWith(legalDoc: LegalDoc.privacy));

  void legalClose() => emit(state.copyWith(legalDoc: LegalDoc.none));

  String get legalTitle =>
      state.legalDoc == LegalDoc.privacy ? kLegalTitlePrivacy : kLegalTitleTos;

  // ── Identity sub-step (delegates to IdentityCubit) ─────────────────────

  /// Gate: DOB parses, state + sex set, and not under 14 (hard block).
  bool get identityReady => _identity.identityReady;

  /// `'Too young for Safer Yes'` when under 14, else `'Continue'`.
  String get identityButtonLabel => _identity.identityContinueLabel;

  void identityContinue() {
    if (!identityReady) {
      return;
    }
    emit(state.copyWith(step: OnboardingStep.how));
  }

  // ── How step (recording acknowledgement) ───────────────────────────────

  /// Toggles the "I understand Safer Yes records around a safeword"
  /// acknowledgement. Consent itself was given via the mandatory T&C at the
  /// account step; this is an awareness gate, not a separate consent.
  void toggleRecordingAck() =>
      emit(state.copyWith(recordingAcknowledged: !state.recordingAcknowledged));

  void toPerms() {
    if (!state.recordingAcknowledged) {
      return;
    }
    emit(state.copyWith(step: OnboardingStep.perms));
  }

  // ── Perms step ─────────────────────────────────────────────────────────
  //
  // Each grant fires the real OS runtime-permission prompt through
  // [PermissionService] and reflects the ACTUAL result — a denied permission
  // leaves its row ungranted. With no service (demo / tests) the grant just
  // succeeds so the flow advances.

  Future<void> grantMic() async {
    final bool granted = await (_permissions?.requestMicrophone() ??
        Future<bool>.value(true));
    if (!isClosed) {
      emit(state.copyWith(permissionMic: granted));
    }
  }

  Future<void> grantBluetooth() async {
    final bool granted = await (_permissions?.requestBluetooth() ??
        Future<bool>.value(true));
    if (!isClosed) {
      emit(state.copyWith(permissionBluetooth: granted));
    }
  }

  Future<void> grantNotif() async {
    final bool granted = await (_permissions?.requestNotifications() ??
        Future<bool>.value(true));
    if (!isClosed) {
      emit(state.copyWith(permissionNotif: granted));
    }
  }

  /// Mic AND bluetooth granted — notifications optional. The prototype only
  /// dims the Continue button; [toLock] itself is unguarded to match.
  bool get permsReady => state.permissionMic && state.permissionBluetooth;

  void toLock() => emit(state.copyWith(step: OnboardingStep.lock));

  // ── Lock step (PIN + biometrics opt-in) ────────────────────────────────

  /// A lock-step keypad digit. The 4th digit — with a real [PinStore] —
  /// actually stores the backup PIN the biometric gate's fallback verifies
  /// against.
  void pinDigit(final String digit) {
    if (state.pinDigits < 4) {
      _pinInput.write(digit);
      final int n = state.pinDigits + 1;
      emit(state.copyWith(pinDigits: n));
      if (n >= 4) {
        final String pin = _pinInput.toString();
        _pinInput.clear();
        unawaited(_pins?.setPin(pin) ?? Future<void>.value());
      }
    }
  }

  void pinBackspace() {
    if (state.pinDigits > 0) {
      final String s = _pinInput.toString();
      _pinInput
        ..clear()
        ..write(s.isEmpty ? '' : s.substring(0, s.length - 1));
      emit(state.copyWith(pinDigits: state.pinDigits - 1));
    }
  }

  bool get pinSet => state.pinDigits >= 4;

  /// Enrol biometric unlock by actually running the OS Face ID / fingerprint
  /// prompt through [BiometricAuthenticator]; only a real confirmation flips it
  /// on (a cancel / no-biometrics-enrolled leaves it off). With no authenticator
  /// (demo / tests) it just turns on so the flow advances.
  Future<void> enableBiometric() async {
    final bool ok = await (_biometric?.authenticate(
          reason: kLockBioEnrollReason,
        ) ??
        Future<bool>.value(true));
    if (!isClosed) {
      emit(state.copyWith(biometricEnabled: ok));
    }
  }

  String get biometricSub =>
      state.biometricEnabled ? kLockBioSubOn : kLockBioSubOff;

  void toWords() => emit(state.copyWith(step: OnboardingStep.words));

  // ── Words step ─────────────────────────────────────────────────────────

  void setYellowWord(final String word) =>
      emit(state.copyWith(yellowWord: word));

  void setRedWord(final String word) => emit(state.copyWith(redWord: word));

  void toVoice() => emit(state.copyWith(step: OnboardingStep.voice));

  // ── Voice step ─────────────────────────────────────────────────────────

  /// Capture one enrolment prompt. With a real [VoiceEnrollmentService] this
  /// records the mic to a WAV; the third capture enrols all three into the
  /// couple's stored voiceprint. With no service (demo / tests) it just steps
  /// the counter. Ignores taps while a capture / enrol is already running.
  Future<void> recordVoice() async {
    if (state.voiceRecordings >= 3 ||
        state.voiceRecording ||
        state.voiceEnrolling) {
      return;
    }
    final VoiceEnrollmentService? service = _voiceEnrollment;
    if (service == null) {
      emit(state.copyWith(voiceRecordings: state.voiceRecordings + 1));
      return;
    }

    emit(state.copyWith(voiceRecording: true, voiceEnrollFailed: false));
    final String? path = await service.captureSample(
      duration: _voicePrompts[state.voiceRecordings].capture,
    );
    if (isClosed) {
      return;
    }
    if (path == null) {
      // No mic / capture failed — leave the count as-is so the user retries.
      emit(state.copyWith(voiceRecording: false, voiceEnrollFailed: true));
      return;
    }
    _voiceSamples.add(path);
    final int captured = state.voiceRecordings + 1;
    if (captured < 3) {
      emit(state.copyWith(voiceRecording: false, voiceRecordings: captured));
      return;
    }

    // Third prompt captured — enrol all three into the stored voiceprint.
    emit(
      state.copyWith(
        voiceRecording: false,
        voiceRecordings: captured,
        voiceEnrolling: true,
      ),
    );
    final bool ok = await service.enroll(List<String>.of(_voiceSamples));
    if (isClosed) {
      return;
    }
    if (ok) {
      emit(state.copyWith(voiceEnrolling: false));
    } else {
      // The recordings held no usable speech — reset for a clean re-record.
      _voiceSamples.clear();
      emit(
        state.copyWith(
          voiceEnrolling: false,
          voiceRecordings: 0,
          voiceEnrollFailed: true,
        ),
      );
    }
  }

  /// Enrolment finished: three captured and (with a real service) not mid-enrol
  /// and not failed.
  bool get voiceDone =>
      state.voiceRecordings >= 3 &&
      !state.voiceEnrolling &&
      !state.voiceEnrollFailed;

  /// The three enrollment prompts for the currently chosen words.
  List<EnrollmentPrompt> get _voicePrompts => VoiceEnrollmentScript.prompts(
    yellowWord: state.yellowWord,
    redWord: state.redWord,
  );

  String get voicePhrase => state.voiceRecordings < _voicePrompts.length
      ? _voicePrompts[state.voiceRecordings].text
      : kVoicePhraseDone;

  String get voiceButtonLabel {
    if (state.voiceRecording) {
      return kVoiceBtnRecording;
    }
    if (state.voiceEnrolling) {
      return kVoiceBtnSaving;
    }
    if (state.voiceEnrollFailed) {
      return kVoiceBtnRetry;
    }
    if (voiceDone) {
      return kVoiceBtnReady;
    }
    return state.voiceRecordings == 0 ? kVoiceBtnHold : kVoiceBtnNext;
  }

  /// The record button is disabled while a capture / enrol is in flight.
  bool get voiceBusy => state.voiceRecording || state.voiceEnrolling;

  // ── Check step: prove the safewords land ───────────────────────────────
  //
  // The mandatory gate between enrolment and pairing: each chosen word must
  // be spoken aloud and pass the live trial — the ASR heard it AND the
  // voiceprint matched this user — before the words are confirmed and
  // persisted. Words that can't pass are changed, not shipped.

  void toCheck() => emit(
    state.copyWith(
      step: OnboardingStep.check,
      checkListening: false,
      checkOutcome: null,
    ),
  );

  /// Which word the next trial targets — yellow first, then red.
  SafewordKind get checkTargetKind =>
      state.checkYellowPassed ? SafewordKind.red : SafewordKind.yellow;

  String get checkTargetWord => checkTargetKind == SafewordKind.yellow
      ? state.yellowWord
      : state.redWord;

  /// Both words proven — the confirm button unlocks.
  bool get checkDone => state.checkYellowPassed && state.checkRedPassed;

  /// Words checked so far (0–2), for the step's progress bars.
  int get checkPassedCount =>
      (state.checkYellowPassed ? 1 : 0) + (state.checkRedPassed ? 1 : 0);

  /// Runs one live trial for [checkTargetKind]. With no service (demo /
  /// tests) the trial just passes so the flow advances.
  Future<void> checkSpeak() async {
    if (checkDone || state.checkListening) {
      return;
    }
    final SafewordTrialService? trial = _safewordTrial;
    if (trial == null) {
      _applyTrialOutcome(SafewordTrialOutcome.passed, checkTargetKind);
      return;
    }
    final SafewordKind target = checkTargetKind;
    emit(state.copyWith(checkListening: true, checkOutcome: null));
    final SafewordTrialOutcome outcome = await trial.run(
      yellowWord: state.yellowWord,
      redWord: state.redWord,
      expectKind: target,
    );
    if (isClosed) {
      return;
    }
    _applyTrialOutcome(outcome, target);
  }

  void _applyTrialOutcome(
    final SafewordTrialOutcome outcome,
    final SafewordKind target,
  ) {
    switch (outcome) {
      case SafewordTrialOutcome.passed:
        emit(
          state.copyWith(
            checkListening: false,
            checkOutcome: null,
            checkYellowPassed:
                state.checkYellowPassed || target == SafewordKind.yellow,
            checkRedPassed:
                state.checkRedPassed || target == SafewordKind.red,
          ),
        );
      case SafewordTrialOutcome.cancelled:
        emit(state.copyWith(checkListening: false, checkOutcome: null));
      case SafewordTrialOutcome.notHeard:
      case SafewordTrialOutcome.notYourVoice:
      case SafewordTrialOutcome.unavailable:
        emit(state.copyWith(checkListening: false, checkOutcome: outcome));
    }
  }

  /// The word didn't land — go back and choose different words. The voice
  /// enrolment is reset too: its second and third prompts speak the chosen
  /// words, so new words need a fresh voiceprint.
  void checkPickNewWords() {
    _voiceSamples.clear();
    emit(
      state.copyWith(
        step: OnboardingStep.words,
        voiceRecordings: 0,
        voiceEnrollFailed: false,
        checkYellowPassed: false,
        checkRedPassed: false,
        checkListening: false,
        checkOutcome: null,
      ),
    );
  }

  /// The voice didn't match — keep the words, redo the voiceprint.
  void checkReRecordVoice() {
    _voiceSamples.clear();
    emit(
      state.copyWith(
        step: OnboardingStep.voice,
        voiceRecordings: 0,
        voiceEnrollFailed: false,
        checkYellowPassed: false,
        checkRedPassed: false,
        checkListening: false,
        checkOutcome: null,
      ),
    );
  }

  /// Both words proven: persist them as the couple's CONFIRMED safewords —
  /// the ones the live session will listen for — and move on to pairing.
  Future<void> checkConfirm() async {
    if (!checkDone) {
      return;
    }
    final SettingsStore? store = _store;
    if (store != null) {
      await SafewordWordsStore(
        store,
      ).save(yellow: state.yellowWord, red: state.redWord);
      if (isClosed) {
        return;
      }
    }
    toPair();
  }

  String get checkPhrase => checkDone
      ? kCheckPhraseDone
      : '“$checkTargetWord”';

  String get checkButtonLabel {
    if (state.checkListening) {
      return kCheckBtnListening;
    }
    if (checkDone) {
      return kCheckBtnConfirmed;
    }
    return state.checkOutcome == null ? kCheckBtnSpeak : kCheckBtnRetry;
  }

  /// The failure explainer under the button, or null when there is nothing
  /// to explain.
  String? get checkFailText => switch (state.checkOutcome) {
    SafewordTrialOutcome.notHeard => kCheckFailNotHeard,
    SafewordTrialOutcome.notYourVoice => kCheckFailNotYou,
    SafewordTrialOutcome.unavailable => kCheckFailUnavailable,
    _ => null,
  };

  // ── Pair step (spec 06 §3.8) ───────────────────────────────────────────

  void toPair() => emit(
    state.copyWith(step: OnboardingStep.pair, pairSubStep: PairSubStep.ask),
  );

  void pairHasPartner() => emit(state.copyWith(pairSubStep: PairSubStep.has));

  void pairNeedsPartner() {
    emit(state.copyWith(pairSubStep: PairSubStep.needs));
    _ensureInviteUrl();
  }

  /// Loads the personalized invite URL once. Called when the "needs the
  /// app" sub-step opens AND after hydration lands there directly (a
  /// background kill on that screen would otherwise resume showing the
  /// placeholder).
  void _ensureInviteUrl() {
    final InviteService? invite = _invite;
    if (invite == null || state.inviteUrl != null) {
      return;
    }
    unawaited(
      invite.inviteUrl(firstName: _firstName).then((final url) {
        if (!isClosed) {
          emit(state.copyWith(inviteUrl: url));
        }
      }),
    );
  }

  /// First name for the personalized invite (null before the account step).
  String? get _firstName =>
      state.accountName?.trim().split(RegExp(r'\s+')).first;

  /// Sends the real invite through the OS share sheet; with no service the
  /// demo keeps the prototype's copied-link toast (its state effect is the
  /// contract).
  Future<void> shareInvite() async {
    final InviteService? invite = _invite;
    if (invite == null) {
      showInviteCopiedToast();
      return;
    }
    await invite.shareInvite(firstName: _firstName);
  }

  /// A partner's invite code arrived via deep link (`/j/<CODE>` opened on
  /// a phone that already has the app) — remember it so the pair step can
  /// acknowledge the invite. Survives a background kill via the progress
  /// snapshot.
  void receiveInviteCode(final String code) =>
      emit(state.copyWith(pendingInviteCode: code));

  /// The invite link as shown in the UI (scheme stripped) — the real
  /// personalized one when loaded, the prototype placeholder otherwise.
  String get inviteLinkDisplay {
    final String? url = state.inviteUrl;
    return url == null ? kInviteLink : url.replaceFirst(RegExp('https?://'), '');
  }

  void pairBack() => emit(state.copyWith(pairSubStep: PairSubStep.ask));

  /// Drops into the real pairing flow (QR); resume onboarding after. The
  /// latched [OnboardingState.pendingPairLaunch] tells the gate which sub-screen
  /// to open.
  PairLaunch pairQr() {
    emit(
      state.copyWith(
        onboard: false,
        resumeAfterPairing: true,
        pendingPairLaunch: PairLaunch.qr,
      ),
    );
    return PairLaunch.qr;
  }

  /// Drops into the real pairing flow (bump); resume onboarding after.
  PairLaunch pairBump() {
    emit(
      state.copyWith(
        onboard: false,
        resumeAfterPairing: true,
        pendingPairLaunch: PairLaunch.bump,
      ),
    );
    return PairLaunch.bump;
  }

  /// Re-enters onboarding after the pairing flow finishes
  /// (PartnershipCubit's resume outcomes decide [needsTrial]).
  void resumeFromPairing({required final bool needsTrial}) => emit(
    state.copyWith(
      onboard: true,
      step: needsTrial ? OnboardingStep.trial : OnboardingStep.done,
      resumeAfterPairing: false,
    ),
  );

  /// Re-enters onboarding at the pair step after the user closed the real
  /// pairing flow WITHOUT linking. They can retry pairing or explicitly choose
  /// "pair later" ([toTrial]) — a cancelled attempt never silently skips ahead.
  void resumeToPairStep() => emit(
    state.copyWith(
      onboard: true,
      step: OnboardingStep.pair,
      pairSubStep: PairSubStep.ask,
      resumeAfterPairing: false,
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

  void toTrial() => emit(
    state.copyWith(
      step: trialNeeded ? OnboardingStep.trial : OnboardingStep.done,
    ),
  );

  /// Subscribe — latches [TrialChoice.subscribe] into state so [OnboardingHost]
  /// applies it to PartnershipCubit (`startTrialAsPrimary`).
  TrialChoice trialSubscribe() => _chooseTrial(TrialChoice.subscribe);

  /// The partner subscribes instead — the host applies `becomeSecondary`.
  TrialChoice trialPartner() => _chooseTrial(TrialChoice.partnerCovers);

  /// Keep the current plan (already covered/subscribed) — no purchase.
  TrialChoice trialContinue() => _chooseTrial(TrialChoice.keep);

  /// Advances to the done step and latches [choice] for [OnboardingHost] to
  /// apply to the ambient PartnershipCubit. Returns [choice] for callers/tests.
  TrialChoice _chooseTrial(final TrialChoice choice) {
    emit(state.copyWith(step: OnboardingStep.done, pendingTrialChoice: choice));
    return choice;
  }

  // ── Done step (spec 06 §3.10) ──────────────────────────────────────────

  String get doneTrialLine {
    if (_snap.plan == PlanRole.secondary) {
      return kDoneTrialLineSecondary;
    }
    return _snap.trialActive ? kDoneTrialLineTrial : kDoneTrialLineActive;
  }

  // ── Sign out (spec 07 §4.17 `soConfirm`, biometric-gated upstream) ─────

  /// Signing out REALLY signs out (revokes the auth session), then restarts
  /// onboarding at the welcome carousel. Clears the persisted completion
  /// flag so the first-run gate shows onboarding again. On-device data
  /// (consents, journal, voiceprints) deliberately stays — sign-out is not
  /// delete-account.
  void restartAfterSignOut() {
    unawaited(_authService.signOut());
    unawaited(
      _store?.setBool(_kCompleted, value: false) ?? Future<void>.value(),
    );
    emit(
      state.copyWith(
        onboard: true,
        completed: false,
        step: OnboardingStep.welcome,
        welcomePage: 0,
      ),
    );
  }
}
