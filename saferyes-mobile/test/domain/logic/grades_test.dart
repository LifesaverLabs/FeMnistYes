// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/domain/logic/grades.dart';

void main() {
  group('sessionGrades', () {
    test('is the exact five-grade ladder', () {
      expect(sessionGrades, ['B', 'A−', 'A', 'A+', 'A++']);
    });

    test('A− uses the Unicode minus sign (U+2212), not a hyphen', () {
      expect(sessionGrades[1].codeUnitAt(1), 0x2212);
    });
  });

  group('grade index helpers', () {
    test('gradeIndex defaults null to 2', () {
      expect(gradeIndex(null), 2);
      expect(gradeIndex(0), 0);
      expect(gradeIndex(4), 4);
    });

    test('ls7Grade maps indices to grades', () {
      expect(ls7Grade(null), 'A');
      expect(ls7Grade(0), 'B');
      expect(ls7Grade(1), 'A−');
      expect(ls7Grade(3), 'A+');
      expect(ls7Grade(4), 'A++');
    });

    test('a green raises one step, capped at A++', () {
      expect(goStep(0), 1);
      expect(goStep(2), 3);
      expect(goStep(3), 4);
      expect(goStep(4), 4);
    });

    test('a yellow costs two steps, floored at 0', () {
      expect(yellowStep(4), 2);
      expect(yellowStep(2), 0);
      expect(yellowStep(1), 0);
      expect(yellowStep(0), 0);
    });

    test('bar fraction is (gi+1)/5', () {
      expect(ls7BarFraction(0), closeTo(0.2, 1e-12));
      expect(ls7BarFraction(2), closeTo(0.6, 1e-12));
      expect(ls7BarFraction(4), 1);
    });
  });

  group('ls7Color', () {
    test('gi>=3 green, gi==2 neutral, lower amber', () {
      expect(ls7Color(4), 0xFF8FBE97);
      expect(ls7Color(3), 0xFF8FBE97);
      expect(ls7Color(2), 0xFFCBD4C9);
      expect(ls7Color(1), 0xFFD9A648);
      expect(ls7Color(0), 0xFFD9A648);
    });
  });

  group('ls7Note', () {
    test('caution wins regardless of grade', () {
      for (var gi = 0; gi <= 4; gi++) {
        expect(
          ls7Note(gi: gi, caution: true),
          'Yellow heard — slowing down, checking in',
        );
      }
    });

    test('grade-driven notes, verbatim', () {
      expect(
        ls7Note(gi: 4, caution: false),
        'Ovation — both phones heard a clear yes',
      );
      expect(ls7Note(gi: 3, caution: false), 'Enthusiasm heard — score rising');
      expect(ls7Note(gi: 2, caution: false), 'All green · steady');
      expect(
        ls7Note(gi: 1, caution: false),
        'Recovering — keep talking to each other',
      );
      expect(
        ls7Note(gi: 0, caution: false),
        'Recovering — keep talking to each other',
      );
    });
  });

  group('greenBlocked (only the yellow caller can lift it)', () {
    test('blocked when someone else owns the active yellow', () {
      expect(
        greenBlocked(
          cautionActive: true,
          actor: Speaker.you,
          by: Speaker.partner,
        ),
        isTrue,
      );
      expect(
        greenBlocked(
          cautionActive: true,
          actor: Speaker.partner,
          by: Speaker.you,
        ),
        isTrue,
      );
    });

    test('the owner may lift their own yellow', () {
      expect(
        greenBlocked(cautionActive: true, actor: Speaker.you, by: Speaker.you),
        isFalse,
      );
    });

    test('nothing blocks without an active, attributed yellow', () {
      expect(
        greenBlocked(
          cautionActive: false,
          actor: Speaker.you,
          by: Speaker.partner,
        ),
        isFalse,
      );
      expect(greenBlocked(cautionActive: true, actor: Speaker.you), isFalse);
    });
  });

  group('morning-after gradeMap', () {
    test('maps ratings exactly', () {
      expect(gradeMap, {'Wonderful': 'A+', 'Good': 'A', 'NotRight': 'B−'});
    });

    test('B− uses the Unicode minus sign (U+2212)', () {
      expect(gradeMap['NotRight']!.codeUnitAt(1), 0x2212);
    });
  });

  group('ma7Grade', () {
    test('an override always wins', () {
      expect(ma7Grade(maOv: 'B+', maRate: 'Wonderful'), 'B+');
      expect(ma7Grade(maOv: 'C', maRate: 'Good'), 'C');
    });

    test('empty override falls through to the rating', () {
      expect(ma7Grade(maOv: '', maRate: 'Wonderful'), 'A+');
      expect(ma7Grade(maRate: 'Good'), 'A');
      expect(ma7Grade(maRate: 'NotRight'), 'B−');
    });

    test("defaults to 'A' when nothing is known", () {
      expect(ma7Grade(), 'A');
      expect(ma7Grade(maRate: 'Whatever'), 'A');
    });
  });

  group('ma7GradeColor', () {
    test('A+ is go-green, other A grades sage, the rest amber', () {
      expect(ma7GradeColor('A+'), 0xFF55875D);
      expect(ma7GradeColor('A'), 0xFF5E7B60);
      expect(ma7GradeColor('A−'), 0xFF5E7B60);
      expect(ma7GradeColor('A++'), 0xFF5E7B60);
      expect(ma7GradeColor('B+'), 0xFFC1902F);
      expect(ma7GradeColor('B−'), 0xFFC1902F);
      expect(ma7GradeColor('C'), 0xFFC1902F);
    });
  });

  group('ma7 done copy', () {
    test('titles, verbatim', () {
      expect(ma7DoneTitle('NotRight'), 'Logged — thanks for being honest');
      expect(ma7DoneTitle('Wonderful'), 'Logged — all clear');
      expect(ma7DoneTitle('Good'), 'Logged — all clear');
    });

    test('NotRight sub, verbatim', () {
      expect(
        ma7DoneSub('NotRight'),
        '“Not right” caps last night at B− before session cues — yellows or '
        'a red pull it lower. Honest scores keep the whole system honest.',
      );
    });

    test('Good sub, verbatim', () {
      expect(
        ma7DoneSub('Good'),
        "A solid A. Last night's score blends your check-in, the session "
        'cues, and both morning answers.',
      );
    });

    test('default sub, verbatim', () {
      expect(
        ma7DoneSub('Wonderful'),
        "Last night's score blends your check-in, the session itself, and "
        "both morning answers. It's in your journal now.",
      );
    });
  });
}
