// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Pure model types for the STI conversation flow (spec 07 §4.6, spec 05 §9).
library;

import 'package:equatable/equatable.dart';

/// Which STI screen is showing. `none` means the flow is closed.
enum StiStep { none, intro, mine, share, talk, satisfy, finish, verify }

/// Last-tested chip (spec 07 §4.6).
enum LastTested { none, recent, year, longer, never }

/// Celibacy-since-test attestation (spec 07 §4.6).
enum Celibacy { none, yes, no }

/// Sharing level (spec 07 §4.6; display fallback is verbal).
enum ShareLevel { none, full, date, verbal }

/// Mutual-satisfaction gate answer (spec 07 §4.6).
enum SatAnswer { none, yes, more }

/// Home-verify sub-state machine (spec 07 §4.6).
enum HomeVerifyStage { idle, connect, upload, parsing, panel }

/// Upload picker sources (spec 07 §4.6).
enum UploadSource { files, photos, portal }

/// Where a verified panel entry came from.
enum PanelSourceKind { records, document }

/// Overall provenance of the verified panel set (spec 07 §4.6).
enum PanelProvenance { none, records, document, mixed }

/// The eight major panels, in display order (spec 05 §9.3.5).
enum StiPanel {
  hiv('HIV'),
  ct('Chlamydia'),
  gc('Gonorrhea'),
  syph('Syphilis'),
  hepb('Hepatitis B'),
  hepc('Hepatitis C'),
  hsv('Herpes (HSV)'),
  trich('Trichomoniasis');

  const StiPanel(this.label);

  final String label;
}

/// One verified result: `{source, date, kind}` (spec 07 §4.6).
class PanelEntry extends Equatable {
  const PanelEntry({
    required this.source,
    required this.date,
    required this.kind,
  });

  final String source;
  final String date;
  final PanelSourceKind kind;

  @override
  List<Object?> get props => [source, date, kind];
}

/// Per-row source data for the panel summary (spec 05 §9.3.5). Display strings
/// (status / source labels) are resolved from AppLocalizations in
/// `sti_screen.dart`; this carries only the raw result for a single panel.
class PanelRow extends Equatable {
  const PanelRow({required this.panel, required this.entry});

  final StiPanel panel;

  /// The verified result for this panel, or `null` when nothing is on file.
  final PanelEntry? entry;

  /// Whether a result is on file for this panel.
  bool get ok => entry != null;

  /// The medical panel name (e.g. "HIV") — a data label, not translated copy.
  String get label => panel.label;

  @override
  List<Object?> get props => [panel, entry];
}

/// Testing appointment `{booked, place, date, told}` (spec 07 §4.6).
class Appointment extends Equatable {
  const Appointment({
    required this.booked,
    required this.place,
    required this.date,
    required this.told,
  });

  final bool booked;
  final String place;
  final String date;
  final bool told;

  Appointment copyWith({final bool? told}) => Appointment(
    booked: booked,
    place: place,
    date: date,
    told: told ?? this.told,
  );

  @override
  List<Object?> get props => [booked, place, date, told];
}
