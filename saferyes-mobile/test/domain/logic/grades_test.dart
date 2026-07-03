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
    test('resolveGradeIndex defaults null to 2', () {
      expect(resolveGradeIndex(null), 2);
      expect(resolveGradeIndex(0), 0);
      expect(resolveGradeIndex(4), 4);
    });

    test('sessionGradeLabel maps indices to grades', () {
      expect(sessionGradeLabel(null), 'A');
      expect(sessionGradeLabel(0), 'B');
      expect(sessionGradeLabel(1), 'A−');
      expect(sessionGradeLabel(3), 'A+');
      expect(sessionGradeLabel(4), 'A++');
    });

    test('a green raises one step, capped at A++', () {
      expect(raiseGrade(0), 1);
      expect(raiseGrade(2), 3);
      expect(raiseGrade(3), 4);
      expect(raiseGrade(4), 4);
    });

    test('a yellow costs two steps, floored at 0', () {
      expect(lowerGradeForYellow(4), 2);
      expect(lowerGradeForYellow(2), 0);
      expect(lowerGradeForYellow(1), 0);
      expect(lowerGradeForYellow(0), 0);
    });

    test('bar fraction is (gradeIndex+1)/5', () {
      expect(gradeBarFraction(0), closeTo(0.2, 1e-12));
      expect(gradeBarFraction(2), closeTo(0.6, 1e-12));
      expect(gradeBarFraction(4), 1);
    });
  });

  group('gradeColor', () {
    test('gradeIndex>=3 green, ==2 neutral, lower amber', () {
      expect(gradeColor(4), 0xFF8FBE97);
      expect(gradeColor(3), 0xFF8FBE97);
      expect(gradeColor(2), 0xFFCBD4C9);
      expect(gradeColor(1), 0xFFD9A648);
      expect(gradeColor(0), 0xFFD9A648);
    });
  });

  group('gradeNote', () {
    test('caution wins regardless of grade', () {
      for (var gradeIndex = 0; gradeIndex <= 4; gradeIndex++) {
        expect(
          gradeNote(gradeIndex: gradeIndex, caution: true),
          'Yellow heard — slowing down, checking in',
        );
      }
    });

    test('grade-driven notes, verbatim', () {
      expect(
        gradeNote(gradeIndex: 4, caution: false),
        'Ovation — both phones heard a clear yes',
      );
      expect(
        gradeNote(gradeIndex: 3, caution: false),
        'Enthusiasm heard — score rising',
      );
      expect(gradeNote(gradeIndex: 2, caution: false), 'All green · steady');
      expect(
        gradeNote(gradeIndex: 1, caution: false),
        'Recovering — keep talking to each other',
      );
      expect(
        gradeNote(gradeIndex: 0, caution: false),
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

  group('morning-after ratingToGradeMap', () {
    test('maps ratings exactly', () {
      expect(ratingToGradeMap, {
        'Wonderful': 'A+',
        'Good': 'A',
        'NotRight': 'B−',
      });
    });

    test('B− uses the Unicode minus sign (U+2212)', () {
      expect(ratingToGradeMap['NotRight']!.codeUnitAt(1), 0x2212);
    });
  });

  group('morningAfterGrade', () {
    test('an override always wins', () {
      expect(
        morningAfterGrade(overrideGrade: 'B+', rating: 'Wonderful'),
        'B+',
      );
      expect(morningAfterGrade(overrideGrade: 'C', rating: 'Good'), 'C');
    });

    test('empty override falls through to the rating', () {
      expect(morningAfterGrade(overrideGrade: '', rating: 'Wonderful'), 'A+');
      expect(morningAfterGrade(rating: 'Good'), 'A');
      expect(morningAfterGrade(rating: 'NotRight'), 'B−');
    });

    test("defaults to 'A' when nothing is known", () {
      expect(morningAfterGrade(), 'A');
      expect(morningAfterGrade(rating: 'Whatever'), 'A');
    });
  });

  group('morningAfterGradeColor', () {
    test('A+ is go-green, other A grades sage, the rest amber', () {
      expect(morningAfterGradeColor('A+'), 0xFF55875D);
      expect(morningAfterGradeColor('A'), 0xFF5E7B60);
      expect(morningAfterGradeColor('A−'), 0xFF5E7B60);
      expect(morningAfterGradeColor('A++'), 0xFF5E7B60);
      expect(morningAfterGradeColor('B+'), 0xFFC1902F);
      expect(morningAfterGradeColor('B−'), 0xFFC1902F);
      expect(morningAfterGradeColor('C'), 0xFFC1902F);
    });
  });

  group('morning-after done copy', () {
    test('titles, verbatim', () {
      expect(
        morningAfterDoneTitle('NotRight'),
        'Logged — thanks for being honest',
      );
      expect(morningAfterDoneTitle('Wonderful'), 'Logged — all clear');
      expect(morningAfterDoneTitle('Good'), 'Logged — all clear');
    });

    test('NotRight sub, verbatim', () {
      expect(
        morningAfterDoneSub('NotRight'),
        '“Not right” caps last night at B− before session cues — yellows or '
        'a red pull it lower. Honest scores keep the whole system honest.',
      );
    });

    test('Good sub, verbatim', () {
      expect(
        morningAfterDoneSub('Good'),
        "A solid A. Last night's score blends your check-in, the session "
        'cues, and both morning answers.',
      );
    });

    test('default sub, verbatim', () {
      expect(
        morningAfterDoneSub('Wonderful'),
        "Last night's score blends your check-in, the session itself, and "
        "both morning answers. It's in your journal now.",
      );
    });
  });
}
