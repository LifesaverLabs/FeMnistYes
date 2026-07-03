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

  void pfGo(final ProfileScreen screen) => emit(state.copyWith(pf: screen));

  /// Closing also resets the feedback form (spec 07 §4.18 `pfClose`).
  void pfClose() => emit(
    state.copyWith(
      pf: ProfileScreen.none,
      fbSent: false,
      fbCat: '',
      fbText: '',
    ),
  );

  // ── Privacy toggles ────────────────────────────────────────────────────

  void pcResearchTap() => emit(state.copyWith(pcResearch: !state.pcResearch));

  /// Crash reports default ON — `null` is treated as true.
  void pcCrashTap() => emit(state.copyWith(pcCrash: !state.crashOn));

  // ── Feedback ───────────────────────────────────────────────────────────

  void fbCatTap(final String cat) => emit(state.copyWith(fbCat: cat));

  void fbTextChanged(final String value) => emit(state.copyWith(fbText: value));

  /// Send enabled only when a category is chosen AND text length > 2.
  bool get fbSendReady => state.fbCat.isNotEmpty && state.fbText.length > 2;

  void fbSend() {
    if (!fbSendReady) {
      return;
    }
    emit(state.copyWith(fbSent: true));
  }

  // ── Preference cycling (index + 1 mod options) ─────────────────────────

  void prLangTap() =>
      emit(state.copyWith(prLang: (state.prLang + 1) % kPrefLang.length));

  void prCoachTap() =>
      emit(state.copyWith(prCoach: (state.prCoach + 1) % kPrefCoach.length));

  void prMaTimeTap() =>
      emit(state.copyWith(prMaTime: (state.prMaTime + 1) % kPrefMaTime.length));

  void prDrillTap() =>
      emit(state.copyWith(prDrill: (state.prDrill + 1) % kPrefDrill.length));

  void prNotifTap() =>
      emit(state.copyWith(prNotif: (state.prNotif + 1) % kPrefNotif.length));

  String get prLangVal => kPrefLang[state.prLang];
  String get prCoachVal => kPrefCoach[state.prCoach];
  String get prMaTimeVal => kPrefMaTime[state.prMaTime];
  String get prDrillVal => kPrefDrill[state.prDrill];
  String get prNotifVal => kPrefNotif[state.prNotif];

  // ── Account edits ──────────────────────────────────────────────────────

  /// First char of the trimmed name, uppercased; fallback `'J'`.
  String get acctInitial {
    final String t = state.acctName.trim();
    return t.isEmpty ? kAcctInitialFallback : t[0].toUpperCase();
  }

  /// Avatar background color for the current index.
  int get acctAvColor => kAvatarColors[state.avIdx];

  void acctPhotoNext() =>
      emit(state.copyWith(avIdx: (state.avIdx + 1) % kAvatarColors.length));

  void edOpenName() =>
      emit(state.copyWith(edField: EditField.name, edDraft: state.acctName));

  void edOpenPro() =>
      emit(state.copyWith(edField: EditField.pronouns, edDraft: state.acctPro));

  void edClose() =>
      emit(state.copyWith(edField: EditField.none, edDraft: null));

  void edChanged(final String value) => emit(state.copyWith(edDraft: value));

  bool get edSaveReady => (state.edDraft ?? '').trim().isNotEmpty;

  void edSave() {
    final String t = (state.edDraft ?? '').trim();
    if (t.isEmpty) {
      return;
    }
    if (state.edField == EditField.name) {
      emit(state.copyWith(acctName: t, edField: EditField.none, edDraft: null));
    } else {
      emit(state.copyWith(acctPro: t, edField: EditField.none, edDraft: null));
    }
  }

  // ── Delete account (two-step; confirm is biometric-gated upstream) ─────

  void delOpenFn() => emit(state.copyWith(delOpen: true, delArmed: false));

  void delClose() => emit(state.copyWith(delOpen: false, delArmed: false));

  void delArm() => emit(state.copyWith(delArmed: true));

  /// Only ever run as the biometric gate's success callback.
  void delConfirm() =>
      emit(state.copyWith(delOpen: false, delArmed: false, delDone: true));

  // ── Practice safewords (`pw`) ──────────────────────────────────────────

  void pwOpen() => emit(state.copyWith(pw: PracticeStep.red));

  void pwHeardRed() => emit(state.copyWith(pw: PracticeStep.yellow));

  void pwHeardYellow() => emit(state.copyWith(pw: PracticeStep.done));

  void pwClose() => emit(state.copyWith(pw: PracticeStep.none));

  // ── Change safewords (`cw`) ────────────────────────────────────────────

  void cwOpen() => emit(state.copyWith(cw: ChangeWordsStep.edit));

  void cwClose() => emit(state.copyWith(cw: ChangeWordsStep.none));

  void cwRedChanged(final String value) => emit(state.copyWith(cwRed: value));

  void cwYellowChanged(final String value) =>
      emit(state.copyWith(cwYellow: value));

  /// Ready when each word is still unset (default applies) or length > 1.
  bool get cwReady => _cwWordOk(state.cwRed) && _cwWordOk(state.cwYellow);

  static bool _cwWordOk(final String? word) => word == null || word.length > 1;

  void cwSave() {
    if (!cwReady) {
      return;
    }
    emit(state.copyWith(cw: ChangeWordsStep.saved));
  }

  /// Jump straight into practicing the (possibly new) words.
  void cwPractice() =>
      emit(state.copyWith(cw: ChangeWordsStep.none, pw: PracticeStep.red));

  // ── Voice re-record (04 §13) ───────────────────────────────────────────

  void rrOpenFn() => emit(state.copyWith(rrOpen: true, rrVoice: 0));

  void rrClose() => emit(state.copyWith(rrOpen: false, rrVoice: 0));

  void rrRec() {
    if (state.rrVoice < 3) {
      emit(state.copyWith(rrVoice: state.rrVoice + 1));
    }
  }

  bool get rrDone => state.rrVoice >= 3;

  String get rrPhrase => switch (state.rrVoice) {
    0 => kRrPhraseFirst,
    1 => '“${state.cwYellowEffective}”',
    2 => '“${state.cwRedEffective}”',
    _ => kRrPhraseDone,
  };

  String get rrBtnLabel => state.rrVoice == 0 ? kRrBtnHold : kRrBtnNext;

  // ── Bystander button (Flic) ────────────────────────────────────────────

  void bbOpen() => emit(state.copyWith(bb: BystanderStep.intro));

  void bbScan() => emit(state.copyWith(bb: BystanderStep.found));

  void bbConnect() => emit(state.copyWith(bb: BystanderStep.done, bbOn: true));

  void bbOrder() => emit(state.copyWith(bb: BystanderStep.order));

  void bbPay() =>
      emit(state.copyWith(bb: BystanderStep.ordered, bbOrdered: true));

  void bbClose() => emit(state.copyWith(bb: BystanderStep.none));

  /// Bystander row sub copy (paired > ordered > off).
  String get bbRowSub {
    if (state.bbOn) {
      return kBbRowOn;
    }
    return state.bbOrdered ? kBbRowOrdered : kBbRowOff;
  }

  // ── Voice check ────────────────────────────────────────────────────────

  void vcOpen() => emit(state.copyWith(vc: VoiceCheckStep.menu));

  void vcTest() => emit(state.copyWith(vc: VoiceCheckStep.test));

  void vcResult() =>
      emit(state.copyWith(vc: VoiceCheckStep.result, vcFresh: true));

  void vcBackMenu() => emit(state.copyWith(vc: VoiceCheckStep.menu));

  void vcClose() => emit(state.copyWith(vc: VoiceCheckStep.none));

  String get vcStatusLine => state.vcFresh ? kVcStatusFresh : kVcStatusStale;

  String get vcRowSub => state.vcFresh ? kVcRowFresh : kVcRowStale;
}
