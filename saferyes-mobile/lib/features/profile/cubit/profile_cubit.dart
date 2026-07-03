// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';

import 'package:saferyes/features/profile/cubit/profile_copy.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';

/// Profile sub-screens, preferences, feedback, account edits, delete-account,
/// safeword practice/change, voice re-record, bystander button, and voice
/// check (spec 07 §4.18, spec 04).
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(const ProfileState());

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

  void researchSharingTap() =>
      emit(state.copyWith(researchSharing: !state.researchSharing));

  /// Crash reports default ON — `null` is treated as true.
  void crashReportsTap() => emit(state.copyWith(crashReports: !state.crashOn));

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

  void prefLanguageTap() => emit(
    state.copyWith(prefLanguage: (state.prefLanguage + 1) % kPrefLanguage.length),
  );

  void prefCoachTap() =>
      emit(state.copyWith(prefCoach: (state.prefCoach + 1) % kPrefCoach.length));

  void prefMorningAfterTimeTap() => emit(
    state.copyWith(
      prefMorningAfterTime:
          (state.prefMorningAfterTime + 1) % kPrefMorningAfterTime.length,
    ),
  );

  void prefDrillTap() =>
      emit(state.copyWith(prefDrill: (state.prefDrill + 1) % kPrefDrill.length));

  void prefNotificationsTap() => emit(
    state.copyWith(
      prefNotifications: (state.prefNotifications + 1) % kPrefNotifications.length,
    ),
  );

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

  void bystanderScan() =>
      emit(state.copyWith(bystanderStep: BystanderStep.found));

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

  void bystanderClose() =>
      emit(state.copyWith(bystanderStep: BystanderStep.none));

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
}
