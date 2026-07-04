// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/health/fhir_sti_parser.dart'
    show FhirStiParser;

/// How a lab result read out.
enum StiResultInterpretation {
  /// Not detected / non-reactive / negative.
  negative,

  /// Detected / reactive / positive.
  positive,

  /// Equivocal / indeterminate.
  indeterminate,

  /// A result was on file but its value couldn't be classified.
  unknown,
}

/// One STD test result identified in the user's health records — the normalized
/// output of [FhirStiParser] over an Apple Health (HealthKit clinical records) /
/// Health Connect FHIR resource.
///
/// It carries the [interpretation] for completeness; the STI feature's on-device
/// model ([PanelEntry]) only records that a result is on file for a [panel] and
/// when, so [toPanelEntry] drops the value.
class StiTestResult extends Equatable {
  const StiTestResult({
    required this.panel,
    required this.effectiveDate,
    required this.interpretation,
    required this.loincCode,
    required this.source,
  });

  /// Which of the eight tracked panels this result is for.
  final StiPanel panel;

  /// When the specimen was collected / the result was effective (UTC).
  final DateTime effectiveDate;

  final StiResultInterpretation interpretation;

  /// The LOINC code that matched (empty when matched only by name).
  final String loincCode;

  /// The reporting source — the performing lab/org when present, else the
  /// health app the record came from ("Apple Health" / "Health Connect").
  final String source;

  /// Projects this result into the STI feature's [PanelEntry] (source + date).
  /// [dateLabel] formats [effectiveDate]; [kind] is the provenance (health
  /// `records` by default, or an uploaded `document`).
  PanelEntry toPanelEntry(
    final String Function(DateTime) dateLabel, {
    final PanelSourceKind kind = PanelSourceKind.records,
  }) => PanelEntry(source: source, date: dateLabel(effectiveDate), kind: kind);

  @override
  List<Object?> get props => [
    panel,
    effectiveDate,
    interpretation,
    loincCode,
    source,
  ];
}
