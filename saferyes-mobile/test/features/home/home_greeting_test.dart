// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/features/home/home_greeting.dart';

void main() {
  group('homeDateLine', () {
    test('formats as weekday, month day (spec 01 §3.1)', () {
      expect(homeDateLine(DateTime(2026, 7, 2)), 'Thursday, July 2');
      expect(homeDateLine(DateTime(2026, 1, 5)), 'Monday, January 5');
    });
  });

  group('homeGreeting', () {
    test('morning before noon', () {
      expect(homeGreeting(DateTime(2026, 7, 2, 6)), 'Good morning');
      expect(homeGreeting(DateTime(2026, 7, 2, 11, 59)), 'Good morning');
    });

    test('afternoon from noon to 5 pm', () {
      expect(homeGreeting(DateTime(2026, 7, 2, 12)), 'Good afternoon');
      expect(homeGreeting(DateTime(2026, 7, 2, 16, 59)), 'Good afternoon');
    });

    test('evening from 5 pm', () {
      expect(homeGreeting(DateTime(2026, 7, 2, 17)), 'Good evening');
      expect(homeGreeting(DateTime(2026, 7, 2, 23)), 'Good evening');
    });
  });
}
