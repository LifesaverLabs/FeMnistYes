// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/speaker_enrollment_script.dart';

void main() {
  group('SpeakerEnrollmentScript (APP-311)', () {
    test('always includes the fixed phonetic passage', () {
      final lines = SpeakerEnrollmentScript.linesFor([]);

      expect(lines, containsAll(SpeakerEnrollmentScript.passage));
      expect(SpeakerEnrollmentScript.passage.length, greaterThanOrEqualTo(5));
    });

    test('speaks every active safeword — twice, for text-dependent '
        'coverage', () {
      final lines = SpeakerEnrollmentScript.linesFor([
        'red light',
        'break',
      ]);
      final joined = lines.join(' ').toLowerCase();

      expect('red light'.allMatches(joined).length, greaterThanOrEqualTo(2));
      expect('break'.allMatches(joined).length, greaterThanOrEqualTo(2));
    });

    test('duplicate safewords are read once', () {
      final lines = SpeakerEnrollmentScript.linesFor([
        'break',
        'Break',
        'BREAK',
      ]);
      final safewordLines = lines
          .where((final l) => l.toLowerCase().contains('break'))
          .toList();

      expect(safewordLines, hasLength(1));
    });

    test('estimated duration scales with content and has a floor', () {
      final short = SpeakerEnrollmentScript.estimatedSeconds([]);
      final long = SpeakerEnrollmentScript.estimatedSeconds([
        'red light',
        'yellow light',
        'green light',
        'break',
        'safeword',
      ]);

      expect(short, greaterThanOrEqualTo(20)); // never a rushed 8 seconds
      expect(long, greaterThan(short));
    });
  });
}
