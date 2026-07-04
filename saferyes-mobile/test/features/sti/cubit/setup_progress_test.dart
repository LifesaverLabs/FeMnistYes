// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/setup_progress.dart';

void main() {
  group('SetupProgress (spec 07 §4.7)', () {
    test('neither topic done → 4 of 6', () {
      const p = SetupProgress(birthControlCounts: false, stiDone: false);
      expect(p.doneCount, 4);
      expect(p.text, '4 of 6 done');
      expect(p.fraction, '4/6');
      expect(p.percent, '67%');
      expect(p.subtitle, 'Two left — birth control and the STI talk');
    });

    test('birth control done or auto only → 5 of 6', () {
      const p = SetupProgress(birthControlCounts: true, stiDone: false);
      expect(p.doneCount, 5);
      expect(p.text, '5 of 6 done');
      expect(p.fraction, '5/6');
      expect(p.percent, '83%');
      expect(p.subtitle, 'One conversation left — the STI talk');
    });

    test('STI done only → 5 of 6', () {
      const p = SetupProgress(birthControlCounts: false, stiDone: true);
      expect(p.doneCount, 5);
      expect(p.subtitle, 'One topic left — birth control');
    });

    test('all six done', () {
      const p = SetupProgress(birthControlCounts: true, stiDone: true);
      expect(p.doneCount, 6);
      expect(p.text, '6 of 6 done');
      expect(p.percent, '100%');
      expect(p.subtitle, 'All six done — you’re fully set up');
    });
  });
}
