// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

part of 'safety_cubit.dart';

/// `es7` — emergency style (spec 07 §4.15).
enum EmergencyStyle { silent, coach, both }

/// `st7` — stress response (spec 07 §4.15).
enum StressResponse { flight, fight, freeze, fawn }

class SafetyState extends Equatable {
  const SafetyState({
    this.sos = 0,
    this.vpnOn = false,
    this.style = EmergencyStyle.silent,
    this.stress = StressResponse.freeze,
    this.drillStep = 1,
    this.tcSet = false,
    this.tcInvited = false,
    this.tcResent = false,
    this.tcOnAlarm,
    this.tcOnRed,
    this.tcOnWake,
  });

  /// SOS flow stage: 0 closed · 1 choice · 2 alerted · 3 tips ·
  /// 4 stand-down ask · 5 stood down.
  final int sos;

  /// VPN detected (location-accuracy warning).
  final bool vpnOn;

  final EmergencyStyle style;
  final StressResponse stress;

  /// `ds7` — separation drill step 1–4.
  final int drillStep;

  /// Contact linked (Maya Chen, sister).
  final bool tcSet;

  /// Invite sent / re-sent.
  final bool tcInvited;
  final bool tcResent;

  /// Per-event alert toggles — `null` is treated as **true**.
  final bool? tcOnAlarm;
  final bool? tcOnRed;
  final bool? tcOnWake;

  static const Object _unset = Object();

  SafetyState copyWith({
    final int? sos,
    final bool? vpnOn,
    final EmergencyStyle? style,
    final StressResponse? stress,
    final int? drillStep,
    final bool? tcSet,
    final bool? tcInvited,
    final bool? tcResent,
    final Object? tcOnAlarm = _unset,
    final Object? tcOnRed = _unset,
    final Object? tcOnWake = _unset,
  }) => SafetyState(
    sos: sos ?? this.sos,
    vpnOn: vpnOn ?? this.vpnOn,
    style: style ?? this.style,
    stress: stress ?? this.stress,
    drillStep: drillStep ?? this.drillStep,
    tcSet: tcSet ?? this.tcSet,
    tcInvited: tcInvited ?? this.tcInvited,
    tcResent: tcResent ?? this.tcResent,
    tcOnAlarm: identical(tcOnAlarm, _unset)
        ? this.tcOnAlarm
        : tcOnAlarm as bool?,
    tcOnRed: identical(tcOnRed, _unset) ? this.tcOnRed : tcOnRed as bool?,
    tcOnWake: identical(tcOnWake, _unset) ? this.tcOnWake : tcOnWake as bool?,
  );

  // ── SOS deriveds (spec 07 §4.23) ───────────────────────────────────────

  bool get sosChoice => sos == 1;
  bool get sosAlerted => sos == 2;
  bool get sosTips => sos == 3;
  bool get sosStand => sos == 4;
  bool get sosStoodDown => sos == 5;

  /// VPN status line (verbatim).
  String get vpnStatus => vpnOn ? vpnOnStatus : vpnOffStatus;
  int get vpnStatusColor => vpnOn ? 0xFFBE5747 : 0xFF55875D;

  // ── Drill deriveds (spec 07 §4.15) ─────────────────────────────────────

  bool get drillNotDone => drillStep < 4;

  // ── Trusted contact deriveds (spec 07 §4.22) ───────────────────────────

  bool get tcPending => tcInvited && !tcSet;

  /// Toggles default **on** — only strict `false` turns them off.
  bool get alarmOn => tcOnAlarm ?? true;
  bool get redOn => tcOnRed ?? true;
  bool get wakeOn => tcOnWake ?? true;

  /// Row sub-line (verbatim).
  String get tcRowSub {
    if (tcSet) {
      return tcRowLinked;
    }
    if (tcInvited) {
      return tcRowInvited;
    }
    return tcRowOff;
  }

  /// Row action: `Edit` / `Linking` / `Add`.
  String get tcRowAction {
    if (tcSet) {
      return tcActionEdit;
    }
    if (tcInvited) {
      return tcActionLinking;
    }
    return tcActionAdd;
  }

  /// `tcSosShow = tcSet && tcOnAlarm !== false`.
  bool get tcSosShow => tcSet && alarmOn;

  /// `tcSosLine` (verbatim).
  String get tcSosLine => tcSosAlertLine;

  @override
  List<Object?> get props => [
    sos,
    vpnOn,
    style,
    stress,
    drillStep,
    tcSet,
    tcInvited,
    tcResent,
    tcOnAlarm,
    tcOnRed,
    tcOnWake,
  ];
}
