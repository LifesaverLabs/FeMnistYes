// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/core/util/formatters.dart';

void main() {
  group('fmtDate', () {
    test("formats as 'Ddd, Mon D'", () {
      expect(fmtDate('2026-06-27'), 'Sat, Jun 27');
      expect(fmtDate('2026-06-28'), 'Sun, Jun 28');
      expect(fmtDate('2026-01-01'), 'Thu, Jan 1');
      expect(fmtDate('2025-12-07'), 'Sun, Dec 7');
    });

    test('handles leap day', () {
      expect(fmtDate('2024-02-29'), 'Thu, Feb 29');
    });

    test('falls back to the raw string on parse error', () {
      expect(fmtDate('garbage'), 'garbage');
      expect(fmtDate(''), '');
      expect(fmtDate('13/13/2020'), '13/13/2020');
    });
  });

  group('fmtCountdown', () {
    test('clamps at zero', () {
      expect(fmtCountdown(0), '0:00');
      expect(fmtCountdown(-1), '0:00');
      expect(fmtCountdown(-60000), '0:00');
    });

    test('sub-hour uses M:SS with unpadded minutes', () {
      expect(fmtCountdown(999), '0:00');
      expect(fmtCountdown(1000), '0:01');
      expect(fmtCountdown(59000), '0:59');
      expect(fmtCountdown(60000), '1:00');
      expect(fmtCountdown(61000), '1:01');
      expect(fmtCountdown(599000), '9:59');
      expect(fmtCountdown(600000), '10:00');
      expect(fmtCountdown(3599000), '59:59');
    });

    test('hour form is h:MM:SS with padded minutes and seconds', () {
      expect(fmtCountdown(3600000), '1:00:00');
      expect(fmtCountdown(3601000), '1:00:01');
      expect(fmtCountdown(3660000), '1:01:00');
      expect(fmtCountdown(7325000), '2:02:05');
      expect(fmtCountdown(36000000), '10:00:00');
    });
  });

  group('fmtTs', () {
    test("formats as 'Mon D, H:MM AM/PM'", () {
      expect(fmtTs(DateTime(2026, 6, 22, 23, 41)), 'Jun 22, 11:41 PM');
      expect(fmtTs(DateTime(2026, 6, 23, 9, 15)), 'Jun 23, 9:15 AM');
      expect(fmtTs(DateTime(2026, 7, 4, 13, 7)), 'Jul 4, 1:07 PM');
      expect(fmtTs(DateTime(2026, 3, 1, 11, 59)), 'Mar 1, 11:59 AM');
    });

    test('hour 0 shows as 12 AM; noon as 12 PM', () {
      expect(fmtTs(DateTime(2026, 1, 5, 0, 5)), 'Jan 5, 12:05 AM');
      expect(fmtTs(DateTime(2026, 12, 31, 12)), 'Dec 31, 12:00 PM');
    });

    test('fmtTsMs matches fmtTs for the same local instant', () {
      final dt = DateTime(2026, 6, 22, 23, 41);
      expect(fmtTsMs(dt.millisecondsSinceEpoch), fmtTs(dt));
      expect(fmtTsMs(dt.millisecondsSinceEpoch), 'Jun 22, 11:41 PM');
    });
  });
}
