// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/repositories/safeword_words.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/flic/flic_button_service.dart';
import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/data/services/listening/safeword_trial_service.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_script.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_service.dart';
import 'package:saferyes/data/services/listening_service.dart'
    show SafewordKind;
import 'package:saferyes/features/profile/cubit/profile_copy.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';

/// Profile sub-screens, preferences, feedback, account edits, delete-account,
/// safeword practice/change, voice re-record, bystander button, and voice
/// check (spec 07 §4.18, spec 04).
///
/// When a [SettingsStore] is supplied, the durable preferences (language,
/// coach, morning-after time, drill, notifications), privacy toggles
/// (research sharing, crash reports) and account pronouns are hydrated on
/// construction and persisted on change. Transient UI/nav fields (screen,
/// sheets, editors, delete flags, feedback, flows) are never stored. With no
/// store the cubit runs purely in-memory.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    final SettingsStore? store,
    final FlicButtonService? flicButton,
    final VoiceEnrollmentService? voiceEnrollment,
    final SafewordTrialService? safewordTrial,
    final Future<void> Function()? onDeleteAccount,
    final Future<bool> Function(String subject, String body)? sendFeedback,
    final Clock clock = const SystemClock(),
  }) : _store = store,
       _onDeleteAccount = onDeleteAccount,
       _sendFeedback = sendFeedback,
       _clock = clock,
       _flic = flicButton,
       _voiceEnrollment = voiceEnrollment,
       _safewordTrial = safewordTrial,
       super(const ProfileState()) {
    if (store != null) {
      _hydrate(store);
    }
    // A real button surfaces asynchronously from the BLE scan — advance the
    // pairing flow to "found" when it does.
    _flicSub = flicButton?.discovered.listen(_onButtonDiscovered);
  }

  final SettingsStore? _store;

  /// Real voiceprint re-enrolment (the same capture + enrol pipeline the
  /// onboarding voice step uses); `null` keeps the simulated counter.
  final VoiceEnrollmentService? _voiceEnrollment;
  final List<String> _reRecordSamples = <String>[];

  /// The live safeword speak-check; `null` simulates an instant pass (demo /
  /// widget tests). Changed words only take effect after each new word
  /// passes a trial, and the voice check runs a real probe through it.
  final SafewordTrialService? _safewordTrial;

  /// The REAL account deletion (AccountEraser at the composition root):
  /// wipes the encrypted DB, voiceprints, every keychain secret, and revokes
  /// the cloud identity. `null` keeps the prototype's state-only flip
  /// (demo / widget tests).
  final Future<void> Function()? _onDeleteAccount;

  /// Delivers feedback for real (mailto composer at the composition root);
  /// `null` keeps the prototype's sent-flag flip (demo / widget tests).
  final Future<bool> Function(String subject, String body)? _sendFeedback;

  final Clock _clock;

  /// When the last voice check PASSED on this phone (persisted) — drives the
  /// real verified-N-days-ago status lines.
  DateTime? _voiceCheckPassedAt;

  static const String _keyVoiceCheckPassedAt = 'voiceCheck.lastPassedAt';

  /// The real Flic seam; `null` on the demo path (widget tests) where the
  /// bystander flow is fully simulated.
  final FlicButtonService? _flic;
  StreamSubscription<FlicButtonRef>? _flicSub;

  static const String _keyPrefLanguage = 'profile.prefLanguage';
  static const String _keyPrefCoach = 'profile.prefCoach';
  static const String _keyPrefMorningAfterTime = 'profile.prefMorningAfterTime';
  static const String _keyPrefDrill = 'profile.prefDrill';
  static const String _keyPrefNotifications = 'profile.prefNotifications';
  static const String _keyResearchSharing = 'profile.researchSharing';
  static const String _keyCrashReports = 'profile.crashReports';
  static const String _keyAccountPronouns = 'profile.accountPronouns';

  Future<void> _hydrate(final SettingsStore store) async {
    final int prefLanguage = await store.getInt(
      _keyPrefLanguage,
      fallback: state.prefLanguage,
    );
    final int prefCoach = await store.getInt(
      _keyPrefCoach,
      fallback: state.prefCoach,
    );
    final int prefMorningAfterTime = await store.getInt(
      _keyPrefMorningAfterTime,
      fallback: state.prefMorningAfterTime,
    );
    final int prefDrill = await store.getInt(
      _keyPrefDrill,
      fallback: state.prefDrill,
    );
    final int prefNotifications = await store.getInt(
      _keyPrefNotifications,
      fallback: state.prefNotifications,
    );
    final bool researchSharing = await store.getBool(
      _keyResearchSharing,
      fallback: state.researchSharing,
    );
    final bool crashReports = await store.getBool(
      _keyCrashReports,
      fallback: state.crashOn,
    );
    final String accountPronouns =
        await store.getString(_keyAccountPronouns) ?? state.accountPronouns;
    final ({String yellow, String red}) words = await SafewordWordsStore(
      store,
    ).load();
    final String? checkedAt = await store.getString(_keyVoiceCheckPassedAt);
    if (isClosed) {
      return;
    }
    _voiceCheckPassedAt = checkedAt == null
        ? null
        : DateTime.tryParse(checkedAt);
    emit(
      state.copyWith(
        changeWordsYellow: words.yellow,
        changeWordsRed: words.red,
        prefLanguage: prefLanguage,
        prefCoach: prefCoach,
        prefMorningAfterTime: prefMorningAfterTime,
        prefDrill: prefDrill,
        prefNotifications: prefNotifications,
        researchSharing: researchSharing,
        crashReports: crashReports,
        accountPronouns: accountPronouns,
      ),
    );
  }

  // ── Sub-screen router ──────────────────────────────────────────────────

  void goToScreen(final ProfileScreen screen) =>
      emit(state.copyWith(screen: screen));

  /// Closing also resets the feedback form (spec 07 §4.18).
  void closeScreen() => emit(
    state.copyWith(
      screen: ProfileScreen.none,
      feedbackSent: false,
      feedbackCategory: '',
      feedbackText: '',
    ),
  );

  // ── Privacy toggles ────────────────────────────────────────────────────

  void researchSharingTap() {
    emit(state.copyWith(researchSharing: !state.researchSharing));
    _store?.setBool(_keyResearchSharing, value: state.researchSharing);
  }

  /// Crash reports default ON — `null` is treated as true.
  void crashReportsTap() {
    emit(state.copyWith(crashReports: !state.crashOn));
    _store?.setBool(_keyCrashReports, value: state.crashOn);
  }

  // ── Feedback ───────────────────────────────────────────────────────────

  void feedbackCategoryTap(final String category) =>
      emit(state.copyWith(feedbackCategory: category));

  void feedbackTextChanged(final String value) =>
      emit(state.copyWith(feedbackText: value));

  /// Send enabled only when a category is chosen AND text length > 2.
  bool get feedbackSendReady =>
      state.feedbackCategory.isNotEmpty && state.feedbackText.length > 2;

  /// Sends the feedback for real when a sender is injected (mailto
  /// composer on device); the demo keeps the sent-flag flip. The sent state
  /// only flips when the composer actually opened.
  Future<void> feedbackSend() async {
    if (!feedbackSendReady) {
      return;
    }
    final Future<bool> Function(String, String)? send = _sendFeedback;
    if (send == null) {
      emit(state.copyWith(feedbackSent: true));
      return;
    }
    final bool sent = await send(
      'Safer Yes feedback — ${state.feedbackCategory}',
      state.feedbackText,
    );
    if (!isClosed && sent) {
      emit(state.copyWith(feedbackSent: true));
    }
  }

  // ── Preference cycling (index + 1 mod options) ─────────────────────────

  void prefLanguageTap() {
    emit(
      state.copyWith(
        prefLanguage: (state.prefLanguage + 1) % kPrefLanguage.length,
      ),
    );
    _store?.setInt(_keyPrefLanguage, state.prefLanguage);
  }

  void prefCoachTap() {
    emit(state.copyWith(prefCoach: (state.prefCoach + 1) % kPrefCoach.length));
    _store?.setInt(_keyPrefCoach, state.prefCoach);
  }

  void prefMorningAfterTimeTap() {
    emit(
      state.copyWith(
        prefMorningAfterTime:
            (state.prefMorningAfterTime + 1) % kPrefMorningAfterTime.length,
      ),
    );
    _store?.setInt(_keyPrefMorningAfterTime, state.prefMorningAfterTime);
  }

  void prefDrillTap() {
    emit(state.copyWith(prefDrill: (state.prefDrill + 1) % kPrefDrill.length));
    _store?.setInt(_keyPrefDrill, state.prefDrill);
  }

  void prefNotificationsTap() {
    emit(
      state.copyWith(
        prefNotifications:
            (state.prefNotifications + 1) % kPrefNotifications.length,
      ),
    );
    _store?.setInt(_keyPrefNotifications, state.prefNotifications);
  }

  String get prefLanguageValue => kPrefLanguage[state.prefLanguage];
  String get prefCoachValue => kPrefCoach[state.prefCoach];
  String get prefMorningAfterTimeValue =>
      kPrefMorningAfterTime[state.prefMorningAfterTime];
  String get prefDrillValue => kPrefDrill[state.prefDrill];
  String get prefNotificationsValue =>
      kPrefNotifications[state.prefNotifications];

  // ── Account edits ──────────────────────────────────────────────────────

  /// First char of the trimmed name, uppercased; fallback `'J'`.
  String get accountInitial {
    final String trimmed = state.accountName.trim();
    return trimmed.isEmpty ? kAccountInitialFallback : trimmed[0].toUpperCase();
  }

  /// Avatar background color for the current index.
  int get accountAvatarColor => kAvatarColors[state.avatarColorIndex];

  void accountPhotoNext() => emit(
    state.copyWith(
      avatarColorIndex: (state.avatarColorIndex + 1) % kAvatarColors.length,
    ),
  );

  void editOpenName() => emit(
    state.copyWith(editField: EditField.name, editDraft: state.accountName),
  );

  void editOpenPronouns() => emit(
    state.copyWith(
      editField: EditField.pronouns,
      editDraft: state.accountPronouns,
    ),
  );

  void editClose() =>
      emit(state.copyWith(editField: EditField.none, editDraft: null));

  void editChanged(final String value) =>
      emit(state.copyWith(editDraft: value));

  bool get editSaveReady => (state.editDraft ?? '').trim().isNotEmpty;

  void editSave() {
    final String trimmed = (state.editDraft ?? '').trim();
    if (trimmed.isEmpty) {
      return;
    }
    if (state.editField == EditField.name) {
      emit(
        state.copyWith(
          accountName: trimmed,
          editField: EditField.none,
          editDraft: null,
        ),
      );
    } else {
      emit(
        state.copyWith(
          accountPronouns: trimmed,
          editField: EditField.none,
          editDraft: null,
        ),
      );
      _store?.setString(_keyAccountPronouns, state.accountPronouns);
    }
  }

  // ── Delete account (two-step; confirm is biometric-gated upstream) ─────

  void openDelete() =>
      emit(state.copyWith(deleteOpen: true, deleteArmed: false));

  void closeDelete() =>
      emit(state.copyWith(deleteOpen: false, deleteArmed: false));

  void armDelete() => emit(state.copyWith(deleteArmed: true));

  /// Only ever run as the biometric gate's success callback. With a real
  /// eraser this ACTUALLY deletes everything (DB, voiceprints, keychain,
  /// cloud identity) before showing the done state.
  Future<void> confirmDelete() async {
    final Future<void> Function()? erase = _onDeleteAccount;
    if (erase != null) {
      await erase();
    }
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(deleteOpen: false, deleteArmed: false, deleteDone: true),
    );
  }

  // ── Practice safewords ─────────────────────────────────────────────────

  void practiceOpen() => emit(state.copyWith(practiceStep: PracticeStep.red));

  void practiceHeardRed() =>
      emit(state.copyWith(practiceStep: PracticeStep.yellow));

  void practiceHeardYellow() =>
      emit(state.copyWith(practiceStep: PracticeStep.done));

  void practiceClose() => emit(state.copyWith(practiceStep: PracticeStep.none));

  // ── Change safewords ───────────────────────────────────────────────────

  void changeWordsOpen() =>
      emit(state.copyWith(changeWordsStep: ChangeWordsStep.edit));

  void changeWordsClose() =>
      emit(state.copyWith(changeWordsStep: ChangeWordsStep.none));

  void changeWordsRedChanged(final String value) =>
      emit(state.copyWith(changeWordsRed: value));

  void changeWordsYellowChanged(final String value) =>
      emit(state.copyWith(changeWordsYellow: value));

  /// Ready when each word is still unset (default applies) or length > 1.
  bool get changeWordsReady =>
      _changeWordOk(state.changeWordsRed) &&
      _changeWordOk(state.changeWordsYellow);

  static bool _changeWordOk(final String? word) =>
      word == null || word.length > 1;

  /// Ready words move to the mandatory speak-check: each NEW word must be
  /// heard by the ASR and attributed to this user before it takes effect.
  /// With no trial service (demo / widget tests) the check passes silently
  /// and the words persist right away.
  Future<void> changeWordsSave() async {
    if (!changeWordsReady) {
      return;
    }
    if (_safewordTrial == null) {
      await _confirmChangedWords();
      return;
    }
    emit(
      state.copyWith(
        changeWordsStep: ChangeWordsStep.check,
        changeWordsYellowChecked: false,
        changeWordsRedChecked: false,
        changeWordsChecking: false,
        changeWordsCheckOutcome: null,
      ),
    );
  }

  /// Which new word the next trial targets — yellow first, then red.
  SafewordKind get changeWordsCheckTargetKind => state.changeWordsYellowChecked
      ? SafewordKind.red
      : SafewordKind.yellow;

  String get changeWordsCheckTargetWord =>
      changeWordsCheckTargetKind == SafewordKind.yellow
      ? state.changeWordsYellowEffective
      : state.changeWordsRedEffective;

  bool get changeWordsCheckDone =>
      state.changeWordsYellowChecked && state.changeWordsRedChecked;

  int get changeWordsCheckPassedCount =>
      (state.changeWordsYellowChecked ? 1 : 0) +
      (state.changeWordsRedChecked ? 1 : 0);

  /// Runs one live trial for the current target word.
  Future<void> changeWordsCheckSpeak() async {
    if (changeWordsCheckDone || state.changeWordsChecking) {
      return;
    }
    final SafewordTrialService? trial = _safewordTrial;
    final SafewordKind target = changeWordsCheckTargetKind;
    if (trial == null) {
      await _applyChangeWordsOutcome(SafewordTrialOutcome.passed, target);
      return;
    }
    emit(
      state.copyWith(changeWordsChecking: true, changeWordsCheckOutcome: null),
    );
    final SafewordTrialOutcome outcome = await trial.run(
      yellowWord: state.changeWordsYellowEffective,
      redWord: state.changeWordsRedEffective,
      expectKind: target,
    );
    if (isClosed) {
      return;
    }
    await _applyChangeWordsOutcome(outcome, target);
  }

  Future<void> _applyChangeWordsOutcome(
    final SafewordTrialOutcome outcome,
    final SafewordKind target,
  ) async {
    switch (outcome) {
      case SafewordTrialOutcome.passed:
        emit(
          state.copyWith(
            changeWordsChecking: false,
            changeWordsCheckOutcome: null,
            changeWordsYellowChecked:
                state.changeWordsYellowChecked ||
                target == SafewordKind.yellow,
            changeWordsRedChecked:
                state.changeWordsRedChecked || target == SafewordKind.red,
          ),
        );
        if (changeWordsCheckDone) {
          await _confirmChangedWords();
        }
      case SafewordTrialOutcome.cancelled:
        emit(
          state.copyWith(
            changeWordsChecking: false,
            changeWordsCheckOutcome: null,
          ),
        );
      case SafewordTrialOutcome.notHeard:
      case SafewordTrialOutcome.notYourVoice:
      case SafewordTrialOutcome.unavailable:
        emit(
          state.copyWith(
            changeWordsChecking: false,
            changeWordsCheckOutcome: outcome,
          ),
        );
    }
  }

  /// Back to editing (a failed word gets changed, not forced through).
  Future<void> changeWordsCheckBack() async {
    await (_safewordTrial?.cancel() ?? Future<void>.value());
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
        changeWordsStep: ChangeWordsStep.edit,
        changeWordsYellowChecked: false,
        changeWordsRedChecked: false,
        changeWordsChecking: false,
        changeWordsCheckOutcome: null,
      ),
    );
  }

  /// Both new words proven — persist them as the CONFIRMED safewords the
  /// session listens for, and show the saved confirmation.
  Future<void> _confirmChangedWords() async {
    final SettingsStore? store = _store;
    if (store != null) {
      await SafewordWordsStore(store).save(
        yellow: state.changeWordsYellowEffective,
        red: state.changeWordsRedEffective,
      );
      if (isClosed) {
        return;
      }
    }
    emit(state.copyWith(changeWordsStep: ChangeWordsStep.saved));
  }

  String get changeWordsCheckFailText => switch (state
      .changeWordsCheckOutcome) {
    SafewordTrialOutcome.notYourVoice => kChangeWordsCheckFailNotYou,
    SafewordTrialOutcome.unavailable => kChangeWordsCheckFailUnavailable,
    _ => kChangeWordsCheckFailNotHeard,
  };

  /// Jump straight into practicing the (possibly new) words.
  void changeWordsPractice() => emit(
    state.copyWith(
      changeWordsStep: ChangeWordsStep.none,
      practiceStep: PracticeStep.red,
    ),
  );

  // ── Voice re-record (04 §13) ───────────────────────────────────────────

  void openReRecord() {
    _reRecordSamples.clear();
    emit(
      state.copyWith(
        reRecordOpen: true,
        reRecordCount: 0,
        reRecordBusy: false,
        reRecordFailed: false,
      ),
    );
  }

  void closeReRecord() {
    _reRecordSamples.clear();
    emit(
      state.copyWith(
        reRecordOpen: false,
        reRecordCount: 0,
        reRecordBusy: false,
        reRecordFailed: false,
      ),
    );
  }

  /// Captures one re-record phrase through the REAL enrolment pipeline; the
  /// third capture replaces the stored voiceprint (which also re-mirrors it
  /// to the partner over the couple link). With no service (demo / widget
  /// tests) it just steps the counter.
  Future<void> reRecordCapture() async {
    if (state.reRecordCount >= 3 || state.reRecordBusy) {
      return;
    }
    final VoiceEnrollmentService? service = _voiceEnrollment;
    if (service == null) {
      emit(state.copyWith(reRecordCount: state.reRecordCount + 1));
      return;
    }

    emit(state.copyWith(reRecordBusy: true, reRecordFailed: false));
    final String? path = await service.captureSample(
      duration: _reRecordPrompts[state.reRecordCount].capture,
    );
    if (isClosed) {
      return;
    }
    if (path == null) {
      emit(state.copyWith(reRecordBusy: false, reRecordFailed: true));
      return;
    }
    _reRecordSamples.add(path);
    final int captured = state.reRecordCount + 1;
    if (captured < 3) {
      emit(state.copyWith(reRecordBusy: false, reRecordCount: captured));
      return;
    }

    final bool ok = await service.enroll(List<String>.of(_reRecordSamples));
    if (isClosed) {
      return;
    }
    _reRecordSamples.clear();
    if (ok) {
      emit(state.copyWith(reRecordBusy: false, reRecordCount: captured));
    } else {
      // No usable speech — reset for a clean retry.
      emit(
        state.copyWith(
          reRecordBusy: false,
          reRecordCount: 0,
          reRecordFailed: true,
        ),
      );
    }
  }

  bool get reRecordDone =>
      state.reRecordCount >= 3 && !state.reRecordBusy && !state.reRecordFailed;

  /// The same three prompts onboarding uses — one script, one voiceprint.
  List<EnrollmentPrompt> get _reRecordPrompts => VoiceEnrollmentScript.prompts(
    yellowWord: state.changeWordsYellowEffective,
    redWord: state.changeWordsRedEffective,
  );

  String get reRecordPhrase => state.reRecordCount < _reRecordPrompts.length
      ? _reRecordPrompts[state.reRecordCount].text
      : kReRecordPhraseDone;

  String get reRecordButtonLabel {
    if (state.reRecordBusy) {
      return kReRecordButtonBusy;
    }
    if (state.reRecordFailed) {
      return kReRecordButtonRetry;
    }
    return state.reRecordCount == 0 ? kReRecordButtonHold : kReRecordButtonNext;
  }

  // ── Bystander button (Flic) ────────────────────────────────────────────

  void bystanderOpen() =>
      emit(state.copyWith(bystanderStep: BystanderStep.intro));

  /// Start pairing. With a real service, kick off the BLE scan and wait in
  /// `scanning` for [_onButtonDiscovered]; on the demo path (no service) jump
  /// straight to a simulated found button.
  void bystanderScan() {
    final FlicButtonService? service = _flic;
    if (service == null) {
      emit(state.copyWith(bystanderStep: BystanderStep.found));
      return;
    }
    emit(state.copyWith(bystanderStep: BystanderStep.scanning));
    unawaited(_startScan(service));
  }

  Future<void> _startScan(final FlicButtonService service) async {
    try {
      await service.scanAndPair();
    } on Object {
      // The scan couldn't start (Bluetooth off / permission denied). Drop back
      // to the intro so the user can retry rather than hang on "scanning".
      if (!isClosed && state.bystanderStep == BystanderStep.scanning) {
        emit(state.copyWith(bystanderStep: BystanderStep.intro));
      }
    }
  }

  /// A real button was found + paired — show it for confirmation. Ignored
  /// unless the pairing flow is actually on screen (guards against a background
  /// reconnect jumping the UI).
  void _onButtonDiscovered(final FlicButtonRef ref) {
    if (isClosed ||
        (state.bystanderStep != BystanderStep.scanning &&
            state.bystanderStep != BystanderStep.intro)) {
      return;
    }
    emit(
      state.copyWith(
        bystanderStep: BystanderStep.found,
        bystanderButtonId: _shortButtonId(ref.uuid),
      ),
    );
  }

  /// A short, human-readable tag from a Flic uuid (last 4 chars, e.g. `#A4F2`).
  static String _shortButtonId(final String uuid) {
    final String clean = uuid.replaceAll(RegExp('[^0-9A-Za-z]'), '');
    final String tail = clean.length >= 4
        ? clean.substring(clean.length - 4)
        : clean;
    return '#${tail.toUpperCase()}';
  }

  void bystanderConnect() => emit(
    state.copyWith(bystanderStep: BystanderStep.done, bystanderPaired: true),
  );

  void bystanderOrder() =>
      emit(state.copyWith(bystanderStep: BystanderStep.order));

  void bystanderPay() => emit(
    state.copyWith(
      bystanderStep: BystanderStep.ordered,
      bystanderOrdered: true,
    ),
  );

  void bystanderClose() => emit(
    state.copyWith(bystanderStep: BystanderStep.none, bystanderButtonId: null),
  );

  /// Bystander row sub copy (paired > ordered > off).
  String get bystanderRowSub {
    if (state.bystanderPaired) {
      return kBystanderRowOn;
    }
    return state.bystanderOrdered ? kBystanderRowOrdered : kBystanderRowOff;
  }

  // ── Voice check ────────────────────────────────────────────────────────

  void voiceCheckOpen() =>
      emit(state.copyWith(voiceCheckStep: VoiceCheckStep.menu));

  void voiceCheckTest() => emit(
    state.copyWith(
      voiceCheckStep: VoiceCheckStep.test,
      voiceCheckRunning: false,
      voiceCheckOutcome: null,
    ),
  );

  /// Runs the REAL check: a live trial over the confirmed safewords — the
  /// listener must hear the red word and the voiceprint must match this
  /// user. With no trial service (demo / widget tests) it just passes, which
  /// replaces the prototype's "Simulate the check" affordance.
  Future<void> voiceCheckRun() async {
    if (state.voiceCheckRunning) {
      return;
    }
    final SafewordTrialService? trial = _safewordTrial;
    if (trial == null) {
      emit(
        state.copyWith(
          voiceCheckStep: VoiceCheckStep.result,
          voiceCheckFresh: true,
          voiceCheckPassed: true,
          voiceCheckOutcome: null,
        ),
      );
      return;
    }
    emit(state.copyWith(voiceCheckRunning: true, voiceCheckOutcome: null));
    final SafewordTrialOutcome outcome = await trial.run(
      yellowWord: state.changeWordsYellowEffective,
      redWord: state.changeWordsRedEffective,
      expectKind: SafewordKind.red,
      listenFor: const Duration(seconds: 20),
    );
    if (isClosed) {
      return;
    }
    if (outcome == SafewordTrialOutcome.cancelled) {
      emit(state.copyWith(voiceCheckRunning: false));
      return;
    }
    final bool passed = outcome == SafewordTrialOutcome.passed;
    if (passed) {
      _voiceCheckPassedAt = _clock.now();
      unawaited(
        _store?.setString(
              _keyVoiceCheckPassedAt,
              _voiceCheckPassedAt!.toIso8601String(),
            ) ??
            Future<void>.value(),
      );
    }
    emit(
      state.copyWith(
        voiceCheckRunning: false,
        voiceCheckStep: VoiceCheckStep.result,
        voiceCheckPassed: passed,
        voiceCheckFresh: passed || state.voiceCheckFresh,
        voiceCheckOutcome: passed ? null : outcome,
      ),
    );
  }

  void voiceCheckBackMenu() {
    unawaited(_safewordTrial?.cancel());
    emit(
      state.copyWith(
        voiceCheckStep: VoiceCheckStep.menu,
        voiceCheckRunning: false,
      ),
    );
  }

  void voiceCheckClose() {
    unawaited(_safewordTrial?.cancel());
    emit(
      state.copyWith(
        voiceCheckStep: VoiceCheckStep.none,
        voiceCheckRunning: false,
      ),
    );
  }

  /// REAL verified-when line (replaces the prototype's fixed '3 days ago'):
  /// derived from the persisted last-passed-check time.
  String get voiceCheckStatusLine {
    final String? ago = _voiceCheckAgo;
    return ago == null
        ? 'Not verified yet — run a check'
        : 'Verified $ago · strong match';
  }

  String get voiceCheckRowSub {
    final String? ago = _voiceCheckAgo;
    return ago == null
        ? 'Your voice — not verified yet'
        : 'Your voice, verified $ago';
  }

  String? get _voiceCheckAgo {
    final DateTime? at = _voiceCheckPassedAt;
    if (at == null) {
      // Demo (no store): a pass this session still reads as fresh.
      return state.voiceCheckFresh ? 'just now' : null;
    }
    final Duration elapsed = _clock.now().difference(at);
    if (elapsed < const Duration(hours: 1)) {
      return 'just now';
    }
    if (elapsed < const Duration(hours: 48)) {
      return '${elapsed.inHours} hours ago';
    }
    return '${elapsed.inDays} days ago';
  }

  /// Why the last real check failed, for the result screen.
  String get voiceCheckFailText => switch (state.voiceCheckOutcome) {
    SafewordTrialOutcome.notYourVoice => kVoiceCheckFailNotYou,
    SafewordTrialOutcome.unavailable => kVoiceCheckFailUnavailable,
    _ => kVoiceCheckFailNotHeard,
  };

  @override
  Future<void> close() {
    unawaited(_flicSub?.cancel());
    unawaited(_safewordTrial?.cancel());
    return super.close();
  }
}
