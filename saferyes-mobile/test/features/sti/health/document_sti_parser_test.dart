// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/health/document_sti_parser.dart';

void main() {
  const DocumentStiParser parser = DocumentStiParser();

  test('identifies which panels appear, with per-line + document dates', () {
    const String ocr = '''
Acme Labs — STD Panel      Collected: 03/14/2026
HIV 1/2 Ag/Ab ................ Non-Reactive
Chlamydia trachomatis RNA .... Not Detected    2026-03-10
Neisseria gonorrhoeae RNA .... Not Detected    2026-03-10
Syphilis (RPR) ............... Non-Reactive
Cholesterol, total ........... 180 mg/dL
''';
    final Map<StiPanel, DateTime> found = parser.parse(ocr);

    expect(found.keys.toSet(), <StiPanel>{
      StiPanel.hiv,
      StiPanel.ct,
      StiPanel.gc,
      StiPanel.syph,
    });
    expect(found.containsKey(StiPanel.hepb), isFalse); // not in the document
    // Inline date wins for CT/GC…
    expect(found[StiPanel.ct], DateTime.utc(2026, 3, 10));
    // …and HIV/syphilis fall back to the document collection date.
    expect(found[StiPanel.hiv], DateTime.utc(2026, 3, 14));
  });

  test('ignores unrelated labs (cholesterol, CBC)', () {
    final Map<StiPanel, DateTime> found = parser.parse(
      'Cholesterol 180 03/01/2026\nHemoglobin 14 03/01/2026',
    );
    expect(found, isEmpty);
  });

  test('drops a test with no resolvable date', () {
    expect(parser.parse('HIV: negative'), isEmpty);
  });

  test('parses named-month, ISO, and slash dates', () {
    expect(
      parser.parse('HIV Ag/Ab non-reactive  Mar 5, 2026')[StiPanel.hiv],
      DateTime.utc(2026, 3, 5),
    );
    expect(
      parser.parse('Hepatitis C Ab  2025-12-01')[StiPanel.hepc],
      DateTime.utc(2025, 12),
    );
    expect(
      parser.parse('Herpes simplex virus IgG  1/2/26')[StiPanel.hsv],
      DateTime.utc(2026, 1, 2),
    );
  });
}
