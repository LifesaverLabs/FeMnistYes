// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/profile/cubit/profile_copy.dart';

/// Profile sub-screen (`pf`); `none` = the profile tab root.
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

/// Practice-safewords flow (`pw`).
enum PracticeStep { none, red, yellow, done }

/// Change-safewords flow (`cw`).
enum ChangeWordsStep { none, edit, saved }

/// Bystander button (Flic) flow (`bb`).
enum BystanderStep { none, intro, found, done, order, ordered }

/// Voice check flow (`vc`).
enum VoiceCheckStep { none, menu, test, result }

const Object _unset = Object();

/// Profile & settings state (spec 07 §1.2 "Profile & settings", §4.18).
class ProfileState extends Equatable {
  const ProfileState({
    this.pf = ProfileScreen.none,
    this.pcResearch = false,
    this.pcCrash,
    this.fbCat = '',
    this.fbText = '',
    this.fbSent = false,
    this.prLang = 0,
    this.prCoach = 0,
    this.prMaTime = 0,
    this.prDrill = 0,
    this.prNotif = 0,
    this.avIdx = 0,
    this.acctName = kDefaultAcctName,
    this.acctPro = kDefaultAcctPro,
    this.edField = EditField.none,
    this.edDraft,
    this.delOpen = false,
    this.delArmed = false,
    this.delDone = false,
    this.pw = PracticeStep.none,
    this.cw = ChangeWordsStep.none,
    this.cwRed,
    this.cwYellow,
    this.rrOpen = false,
    this.rrVoice = 0,
    this.bb = BystanderStep.none,
    this.bbOn = false,
    this.bbOrdered = false,
    this.vc = VoiceCheckStep.none,
    this.vcFresh = false,
  });

  /// Open profile sub-screen.
  final ProfileScreen pf;

  /// Research-sharing toggle (default off).
  final bool pcResearch;

  /// Crash-report toggle — `null` means **true** (default on).
  final bool? pcCrash;

  /// Feedback category (`Bug`/`Idea`/`Other`), text, sent flag.
  final String fbCat;
  final String fbText;
  final bool fbSent;

  /// Preference indices (option lists in profile_copy.dart).
  final int prLang;
  final int prCoach;
  final int prMaTime;
  final int prDrill;
  final int prNotif;

  /// Avatar color index.
  final int avIdx;

  /// Account name & pronouns.
  final String acctName;
  final String acctPro;

  /// Generic field editor.
  final EditField edField;
  final String? edDraft;

  /// Delete-account two-step.
  final bool delOpen;
  final bool delArmed;
  final bool delDone;

  /// Practice-safewords flow.
  final PracticeStep pw;

  /// Change-safewords flow; values default to `'Red light'`/`'Yellow'`
  /// while unset (`null`).
  final ChangeWordsStep cw;
  final String? cwRed;
  final String? cwYellow;

  /// Voice re-record sheet; recordings captured 0–3.
  final bool rrOpen;
  final int rrVoice;

  /// Bystander button: flow, paired, ordered.
  final BystanderStep bb;
  final bool bbOn;
  final bool bbOrdered;

  /// Voice check flow; freshly verified.
  final VoiceCheckStep vc;
  final bool vcFresh;

  /// Crash reports effectively on (`null` treated as true).
  bool get crashOn => pcCrash ?? true;

  /// Effective safewords with prototype defaults.
  String get cwRedEffective => cwRed ?? kDefaultRedWord;
  String get cwYellowEffective => cwYellow ?? kDefaultYellowWord;

  ProfileState copyWith({
    final ProfileScreen? pf,
    final bool? pcResearch,
    final bool? pcCrash,
    final String? fbCat,
    final String? fbText,
    final bool? fbSent,
    final int? prLang,
    final int? prCoach,
    final int? prMaTime,
    final int? prDrill,
    final int? prNotif,
    final int? avIdx,
    final String? acctName,
    final String? acctPro,
    final EditField? edField,
    final Object? edDraft = _unset,
    final bool? delOpen,
    final bool? delArmed,
    final bool? delDone,
    final PracticeStep? pw,
    final ChangeWordsStep? cw,
    final String? cwRed,
    final String? cwYellow,
    final bool? rrOpen,
    final int? rrVoice,
    final BystanderStep? bb,
    final bool? bbOn,
    final bool? bbOrdered,
    final VoiceCheckStep? vc,
    final bool? vcFresh,
  }) => ProfileState(
    pf: pf ?? this.pf,
    pcResearch: pcResearch ?? this.pcResearch,
    pcCrash: pcCrash ?? this.pcCrash,
    fbCat: fbCat ?? this.fbCat,
    fbText: fbText ?? this.fbText,
    fbSent: fbSent ?? this.fbSent,
    prLang: prLang ?? this.prLang,
    prCoach: prCoach ?? this.prCoach,
    prMaTime: prMaTime ?? this.prMaTime,
    prDrill: prDrill ?? this.prDrill,
    prNotif: prNotif ?? this.prNotif,
    avIdx: avIdx ?? this.avIdx,
    acctName: acctName ?? this.acctName,
    acctPro: acctPro ?? this.acctPro,
    edField: edField ?? this.edField,
    edDraft: identical(edDraft, _unset) ? this.edDraft : edDraft as String?,
    delOpen: delOpen ?? this.delOpen,
    delArmed: delArmed ?? this.delArmed,
    delDone: delDone ?? this.delDone,
    pw: pw ?? this.pw,
    cw: cw ?? this.cw,
    cwRed: cwRed ?? this.cwRed,
    cwYellow: cwYellow ?? this.cwYellow,
    rrOpen: rrOpen ?? this.rrOpen,
    rrVoice: rrVoice ?? this.rrVoice,
    bb: bb ?? this.bb,
    bbOn: bbOn ?? this.bbOn,
    bbOrdered: bbOrdered ?? this.bbOrdered,
    vc: vc ?? this.vc,
    vcFresh: vcFresh ?? this.vcFresh,
  );

  @override
  List<Object?> get props => <Object?>[
    pf,
    pcResearch,
    pcCrash,
    fbCat,
    fbText,
    fbSent,
    prLang,
    prCoach,
    prMaTime,
    prDrill,
    prNotif,
    avIdx,
    acctName,
    acctPro,
    edField,
    edDraft,
    delOpen,
    delArmed,
    delDone,
    pw,
    cw,
    cwRed,
    cwYellow,
    rrOpen,
    rrVoice,
    bb,
    bbOn,
    bbOrdered,
    vc,
    vcFresh,
  ];
}
