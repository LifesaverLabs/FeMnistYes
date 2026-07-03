// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/profile/cubit/profile_copy.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';

void main() {
  group('sub-screen router', () {
    test('pfGo opens; pfClose resets feedback state too', () {
      final ProfileCubit c = ProfileCubit()..pfGo(ProfileScreen.feedback);
      expect(c.state.pf, ProfileScreen.feedback);
      c
        ..fbCatTap('Bug')
        ..fbTextChanged('It broke')
        ..fbSend()
        ..pfClose();
      expect(c.state.pf, ProfileScreen.none);
      expect(c.state.fbSent, isFalse);
      expect(c.state.fbCat, '');
      expect(c.state.fbText, '');
    });
  });

  group('privacy toggles', () {
    test('research defaults off and flips', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.state.pcResearch, isFalse);
      c.pcResearchTap();
      expect(c.state.pcResearch, isTrue);
    });

    test('crash reports: null means TRUE; taps flip from there', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.state.pcCrash, isNull);
      expect(c.state.crashOn, isTrue, reason: 'null is treated as on');
      c.pcCrashTap();
      expect(c.state.pcCrash, isFalse);
      expect(c.state.crashOn, isFalse);
      c.pcCrashTap();
      expect(c.state.pcCrash, isTrue);
      expect(c.state.crashOn, isTrue);
    });
  });

  group('feedback guard (category + length > 2)', () {
    test('send blocked without category or with short text', () {
      final ProfileCubit c = ProfileCubit()..fbTextChanged('Long enough');
      expect(c.fbSendReady, isFalse);
      c.fbSend();
      expect(c.state.fbSent, isFalse);

      c
        ..fbCatTap('Idea')
        ..fbTextChanged('ab');
      expect(c.fbSendReady, isFalse);
      c.fbSend();
      expect(c.state.fbSent, isFalse);

      c.fbTextChanged('abc');
      expect(c.fbSendReady, isTrue);
      c.fbSend();
      expect(c.state.fbSent, isTrue);
    });
  });

  group('preference cycling (wrap-around)', () {
    test('language cycles through all 5 options and wraps', () {
      final ProfileCubit c = ProfileCubit();
      final List<String> seen = <String>[c.prLangVal];
      for (var i = 0; i < kPrefLang.length; i++) {
        c.prLangTap();
        seen.add(c.prLangVal);
      }
      expect(seen, <String>[
        'English',
        'Español',
        'Français',
        'Deutsch',
        '日本語',
        'English',
      ]);
    });

    test('coach / morning-after / drill / notif all wrap', () {
      final ProfileCubit c = ProfileCubit();
      for (var i = 0; i < kPrefCoach.length; i++) {
        c.prCoachTap();
      }
      expect(c.prCoachVal, 'Calm · quiet');

      c.prMaTimeTap();
      expect(c.prMaTimeVal, '9 AM');
      for (var i = 1; i < kPrefMaTime.length; i++) {
        c.prMaTimeTap();
      }
      expect(c.prMaTimeVal, '10 AM');

      c.prDrillTap();
      expect(c.prDrillVal, 'Monthly');

      c.prNotifTap();
      expect(c.prNotifVal, 'Standard — show a neutral title');
      c.prNotifTap();
      expect(c.prNotifVal, 'Silent — no alerts');
      c.prNotifTap();
      expect(c.prNotifVal, 'Discreet — no content on lock screen');
    });
  });

  group('account editor + avatar', () {
    test('initial derives from the trimmed name', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.state.acctName, 'Jess Chen');
      expect(c.acctInitial, 'J');
    });

    test('avatar cycles through 5 colors and wraps', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.acctAvColor, 0xFF5E7B60);
      c.acctPhotoNext();
      expect(c.acctAvColor, 0xFFC79A4B);
      for (var i = 1; i < kAvatarColors.length; i++) {
        c.acctPhotoNext();
      }
      expect(c.state.avIdx, 0);
      expect(c.acctAvColor, 0xFF5E7B60);
    });

    test('name editor opens with current value, saves trimmed', () {
      final ProfileCubit c = ProfileCubit()..edOpenName();
      expect(c.state.edField, EditField.name);
      expect(c.state.edDraft, 'Jess Chen');
      c.edChanged('  Jesse C  ');
      c.edSave();
      expect(c.state.acctName, 'Jesse C');
      expect(c.state.edField, EditField.none);
      expect(c.state.edDraft, isNull);
      expect(c.acctInitial, 'J');
    });

    test('empty draft cannot be saved', () {
      final ProfileCubit c = ProfileCubit()
        ..edOpenName()
        ..edChanged('   ');
      expect(c.edSaveReady, isFalse);
      c.edSave();
      expect(c.state.edField, EditField.name, reason: 'still editing');
      expect(c.state.acctName, 'Jess Chen');
    });

    test('pronouns editor saves; chips are the documented set', () {
      final ProfileCubit c = ProfileCubit()..edOpenPro();
      expect(c.state.edDraft, 'she / her');
      c.edChanged('they / them');
      c.edSave();
      expect(c.state.acctPro, 'they / them');
      expect(kPronounChips, <String>[
        'she / her',
        'he / him',
        'they / them',
        'she / they',
        'he / they',
      ]);
    });

    test('edClose discards the draft', () {
      final ProfileCubit c = ProfileCubit()
        ..edOpenName()
        ..edChanged('Someone Else')
        ..edClose();
      expect(c.state.edField, EditField.none);
      expect(c.state.edDraft, isNull);
      expect(c.state.acctName, 'Jess Chen');
    });
  });

  group('delete account (two-step + gated confirm)', () {
    test('open → arm → confirm', () {
      final ProfileCubit c = ProfileCubit()..delOpenFn();
      expect(c.state.delOpen, isTrue);
      expect(c.state.delArmed, isFalse);
      c.delArm();
      expect(c.state.delArmed, isTrue);
      c.delConfirm(); // run as the biometric gate's success callback
      expect(c.state.delOpen, isFalse);
      expect(c.state.delArmed, isFalse);
      expect(c.state.delDone, isTrue);
    });

    test('close disarms without deleting', () {
      final ProfileCubit c = ProfileCubit()
        ..delOpenFn()
        ..delArm()
        ..delClose();
      expect(c.state.delOpen, isFalse);
      expect(c.state.delArmed, isFalse);
      expect(c.state.delDone, isFalse);
    });
  });

  group('practice safewords (pw)', () {
    test('red → yellow → done → close', () {
      final ProfileCubit c = ProfileCubit()..pwOpen();
      expect(c.state.pw, PracticeStep.red);
      c.pwHeardRed();
      expect(c.state.pw, PracticeStep.yellow);
      c.pwHeardYellow();
      expect(c.state.pw, PracticeStep.done);
      c.pwClose();
      expect(c.state.pw, PracticeStep.none);
    });
  });

  group('change safewords (cw)', () {
    test("defaults are 'Red light' / 'Yellow'", () {
      final ProfileCubit c = ProfileCubit();
      expect(c.state.cwRedEffective, 'Red light');
      expect(c.state.cwYellowEffective, 'Yellow');
      expect(c.cwReady, isTrue, reason: 'unset words fall back to defaults');
    });

    test('a 1-char word blocks saving', () {
      final ProfileCubit c = ProfileCubit()
        ..cwOpen()
        ..cwRedChanged('X');
      expect(c.cwReady, isFalse);
      c.cwSave();
      expect(c.state.cw, ChangeWordsStep.edit);

      c.cwRedChanged('Crimson');
      expect(c.cwReady, isTrue);
      c.cwSave();
      expect(c.state.cw, ChangeWordsStep.saved);
      expect(c.state.cwRedEffective, 'Crimson');
    });

    test('cwPractice jumps straight into the practice flow', () {
      final ProfileCubit c = ProfileCubit()
        ..cwOpen()
        ..cwPractice();
      expect(c.state.cw, ChangeWordsStep.none);
      expect(c.state.pw, PracticeStep.red);
    });
  });

  group('voice re-record (0–3)', () {
    test('phrases use the effective safewords, defaults first', () {
      final ProfileCubit c = ProfileCubit()..rrOpenFn();
      expect(c.state.rrOpen, isTrue);
      expect(c.rrPhrase, '“Safeword, safeword”');
      expect(c.rrBtnLabel, 'Hold to record');
      c.rrRec();
      expect(c.rrPhrase, '“Yellow”');
      expect(c.rrBtnLabel, 'Record next phrase');
      c.rrRec();
      expect(c.rrPhrase, '“Red light”');
      c.rrRec();
      expect(c.rrPhrase, 'All three re-captured');
      expect(c.rrDone, isTrue);
      c.rrRec();
      expect(c.state.rrVoice, 3, reason: 'caps at 3');
      c.rrClose();
      expect(c.state.rrOpen, isFalse);
      expect(c.state.rrVoice, 0);
    });

    test('custom safewords flow into the re-record phrases', () {
      final ProfileCubit c = ProfileCubit()
        ..cwYellowChanged('Pause')
        ..cwRedChanged('Mayday')
        ..rrOpenFn()
        ..rrRec();
      expect(c.rrPhrase, '“Pause”');
      c.rrRec();
      expect(c.rrPhrase, '“Mayday”');
    });
  });

  group('bystander button (Flic)', () {
    test('pair flow: intro → found → done (+bbOn)', () {
      final ProfileCubit c = ProfileCubit()..bbOpen();
      expect(c.state.bb, BystanderStep.intro);
      c.bbScan();
      expect(c.state.bb, BystanderStep.found);
      c.bbConnect();
      expect(c.state.bb, BystanderStep.done);
      expect(c.state.bbOn, isTrue);
      c.bbClose();
      expect(c.state.bb, BystanderStep.none);
    });

    test('order flow: order → ordered (+bbOrdered)', () {
      final ProfileCubit c = ProfileCubit()
        ..bbOpen()
        ..bbOrder();
      expect(c.state.bb, BystanderStep.order);
      c.bbPay();
      expect(c.state.bb, BystanderStep.ordered);
      expect(c.state.bbOrdered, isTrue);
    });

    test('row strings verbatim: off / ordered / on', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.bbRowSub, r'Flic — press anytime for silent help · $30 in-app');
      c
        ..bbOpen()
        ..bbOrder()
        ..bbPay();
      expect(c.bbRowSub, 'On the way — arrives Mon, Jul 8 · pair it then');
      c
        ..bbScan()
        ..bbConnect();
      expect(c.bbRowSub, 'Safer Yes #A4F2 · under the pillow · 92% battery');
    });
  });

  group('voice check (vc)', () {
    test('menu → test → result marks fresh; strings verbatim', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.vcStatusLine, 'Verified 3 days ago · strong match');
      expect(c.vcRowSub, 'Your voice, verified 3 days ago');

      c.vcOpen();
      expect(c.state.vc, VoiceCheckStep.menu);
      c.vcTest();
      expect(c.state.vc, VoiceCheckStep.test);
      c.vcResult();
      expect(c.state.vc, VoiceCheckStep.result);
      expect(c.state.vcFresh, isTrue);
      expect(c.vcStatusLine, 'Verified just now · strong match');
      expect(c.vcRowSub, 'Your voice, verified just now');

      c.vcBackMenu();
      expect(c.state.vc, VoiceCheckStep.menu);
      c.vcClose();
      expect(c.state.vc, VoiceCheckStep.none);
    });
  });

  group('packages list constant', () {
    test('12 entries with the documented licenses', () {
      expect(kPackagesList, hasLength(12));
      expect(kPackagesList.first, (name: 'Flutter', license: 'BSD-3'));
      expect(kPackagesList[1], (name: 'sherpa-onnx', license: 'Apache-2.0'));
      expect(kPackagesList.last, (name: 'lottie', license: 'Apache-2.0'));
    });
  });
}
