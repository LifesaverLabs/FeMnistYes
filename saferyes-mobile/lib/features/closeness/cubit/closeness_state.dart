// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/closeness/cubit/closeness_copy.dart';

/// Closeness-dial want (spec 07 §4.16).
enum ClosenessWant { none, more, same, less }

/// Immutable state for the closeness dial (spec 07 §4.16).
class ClosenessState extends Equatable {
  const ClosenessState({
    this.isOpen = false,
    this.want = ClosenessWant.none,
    this.note = '',
    this.talk = false,
    this.cues = const [],
    this.zones = const [],
    this.done = false,
    this.sentAt,
    this.partnerWant,
    this.partnerCues,
    this.partnerDays,
    this.partnerSharedAt,
  });

  final bool isOpen;
  final ClosenessWant want;
  final String note;
  final bool talk;

  /// Selected cue indices 1–3 (insertion order, mirroring the prototype).
  final List<int> cues;

  /// Selected green days (`Mon`…`Sun`), insertion order.
  final List<String> zones;

  final bool done;

  /// When the own signal was sent (null until [done]); rides the sync payload
  /// as `sharedAt` so the partner knows how fresh the signal is.
  final DateTime? sentAt;

  /// The PARTNER's shared signal, delivered over couple-sync — never set by
  /// any local edit, only by `ClosenessCubit.applyRemoteSignal`.
  final ClosenessWant? partnerWant;

  /// The partner's shared cue indices (same 1–3 cue vocabulary).
  final List<int>? partnerCues;

  /// The partner's shared green days (`Mon`…`Sun`).
  final List<String>? partnerDays;

  /// When the partner sent their signal (their clock), if they included it.
  final DateTime? partnerSharedAt;

  bool get sendEnabled => want != ClosenessWant.none;

  /// Whether a partner signal has arrived and can be shown.
  bool get hasPartnerSignal =>
      partnerWant != null && partnerWant != ClosenessWant.none;

  /// The partner's shared days sorted into week order for display.
  List<String> get orderedPartnerDays =>
      closenessDayKeys.where((partnerDays ?? const []).contains).toList();

  /// Zones sorted into week order for display.
  List<String> get orderedZones =>
      closenessDayKeys.where(zones.contains).toList();

  // The home-card title/subtitle moved to `closeness_card.dart` (localized via
  // AppLocalizations, which needs a BuildContext this state doesn't have).

  ClosenessState copyWith({
    final bool? isOpen,
    final ClosenessWant? want,
    final String? note,
    final bool? talk,
    final List<int>? cues,
    final List<String>? zones,
    final bool? done,
    final DateTime? sentAt,
    final ClosenessWant? partnerWant,
    final List<int>? partnerCues,
    final List<String>? partnerDays,
    final DateTime? partnerSharedAt,
  }) => ClosenessState(
    isOpen: isOpen ?? this.isOpen,
    want: want ?? this.want,
    note: note ?? this.note,
    talk: talk ?? this.talk,
    cues: cues ?? this.cues,
    zones: zones ?? this.zones,
    done: done ?? this.done,
    sentAt: sentAt ?? this.sentAt,
    partnerWant: partnerWant ?? this.partnerWant,
    partnerCues: partnerCues ?? this.partnerCues,
    partnerDays: partnerDays ?? this.partnerDays,
    partnerSharedAt: partnerSharedAt ?? this.partnerSharedAt,
  );

  @override
  List<Object?> get props => [
    isOpen,
    want,
    note,
    talk,
    cues,
    zones,
    done,
    sentAt,
    partnerWant,
    partnerCues,
    partnerDays,
    partnerSharedAt,
  ];
}
