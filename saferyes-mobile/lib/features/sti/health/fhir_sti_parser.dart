// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/health/sti_loinc.dart';
import 'package:saferyes/features/sti/health/sti_test_result.dart';

/// Parses FHIR R4 resources from Apple Health (HealthKit clinical records) or
/// Health Connect into normalized [StiTestResult]s for the eight tracked panels.
///
/// Handles `Observation` and `DiagnosticReport` resources (and unwraps a
/// `Bundle`), identifying the panel by LOINC code first ([StiLoinc]) then by the
/// result's display name, reading the effective date, and classifying the value
/// (negative / positive / indeterminate). Anything that isn't one of the tracked
/// STD tests is ignored — so a full lab history yields only the relevant records.
class FhirStiParser {
  const FhirStiParser();

  /// The FHIR OID for LOINC, as some sources use it instead of the URL.
  static const String _loincOid = 'urn:oid:2.16.840.1.113883.6.1';

  /// Parses decoded FHIR resources (maps / bundles) into results.
  List<StiTestResult> parse(
    final Iterable<Object?> resources, {
    required final String defaultSource,
  }) {
    final List<StiTestResult> out = <StiTestResult>[];
    for (final Object? r in resources) {
      if (r is Map) {
        _parseResource(r.cast<String, Object?>(), defaultSource, out);
      }
    }
    return out;
  }

  /// Parses raw FHIR JSON strings (what the native readers hand back).
  /// Malformed entries are skipped rather than throwing.
  List<StiTestResult> parseJson(
    final Iterable<String> jsonResources, {
    required final String defaultSource,
  }) {
    final List<Object?> decoded = <Object?>[];
    for (final String s in jsonResources) {
      try {
        decoded.add(jsonDecode(s));
      } on FormatException {
        // Skip anything that isn't valid JSON.
      }
    }
    return parse(decoded, defaultSource: defaultSource);
  }

  /// The most recent result for each panel (what the STI summary needs).
  Map<StiPanel, StiTestResult> latestPerPanel(
    final Iterable<StiTestResult> results,
  ) {
    final Map<StiPanel, StiTestResult> latest = <StiPanel, StiTestResult>{};
    for (final StiTestResult r in results) {
      final StiTestResult? existing = latest[r.panel];
      if (existing == null || r.effectiveDate.isAfter(existing.effectiveDate)) {
        latest[r.panel] = r;
      }
    }
    return latest;
  }

  void _parseResource(
    final Map<String, Object?> res,
    final String defaultSource,
    final List<StiTestResult> out,
  ) {
    switch (res['resourceType']) {
      case 'Bundle':
        final Object? entries = res['entry'];
        if (entries is List) {
          for (final Object? e in entries) {
            if (e is Map && e['resource'] is Map) {
              _parseResource(
                (e['resource']! as Map).cast<String, Object?>(),
                defaultSource,
                out,
              );
            }
          }
        }
      case 'Observation':
      case 'DiagnosticReport':
        final StiTestResult? r = _parseObservationLike(res, defaultSource);
        if (r != null) {
          out.add(r);
        }
    }
  }

  StiTestResult? _parseObservationLike(
    final Map<String, Object?> res,
    final String defaultSource,
  ) {
    final Object? code = res['code'];
    if (code is! Map) {
      return null;
    }
    final Map<String, Object?> codeMap = code.cast<String, Object?>();
    final StiPanel? panel = _matchPanel(codeMap);
    if (panel == null) {
      return null; // not one of the STD tests we track — ignore
    }
    final DateTime? date = _effectiveDate(res);
    if (date == null) {
      return null; // a result with no usable date isn't actionable
    }
    return StiTestResult(
      panel: panel,
      effectiveDate: date,
      interpretation: _interpretation(res),
      loincCode: _loincOf(codeMap) ?? '',
      source: _sourceOf(res) ?? defaultSource,
    );
  }

  // ── CodeableConcept → panel ───────────────────────────────────────────────
  StiPanel? _matchPanel(final Map<String, Object?> code) {
    final String? loinc = _loincOf(code);
    if (loinc != null) {
      final StiPanel? byCode = StiLoinc.panelForLoinc(loinc);
      if (byCode != null) {
        return byCode;
      }
    }
    for (final String name in _displayNames(code)) {
      final StiPanel? byName = StiLoinc.panelForName(name);
      if (byName != null) {
        return byName;
      }
    }
    return null;
  }

  String? _loincOf(final Map<String, Object?> code) {
    for (final Map<String, Object?> coding in _codings(code)) {
      final Object? system = coding['system'];
      final Object? value = coding['code'];
      final bool isLoinc =
          system is String &&
          (system.toLowerCase().contains('loinc') || system == _loincOid);
      // Accept a LOINC-shaped code even when the system is absent.
      if (value is String && (isLoinc || system == null)) {
        if (StiLoinc.panelForLoinc(value) != null || isLoinc) {
          return value;
        }
      }
    }
    return null;
  }

  Iterable<String> _displayNames(final Map<String, Object?> code) sync* {
    final Object? text = code['text'];
    if (text is String && text.isNotEmpty) {
      yield text;
    }
    for (final Map<String, Object?> coding in _codings(code)) {
      final Object? display = coding['display'];
      if (display is String && display.isNotEmpty) {
        yield display;
      }
    }
  }

  Iterable<Map<String, Object?>> _codings(final Map<String, Object?> code) {
    final Object? coding = code['coding'];
    if (coding is List) {
      return coding.whereType<Map<Object?, Object?>>().map(
        (final Map<Object?, Object?> m) => m.cast<String, Object?>(),
      );
    }
    return const <Map<String, Object?>>[];
  }

  // ── Effective date ────────────────────────────────────────────────────────
  DateTime? _effectiveDate(final Map<String, Object?> res) {
    final Object? dt = res['effectiveDateTime'];
    if (dt is String) {
      final DateTime? parsed = _parseInstant(dt);
      if (parsed != null) {
        return parsed;
      }
    }
    final Object? period = res['effectivePeriod'];
    if (period is Map && period['start'] is String) {
      final DateTime? parsed = _parseInstant(period['start']! as String);
      if (parsed != null) {
        return parsed;
      }
    }
    final Object? issued = res['issued'];
    if (issued is String) {
      return _parseInstant(issued);
    }
    return null;
  }

  static final RegExp _dateOnly = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Parses a FHIR date/dateTime to a UTC instant. A date-only value (no time
  /// zone) is treated as UTC midnight so it isn't shifted by the device's
  /// local offset.
  DateTime? _parseInstant(final String s) {
    if (_dateOnly.hasMatch(s)) {
      final DateTime? d = DateTime.tryParse(s);
      return d == null ? null : DateTime.utc(d.year, d.month, d.day);
    }
    return DateTime.tryParse(s)?.toUtc();
  }

  // ── Interpretation ────────────────────────────────────────────────────────
  StiResultInterpretation _interpretation(final Map<String, Object?> res) {
    // 1) FHIR `interpretation` codes (HL7 ObservationInterpretation).
    final Object? interp = res['interpretation'];
    final List<Map<String, Object?>> interpConcepts = <Map<String, Object?>>[
      if (interp is Map) interp.cast<String, Object?>(),
      if (interp is List)
        ...interp.whereType<Map<Object?, Object?>>().map(
          (final Map<Object?, Object?> m) => m.cast<String, Object?>(),
        ),
    ];
    for (final Map<String, Object?> concept in interpConcepts) {
      for (final Map<String, Object?> coding in _codings(concept)) {
        final StiResultInterpretation? c = _fromInterpretationCode(
          coding['code'],
        );
        if (c != null) {
          return c;
        }
      }
    }
    // 2) valueCodeableConcept / valueString text.
    final Object? vcc = res['valueCodeableConcept'];
    if (vcc is Map) {
      for (final String name in _displayNames(vcc.cast<String, Object?>())) {
        final StiResultInterpretation? c = _fromValueText(name);
        if (c != null) {
          return c;
        }
      }
    }
    final Object? vs = res['valueString'];
    if (vs is String) {
      final StiResultInterpretation? c = _fromValueText(vs);
      if (c != null) {
        return c;
      }
    }
    // 3) DiagnosticReport conclusion text.
    final Object? conclusion = res['conclusion'];
    if (conclusion is String) {
      final StiResultInterpretation? c = _fromValueText(conclusion);
      if (c != null) {
        return c;
      }
    }
    return StiResultInterpretation.unknown;
  }

  StiResultInterpretation? _fromInterpretationCode(final Object? code) {
    if (code is! String) {
      return null;
    }
    switch (code.toUpperCase()) {
      case 'NEG':
      case 'N':
      case 'NR':
        return StiResultInterpretation.negative;
      case 'POS':
      case 'A':
      case 'AA':
      case 'H':
      case 'HH':
      case 'R':
      case 'DET':
        return StiResultInterpretation.positive;
      case 'IND':
      case 'I':
      case 'E':
        return StiResultInterpretation.indeterminate;
      default:
        return null;
    }
  }

  StiResultInterpretation? _fromValueText(final String text) {
    final String t = text.toLowerCase();
    if (t.contains('not detected') ||
        t.contains('non-reactive') ||
        t.contains('nonreactive') ||
        t.contains('non reactive') ||
        t.contains('none detected') ||
        t.contains('negative')) {
      return StiResultInterpretation.negative;
    }
    if (t.contains('indeterminate') ||
        t.contains('equivocal') ||
        t.contains('borderline')) {
      return StiResultInterpretation.indeterminate;
    }
    if (t.contains('detected') ||
        t.contains('reactive') ||
        t.contains('positive')) {
      return StiResultInterpretation.positive;
    }
    return null;
  }

  // ── Source ────────────────────────────────────────────────────────────────
  String? _sourceOf(final Map<String, Object?> res) {
    final Object? performer = res['performer'];
    if (performer is List) {
      for (final Object? p in performer) {
        if (p is Map && p['display'] is String) {
          final String d = p['display']! as String;
          if (d.isNotEmpty) {
            return d;
          }
        }
      }
    }
    return null;
  }
}
