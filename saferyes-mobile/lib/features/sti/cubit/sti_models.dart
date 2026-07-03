// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

/// Pure model types for the STI conversation flow (spec 07 §4.6, spec 05 §9).
library;

import 'package:equatable/equatable.dart';

/// Which STI screen is showing. `none` means the flow is closed.
enum StiStep { none, intro, mine, share, talk, satisfy, finish, verify }

/// Last-tested chip (spec 07 §4.6 `lt`).
enum LastTested { none, recent, year, longer, never }

/// Celibacy-since-test attestation (spec 07 §4.6 `cel`).
enum Celibacy { none, yes, no }

/// Sharing level (spec 07 §4.6 `sh`; display fallback is verbal).
enum ShareLevel { none, full, date, verbal }

/// Mutual-satisfaction gate answer (spec 07 §4.6 `satYou`/`satSam`).
enum SatAnswer { none, yes, more }

/// Verify sub-state machine (spec 07 §4.6 `hv`).
enum HvStage { idle, connect, upload, parsing, panel }

/// Upload picker sources (spec 07 §4.6 `hvChoose`).
enum UploadSource { files, photos, portal }

/// Where a verified panel entry came from.
enum PanelSourceKind { records, document }

/// Overall provenance of the verified panel set (spec 07 §4.6 `prov`).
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

/// One verified result: `{src, date, kind}` (spec 07 §4.6).
class PanelEntry extends Equatable {
  const PanelEntry({required this.src, required this.date, required this.kind});

  final String src;
  final String date;
  final PanelSourceKind kind;

  @override
  List<Object?> get props => [src, date, kind];
}

/// Derived per-row display data for the panel summary (spec 05 §9.3.5).
class PanelRow extends Equatable {
  const PanelRow({
    required this.panel,
    required this.ok,
    required this.statusShort,
    required this.status,
    required this.sourceLabel,
  });

  final StiPanel panel;
  final bool ok;
  final String statusShort;
  final String status;
  final String sourceLabel;

  String get label => panel.label;

  @override
  List<Object?> get props => [panel, ok, statusShort, status, sourceLabel];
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
