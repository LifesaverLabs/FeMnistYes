// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

part of 'safety_cubit.dart';

/// Emergency style (spec 07 §4.15).
enum EmergencyStyle { silent, coach, both }

/// Stress response (spec 07 §4.15).
enum StressResponse { flight, fight, freeze, fawn }

class SafetyState extends Equatable {
  const SafetyState({
    this.sos = 0,
    this.vpnOn = false,
    this.style = EmergencyStyle.silent,
    this.stress = StressResponse.freeze,
    this.drillStep = 1,
    this.trustedContactSet = false,
    this.trustedContactInvited = false,
    this.trustedContactResent = false,
    this.trustedContactOnAlarm,
    this.trustedContactOnRed,
    this.trustedContactOnWake,
  });

  /// SOS flow stage: 0 closed · 1 choice · 2 alerted · 3 tips ·
  /// 4 stand-down ask · 5 stood down.
  final int sos;

  /// VPN detected (location-accuracy warning).
  final bool vpnOn;

  final EmergencyStyle style;
  final StressResponse stress;

  /// Separation drill step 1–4.
  final int drillStep;

  /// Contact linked (Maya Chen, sister).
  final bool trustedContactSet;

  /// Invite sent / re-sent.
  final bool trustedContactInvited;
  final bool trustedContactResent;

  /// Per-event alert toggles — `null` is treated as **true**.
  final bool? trustedContactOnAlarm;
  final bool? trustedContactOnRed;
  final bool? trustedContactOnWake;

  static const Object _unset = Object();

  SafetyState copyWith({
    final int? sos,
    final bool? vpnOn,
    final EmergencyStyle? style,
    final StressResponse? stress,
    final int? drillStep,
    final bool? trustedContactSet,
    final bool? trustedContactInvited,
    final bool? trustedContactResent,
    final Object? trustedContactOnAlarm = _unset,
    final Object? trustedContactOnRed = _unset,
    final Object? trustedContactOnWake = _unset,
  }) => SafetyState(
    sos: sos ?? this.sos,
    vpnOn: vpnOn ?? this.vpnOn,
    style: style ?? this.style,
    stress: stress ?? this.stress,
    drillStep: drillStep ?? this.drillStep,
    trustedContactSet: trustedContactSet ?? this.trustedContactSet,
    trustedContactInvited:
        trustedContactInvited ?? this.trustedContactInvited,
    trustedContactResent: trustedContactResent ?? this.trustedContactResent,
    trustedContactOnAlarm: identical(trustedContactOnAlarm, _unset)
        ? this.trustedContactOnAlarm
        : trustedContactOnAlarm as bool?,
    trustedContactOnRed: identical(trustedContactOnRed, _unset)
        ? this.trustedContactOnRed
        : trustedContactOnRed as bool?,
    trustedContactOnWake: identical(trustedContactOnWake, _unset)
        ? this.trustedContactOnWake
        : trustedContactOnWake as bool?,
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

  bool get trustedContactPending =>
      trustedContactInvited && !trustedContactSet;

  /// Toggles default **on** — only strict `false` turns them off.
  bool get alarmOn => trustedContactOnAlarm ?? true;
  bool get redOn => trustedContactOnRed ?? true;
  bool get wakeOn => trustedContactOnWake ?? true;

  /// Row sub-line (verbatim).
  String get trustedContactRowSub {
    if (trustedContactSet) {
      return trustedContactRowLinked;
    }
    if (trustedContactInvited) {
      return trustedContactRowInvited;
    }
    return trustedContactRowOff;
  }

  /// Row action: `Edit` / `Linking` / `Add`.
  String get trustedContactRowAction {
    if (trustedContactSet) {
      return trustedContactActionEdit;
    }
    if (trustedContactInvited) {
      return trustedContactActionLinking;
    }
    return trustedContactActionAdd;
  }

  /// Show the SOS trusted-contact card: linked and the alarm toggle is on.
  bool get trustedContactSosShow => trustedContactSet && alarmOn;

  /// SOS trusted-contact alert line (verbatim).
  String get trustedContactSosLine => trustedContactSosAlertLine;

  @override
  List<Object?> get props => [
    sos,
    vpnOn,
    style,
    stress,
    drillStep,
    trustedContactSet,
    trustedContactInvited,
    trustedContactResent,
    trustedContactOnAlarm,
    trustedContactOnRed,
    trustedContactOnWake,
  ];
}
