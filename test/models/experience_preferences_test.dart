// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/experience_preferences.dart';

void main() {
  group('ExperienceDivision ordering and superset semantics', () {
    test('ordinals run conservative -> libertine', () {
      expect(ExperienceDivision.values, [
        ExperienceDivision.conservative,
        ExperienceDivision.centripetal,
        ExperienceDivision.liberal,
        ExperienceDivision.libertine,
      ]);
    });

    test('each division admits itself and everything below', () {
      for (final division in ExperienceDivision.values) {
        for (final minimum in ExperienceDivision.values) {
          expect(
            division.admits(minimum),
            division.index >= minimum.index,
            reason: '${division.wire} vs ${minimum.wire}',
          );
        }
      }
    });

    test('display names match the approved set', () {
      expect(ExperienceDivision.conservative.displayName, 'Conservative');
      expect(ExperienceDivision.centripetal.displayName, 'Safe Harbor');
      expect(ExperienceDivision.liberal.displayName, 'Open Waters');
      expect(ExperienceDivision.libertine.displayName, 'Hedonist Libertine');
    });

    test('every division carries a non-empty honest definition', () {
      for (final division in ExperienceDivision.values) {
        expect(division.definition.trim(), isNotEmpty, reason: division.wire);
      }
    });
  });

  group('conservative-mixture rule', () {
    test('always resolves to the more conservative of the pair', () {
      for (final mine in ExperienceDivision.values) {
        for (final theirs in ExperienceDivision.values) {
          final effective = ExperienceDivision.mostConservative(mine, theirs);
          expect(
            effective.index,
            mine.index <= theirs.index ? mine.index : theirs.index,
            reason: '${mine.wire} + ${theirs.wire}',
          );
        }
      }
    });

    test('an unknown partner division narrows to conservative', () {
      expect(
        ExperienceDivision.mostConservative(ExperienceDivision.libertine, null),
        ExperienceDivision.conservative,
      );
      expect(
        ExperienceDivision.mostConservative(
          ExperienceDivision.conservative,
          null,
        ),
        ExperienceDivision.conservative,
      );
    });

    test('the mixture is symmetric', () {
      for (final a in ExperienceDivision.values) {
        for (final b in ExperienceDivision.values) {
          expect(
            ExperienceDivision.mostConservative(a, b),
            ExperienceDivision.mostConservative(b, a),
          );
        }
      }
    });
  });

  group('wire round-trips', () {
    test('division wire values round-trip', () {
      for (final division in ExperienceDivision.values) {
        expect(ExperienceDivision.fromWire(division.wire), division);
      }
    });

    test('unknown division wire fails toward conservative', () {
      expect(
        ExperienceDivision.fromWire('anything-goes'),
        ExperienceDivision.conservative,
      );
      expect(
        ExperienceDivision.fromWire(null),
        ExperienceDivision.conservative,
      );
    });

    test('fromWireOrNull keeps never-disclosed distinguishable', () {
      expect(ExperienceDivision.fromWireOrNull(null), isNull);
      expect(ExperienceDivision.fromWireOrNull('garbage'), isNull);
      expect(
        ExperienceDivision.fromWireOrNull('liberal'),
        ExperienceDivision.liberal,
      );
    });

    test('orientation wire values round-trip', () {
      for (final orientation in Orientation.values) {
        expect(Orientation.fromWire(orientation.wire), orientation);
      }
    });

    test('unknown or absent orientation resolves to undisclosed', () {
      expect(Orientation.fromWire(null), Orientation.undisclosed);
      expect(Orientation.fromWire('mystery'), Orientation.undisclosed);
    });
  });
}
