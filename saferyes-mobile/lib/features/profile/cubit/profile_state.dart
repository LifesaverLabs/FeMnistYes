// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/profile/cubit/profile_copy.dart';

/// Profile sub-screen; `none` = the profile tab root.
enum ProfileScreen {
  none,
  account,
  security,
  privacy,
  prefs,
  feedback,
  about,
  plan,
  places,
}

/// Generic account field editor target.
enum EditField { none, name, pronouns }

/// Practice-safewords flow.
enum PracticeStep { none, red, yellow, done }

/// Change-safewords flow.
enum ChangeWordsStep { none, edit, saved }

/// Bystander button (Flic) flow. `scanning` is the live BLE scan that runs
/// while the real service looks for a button (skipped on the demo path).
enum BystanderStep { none, intro, scanning, found, done, order, ordered }

/// Voice check flow.
enum VoiceCheckStep { none, menu, test, result }

const Object _unset = Object();

/// Profile & settings state (spec 07 §1.2 "Profile & settings", §4.18).
class ProfileState extends Equatable {
  const ProfileState({
    this.screen = ProfileScreen.none,
    this.researchSharing = false,
    this.crashReports,
    this.feedbackCategory = '',
    this.feedbackText = '',
    this.feedbackSent = false,
    this.prefLanguage = 0,
    this.prefCoach = 0,
    this.prefMorningAfterTime = 0,
    this.prefDrill = 0,
    this.prefNotifications = 0,
    this.avatarColorIndex = 0,
    this.accountName = kDefaultAccountName,
    this.accountPronouns = kDefaultAccountPronouns,
    this.editField = EditField.none,
    this.editDraft,
    this.deleteOpen = false,
    this.deleteArmed = false,
    this.deleteDone = false,
    this.practiceStep = PracticeStep.none,
    this.changeWordsStep = ChangeWordsStep.none,
    this.changeWordsRed,
    this.changeWordsYellow,
    this.reRecordOpen = false,
    this.reRecordCount = 0,
    this.bystanderStep = BystanderStep.none,
    this.bystanderPaired = false,
    this.bystanderOrdered = false,
    this.bystanderButtonId,
    this.voiceCheckStep = VoiceCheckStep.none,
    this.voiceCheckFresh = false,
  });

  /// Open profile sub-screen.
  final ProfileScreen screen;

  /// Research-sharing toggle (default off).
  final bool researchSharing;

  /// Crash-report toggle — `null` means **true** (default on).
  final bool? crashReports;

  /// Feedback category (`Bug`/`Idea`/`Other`), text, sent flag.
  final String feedbackCategory;
  final String feedbackText;
  final bool feedbackSent;

  /// Preference indices (option lists in profile_copy.dart).
  final int prefLanguage;
  final int prefCoach;
  final int prefMorningAfterTime;
  final int prefDrill;
  final int prefNotifications;

  /// Avatar color index.
  final int avatarColorIndex;

  /// Account name & pronouns.
  final String accountName;
  final String accountPronouns;

  /// Generic field editor.
  final EditField editField;
  final String? editDraft;

  /// Delete-account two-step.
  final bool deleteOpen;
  final bool deleteArmed;
  final bool deleteDone;

  /// Practice-safewords flow.
  final PracticeStep practiceStep;

  /// Change-safewords flow; values default to `'Red light'`/`'Yellow'`
  /// while unset (`null`).
  final ChangeWordsStep changeWordsStep;
  final String? changeWordsRed;
  final String? changeWordsYellow;

  /// Voice re-record sheet; recordings captured 0–3.
  final bool reRecordOpen;
  final int reRecordCount;

  /// Bystander button: flow, paired, ordered, and the short id of a freshly
  /// found button (`null` until a real scan surfaces one — the demo path leaves
  /// it null and the UI shows a placeholder id).
  final BystanderStep bystanderStep;
  final bool bystanderPaired;
  final bool bystanderOrdered;
  final String? bystanderButtonId;

  /// Voice check flow; freshly verified.
  final VoiceCheckStep voiceCheckStep;
  final bool voiceCheckFresh;

  /// Crash reports effectively on (`null` treated as true).
  bool get crashOn => crashReports ?? true;

  /// Effective safewords with prototype defaults.
  String get changeWordsRedEffective => changeWordsRed ?? kDefaultRedWord;
  String get changeWordsYellowEffective =>
      changeWordsYellow ?? kDefaultYellowWord;

  ProfileState copyWith({
    final ProfileScreen? screen,
    final bool? researchSharing,
    final bool? crashReports,
    final String? feedbackCategory,
    final String? feedbackText,
    final bool? feedbackSent,
    final int? prefLanguage,
    final int? prefCoach,
    final int? prefMorningAfterTime,
    final int? prefDrill,
    final int? prefNotifications,
    final int? avatarColorIndex,
    final String? accountName,
    final String? accountPronouns,
    final EditField? editField,
    final Object? editDraft = _unset,
    final bool? deleteOpen,
    final bool? deleteArmed,
    final bool? deleteDone,
    final PracticeStep? practiceStep,
    final ChangeWordsStep? changeWordsStep,
    final String? changeWordsRed,
    final String? changeWordsYellow,
    final bool? reRecordOpen,
    final int? reRecordCount,
    final BystanderStep? bystanderStep,
    final bool? bystanderPaired,
    final bool? bystanderOrdered,
    final Object? bystanderButtonId = _unset,
    final VoiceCheckStep? voiceCheckStep,
    final bool? voiceCheckFresh,
  }) => ProfileState(
    screen: screen ?? this.screen,
    researchSharing: researchSharing ?? this.researchSharing,
    crashReports: crashReports ?? this.crashReports,
    feedbackCategory: feedbackCategory ?? this.feedbackCategory,
    feedbackText: feedbackText ?? this.feedbackText,
    feedbackSent: feedbackSent ?? this.feedbackSent,
    prefLanguage: prefLanguage ?? this.prefLanguage,
    prefCoach: prefCoach ?? this.prefCoach,
    prefMorningAfterTime: prefMorningAfterTime ?? this.prefMorningAfterTime,
    prefDrill: prefDrill ?? this.prefDrill,
    prefNotifications: prefNotifications ?? this.prefNotifications,
    avatarColorIndex: avatarColorIndex ?? this.avatarColorIndex,
    accountName: accountName ?? this.accountName,
    accountPronouns: accountPronouns ?? this.accountPronouns,
    editField: editField ?? this.editField,
    editDraft: identical(editDraft, _unset)
        ? this.editDraft
        : editDraft as String?,
    deleteOpen: deleteOpen ?? this.deleteOpen,
    deleteArmed: deleteArmed ?? this.deleteArmed,
    deleteDone: deleteDone ?? this.deleteDone,
    practiceStep: practiceStep ?? this.practiceStep,
    changeWordsStep: changeWordsStep ?? this.changeWordsStep,
    changeWordsRed: changeWordsRed ?? this.changeWordsRed,
    changeWordsYellow: changeWordsYellow ?? this.changeWordsYellow,
    reRecordOpen: reRecordOpen ?? this.reRecordOpen,
    reRecordCount: reRecordCount ?? this.reRecordCount,
    bystanderStep: bystanderStep ?? this.bystanderStep,
    bystanderPaired: bystanderPaired ?? this.bystanderPaired,
    bystanderOrdered: bystanderOrdered ?? this.bystanderOrdered,
    bystanderButtonId: identical(bystanderButtonId, _unset)
        ? this.bystanderButtonId
        : bystanderButtonId as String?,
    voiceCheckStep: voiceCheckStep ?? this.voiceCheckStep,
    voiceCheckFresh: voiceCheckFresh ?? this.voiceCheckFresh,
  );

  @override
  List<Object?> get props => <Object?>[
    screen,
    researchSharing,
    crashReports,
    feedbackCategory,
    feedbackText,
    feedbackSent,
    prefLanguage,
    prefCoach,
    prefMorningAfterTime,
    prefDrill,
    prefNotifications,
    avatarColorIndex,
    accountName,
    accountPronouns,
    editField,
    editDraft,
    deleteOpen,
    deleteArmed,
    deleteDone,
    practiceStep,
    changeWordsStep,
    changeWordsRed,
    changeWordsYellow,
    reRecordOpen,
    reRecordCount,
    bystanderStep,
    bystanderPaired,
    bystanderOrdered,
    bystanderButtonId,
    voiceCheckStep,
    voiceCheckFresh,
  ];
}
