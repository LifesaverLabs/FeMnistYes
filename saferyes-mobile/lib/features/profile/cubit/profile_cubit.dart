// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/flic/flic_button_service.dart';
import 'package:saferyes/data/services/flic/flic_config.dart';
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
  ProfileCubit({final SettingsStore? store, final FlicButtonService? flicButton})
    : _store = store,
      _flic = flicButton,
      super(const ProfileState()) {
    if (store != null) {
      _hydrate(store);
    }
    // A real button surfaces asynchronously from the BLE scan — advance the
    // pairing flow to "found" when it does.
    _flicSub = flicButton?.discovered.listen(_onButtonDiscovered);
  }

  final SettingsStore? _store;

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
    if (isClosed) {
      return;
    }
    emit(
      state.copyWith(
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

  void feedbackSend() {
    if (!feedbackSendReady) {
      return;
    }
    emit(state.copyWith(feedbackSent: true));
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
  String get prefNotificationsValue => kPrefNotifications[state.prefNotifications];

  // ── Account edits ──────────────────────────────────────────────────────

  /// First char of the trimmed name, uppercased; fallback `'J'`.
  String get accountInitial {
    final String trimmed = state.accountName.trim();
    return trimmed.isEmpty
        ? kAccountInitialFallback
        : trimmed[0].toUpperCase();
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

  /// Only ever run as the biometric gate's success callback.
  void confirmDelete() => emit(
    state.copyWith(deleteOpen: false, deleteArmed: false, deleteDone: true),
  );

  // ── Practice safewords ─────────────────────────────────────────────────

  void practiceOpen() =>
      emit(state.copyWith(practiceStep: PracticeStep.red));

  void practiceHeardRed() =>
      emit(state.copyWith(practiceStep: PracticeStep.yellow));

  void practiceHeardYellow() =>
      emit(state.copyWith(practiceStep: PracticeStep.done));

  void practiceClose() =>
      emit(state.copyWith(practiceStep: PracticeStep.none));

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

  void changeWordsSave() {
    if (!changeWordsReady) {
      return;
    }
    emit(state.copyWith(changeWordsStep: ChangeWordsStep.saved));
  }

  /// Jump straight into practicing the (possibly new) words.
  void changeWordsPractice() => emit(
    state.copyWith(
      changeWordsStep: ChangeWordsStep.none,
      practiceStep: PracticeStep.red,
    ),
  );

  // ── Voice re-record (04 §13) ───────────────────────────────────────────

  void openReRecord() =>
      emit(state.copyWith(reRecordOpen: true, reRecordCount: 0));

  void closeReRecord() =>
      emit(state.copyWith(reRecordOpen: false, reRecordCount: 0));

  void reRecordCapture() {
    if (state.reRecordCount < 3) {
      emit(state.copyWith(reRecordCount: state.reRecordCount + 1));
    }
  }

  bool get reRecordDone => state.reRecordCount >= 3;

  String get reRecordPhrase => switch (state.reRecordCount) {
    0 => kReRecordPhraseFirst,
    1 => '“${state.changeWordsYellowEffective}”',
    2 => '“${state.changeWordsRedEffective}”',
    _ => kReRecordPhraseDone,
  };

  String get reRecordButtonLabel =>
      state.reRecordCount == 0 ? kReRecordButtonHold : kReRecordButtonNext;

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

  void voiceCheckTest() =>
      emit(state.copyWith(voiceCheckStep: VoiceCheckStep.test));

  void voiceCheckResult() => emit(
    state.copyWith(
      voiceCheckStep: VoiceCheckStep.result,
      voiceCheckFresh: true,
    ),
  );

  void voiceCheckBackMenu() =>
      emit(state.copyWith(voiceCheckStep: VoiceCheckStep.menu));

  void voiceCheckClose() =>
      emit(state.copyWith(voiceCheckStep: VoiceCheckStep.none));

  String get voiceCheckStatusLine =>
      state.voiceCheckFresh ? kVoiceCheckStatusFresh : kVoiceCheckStatusStale;

  String get voiceCheckRowSub =>
      state.voiceCheckFresh ? kVoiceCheckRowFresh : kVoiceCheckRowStale;

  @override
  Future<void> close() {
    unawaited(_flicSub?.cancel());
    return super.close();
  }
}
