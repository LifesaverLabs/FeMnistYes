// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/health/fhir_sti_parser.dart';
import 'package:saferyes/features/sti/health/sti_test_result.dart';

void main() {
  const FhirStiParser parser = FhirStiParser();

  // A realistic FHIR R4 Observation (the shape HealthKit clinical records /
  // CommonHealth hand back), parameterised for the tests.
  Map<String, Object?> observation({
    required final String loinc,
    required final String display,
    required final String date,
    final String? interpretationCode,
    final String? valueText,
    final String? performer,
  }) => <String, Object?>{
    'resourceType': 'Observation',
    'status': 'final',
    'code': <String, Object?>{
      'coding': <Object?>[
        <String, Object?>{
          'system': 'http://loinc.org',
          'code': loinc,
          'display': display,
        },
      ],
      'text': display,
    },
    'effectiveDateTime': date,
    if (interpretationCode != null)
      'interpretation': <Object?>[
        <String, Object?>{
          'coding': <Object?>[
            <String, Object?>{
              'system':
                  'http://terminology.hl7.org/CodeSystem/v3-ObservationInterpretation',
              'code': interpretationCode,
            },
          ],
        },
      ],
    if (valueText != null)
      'valueCodeableConcept': <String, Object?>{'text': valueText},
    if (performer != null)
      'performer': <Object?>[
        <String, Object?>{'display': performer},
      ],
  };

  group('identifies the tracked STD panels by LOINC', () {
    test('HIV / Chlamydia / Gonorrhea / Syphilis + Hep/HSV/Trich', () {
      final List<StiTestResult> results = parser.parse(<Object?>[
        observation(
          loinc: '56888-1',
          display: 'HIV 1+2 Ab+Ag',
          date: '2026-03-01',
          interpretationCode: 'NEG',
        ),
        observation(
          loinc: '21613-5',
          display: 'Chlamydia trachomatis DNA',
          date: '2026-03-01',
          valueText: 'Not detected',
        ),
        observation(
          loinc: '21414-8',
          display: 'Neisseria gonorrhoeae DNA',
          date: '2026-03-01',
          valueText: 'Not detected',
        ),
        observation(
          loinc: '20507-0',
          display: 'Reagin Ab RPR',
          date: '2026-03-01',
          valueText: 'Non-reactive',
        ),
        observation(
          loinc: '5195-3',
          display: 'Hepatitis B surface Ag',
          date: '2026-03-01',
          interpretationCode: 'NEG',
        ),
        observation(
          loinc: '16128-1',
          display: 'Hepatitis C Ab',
          date: '2026-03-01',
          interpretationCode: 'NEG',
        ),
        observation(
          loinc: '41011-8',
          display: 'HSV 1+2 Ab',
          date: '2026-03-01',
          interpretationCode: 'NEG',
        ),
        observation(
          loinc: '47387-6',
          display: 'Trichomonas vaginalis rRNA',
          date: '2026-03-01',
          valueText: 'Not detected',
        ),
      ], defaultSource: 'Apple Health');

      expect(
        results.map((final StiTestResult r) => r.panel).toSet(),
        StiPanel.values.toSet(),
        reason: 'all eight tracked panels identified',
      );
      expect(
        results.every(
          (final StiTestResult r) =>
              r.interpretation == StiResultInterpretation.negative,
        ),
        isTrue,
      );
    });
  });

  test('ignores unrelated labs (cholesterol, CBC) entirely', () {
    final List<StiTestResult> results = parser.parse(<Object?>[
      observation(
        loinc: '2093-3',
        display: 'Cholesterol total',
        date: '2026-03-01',
        valueText: '180 mg/dL',
      ),
      observation(
        loinc: '789-8',
        display: 'Erythrocytes count',
        date: '2026-03-01',
      ),
      observation(
        loinc: '56888-1',
        display: 'HIV 1+2 Ab+Ag',
        date: '2026-03-01',
        interpretationCode: 'NEG',
      ),
    ], defaultSource: 'Apple Health');

    expect(results, hasLength(1));
    expect(results.single.panel, StiPanel.hiv);
  });

  test('matches by result name when the LOINC code is unknown', () {
    final List<StiTestResult> results = parser.parse(<Object?>[
      observation(
        loinc: '99999-9', // not in our LOINC set
        display: 'Chlamydia trachomatis, NAA',
        date: '2026-02-10',
        valueText: 'Not detected',
      ),
    ], defaultSource: 'CommonHealth');

    expect(results, hasLength(1));
    expect(results.single.panel, StiPanel.ct);
  });

  group('classifies the result value', () {
    test('positive / reactive / detected', () {
      expect(
        parser
            .parse(<Object?>[
              observation(
                loinc: '20507-0',
                display: 'RPR',
                date: '2026-01-01',
                valueText: 'Reactive',
              ),
            ], defaultSource: 'x')
            .single
            .interpretation,
        StiResultInterpretation.positive,
      );
    });

    test('indeterminate / equivocal', () {
      expect(
        parser
            .parse(<Object?>[
              observation(
                loinc: '41011-8',
                display: 'HSV 2 IgG',
                date: '2026-01-01',
                valueText: 'Equivocal',
              ),
            ], defaultSource: 'x')
            .single
            .interpretation,
        StiResultInterpretation.indeterminate,
      );
    });

    test('POS interpretation code', () {
      expect(
        parser
            .parse(<Object?>[
              observation(
                loinc: '16128-1',
                display: 'HCV Ab',
                date: '2026-01-01',
                interpretationCode: 'POS',
              ),
            ], defaultSource: 'x')
            .single
            .interpretation,
        StiResultInterpretation.positive,
      );
    });
  });

  test('reads the effective date and prefers the performing lab as source', () {
    final StiTestResult r = parser.parse(<Object?>[
      observation(
        loinc: '56888-1',
        display: 'HIV',
        date: '2026-03-14T09:30:00Z',
        interpretationCode: 'NEG',
        performer: 'Quest Diagnostics',
      ),
    ], defaultSource: 'Apple Health').single;

    expect(r.effectiveDate, DateTime.utc(2026, 3, 14, 9, 30));
    expect(r.source, 'Quest Diagnostics');
    expect(r.loincCode, '56888-1');
  });

  test('unwraps a Bundle and takes the latest result per panel', () {
    final Map<String, Object?> bundle = <String, Object?>{
      'resourceType': 'Bundle',
      'type': 'collection',
      'entry': <Object?>[
        <String, Object?>{
          'resource': observation(
            loinc: '56888-1',
            display: 'HIV',
            date: '2025-01-01',
            interpretationCode: 'NEG',
          ),
        },
        <String, Object?>{
          'resource': observation(
            loinc: '56888-1',
            display: 'HIV',
            date: '2026-06-01', // newer
            interpretationCode: 'NEG',
          ),
        },
      ],
    };

    final List<StiTestResult> all = parser.parse(<Object?>[
      bundle,
    ], defaultSource: 'Apple Health');
    expect(all, hasLength(2));
    final Map<StiPanel, StiTestResult> latest = parser.latestPerPanel(all);
    expect(latest[StiPanel.hiv]!.effectiveDate, DateTime.utc(2026, 6));
  });

  test('parseJson decodes strings and skips malformed entries', () {
    final List<String> raw = <String>[
      jsonEncode(
        observation(
          loinc: '56888-1',
          display: 'HIV',
          date: '2026-03-01',
          interpretationCode: 'NEG',
        ),
      ),
      '{ not valid json',
    ];
    final List<StiTestResult> results = parser.parseJson(
      raw,
      defaultSource: 'Apple Health',
    );
    expect(results, hasLength(1));
    expect(results.single.panel, StiPanel.hiv);
    expect(results.single.source, 'Apple Health');
  });

  test('a result with no date is dropped (not actionable)', () {
    final List<StiTestResult> results = parser.parse(<Object?>[
      <String, Object?>{
        'resourceType': 'Observation',
        'code': <String, Object?>{
          'coding': <Object?>[
            <String, Object?>{'system': 'http://loinc.org', 'code': '56888-1'},
          ],
          'text': 'HIV',
        },
        // no effectiveDateTime / issued
      },
    ], defaultSource: 'x');
    expect(results, isEmpty);
  });
}
