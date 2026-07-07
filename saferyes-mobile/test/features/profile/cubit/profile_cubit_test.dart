// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/flic/flic_button_service.dart';
import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/features/profile/cubit/profile_copy.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/cubit/profile_state.dart';

/// A fake Flic seam whose scan surfaces a button on demand (or fails to start).
class _FakeFlic implements FlicButtonService {
  _FakeFlic({this.scanThrows = false});

  final bool scanThrows;
  final StreamController<FlicButtonRef> _discovered =
      StreamController<FlicButtonRef>.broadcast();
  int scans = 0;

  void discover(final String uuid) =>
      _discovered.add(FlicButtonRef(uuid: uuid));

  @override
  Stream<FlicAction> get actions => const Stream<FlicAction>.empty();
  @override
  Stream<FlicButtonRef> get discovered => _discovered.stream;
  @override
  Future<void> start() async {}
  @override
  Future<void> scanAndPair() async {
    scans++;
    if (scanThrows) {
      throw StateError('bluetooth off');
    }
  }

  @override
  Future<void> dispose() async => _discovered.close();
}

void main() {
  group('sub-screen router', () {
    test('goToScreen opens; closeScreen resets feedback state too', () {
      final ProfileCubit c = ProfileCubit()..goToScreen(ProfileScreen.feedback);
      expect(c.state.screen, ProfileScreen.feedback);
      c
        ..feedbackCategoryTap('Bug')
        ..feedbackTextChanged('It broke')
        ..feedbackSend()
        ..closeScreen();
      expect(c.state.screen, ProfileScreen.none);
      expect(c.state.feedbackSent, isFalse);
      expect(c.state.feedbackCategory, '');
      expect(c.state.feedbackText, '');
    });
  });

  group('privacy toggles', () {
    test('research defaults off and flips', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.state.researchSharing, isFalse);
      c.researchSharingTap();
      expect(c.state.researchSharing, isTrue);
    });

    test('crash reports: null means TRUE; taps flip from there', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.state.crashReports, isNull);
      expect(c.state.crashOn, isTrue, reason: 'null is treated as on');
      c.crashReportsTap();
      expect(c.state.crashReports, isFalse);
      expect(c.state.crashOn, isFalse);
      c.crashReportsTap();
      expect(c.state.crashReports, isTrue);
      expect(c.state.crashOn, isTrue);
    });
  });

  group('feedback guard (category + length > 2)', () {
    test('send blocked without category or with short text', () {
      final ProfileCubit c = ProfileCubit()..feedbackTextChanged('Long enough');
      expect(c.feedbackSendReady, isFalse);
      c.feedbackSend();
      expect(c.state.feedbackSent, isFalse);

      c
        ..feedbackCategoryTap('Idea')
        ..feedbackTextChanged('ab');
      expect(c.feedbackSendReady, isFalse);
      c.feedbackSend();
      expect(c.state.feedbackSent, isFalse);

      c.feedbackTextChanged('abc');
      expect(c.feedbackSendReady, isTrue);
      c.feedbackSend();
      expect(c.state.feedbackSent, isTrue);
    });
  });

  group('preference cycling (wrap-around)', () {
    test('language cycles through all 5 options and wraps', () {
      final ProfileCubit c = ProfileCubit();
      final List<String> seen = <String>[c.prefLanguageValue];
      for (var i = 0; i < kPrefLanguage.length; i++) {
        c.prefLanguageTap();
        seen.add(c.prefLanguageValue);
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
        c.prefCoachTap();
      }
      expect(c.prefCoachValue, 'Calm · quiet');

      c.prefMorningAfterTimeTap();
      expect(c.prefMorningAfterTimeValue, '9 AM');
      for (var i = 1; i < kPrefMorningAfterTime.length; i++) {
        c.prefMorningAfterTimeTap();
      }
      expect(c.prefMorningAfterTimeValue, '10 AM');

      c.prefDrillTap();
      expect(c.prefDrillValue, 'Monthly');

      c.prefNotificationsTap();
      expect(c.prefNotificationsValue, 'Standard — show a neutral title');
      c.prefNotificationsTap();
      expect(c.prefNotificationsValue, 'Silent — no alerts');
      c.prefNotificationsTap();
      expect(c.prefNotificationsValue, 'Discreet — no content on lock screen');
    });
  });

  group('account editor + avatar', () {
    test('initial derives from the trimmed name', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.state.accountName, 'Jess Chen');
      expect(c.accountInitial, 'J');
    });

    test('avatar cycles through 5 colors and wraps', () {
      final ProfileCubit c = ProfileCubit();
      expect(c.accountAvatarColor, 0xFF5E7B60);
      c.accountPhotoNext();
      expect(c.accountAvatarColor, 0xFFC79A4B);
      for (var i = 1; i < kAvatarColors.length; i++) {
        c.accountPhotoNext();
      }
      expect(c.state.avatarColorIndex, 0);
      expect(c.accountAvatarColor, 0xFF5E7B60);
    });

    test('name editor opens with current value, saves trimmed', () {
      final ProfileCubit c = ProfileCubit()..editOpenName();
      expect(c.state.editField, EditField.name);
      expect(c.state.editDraft, 'Jess Chen');
      c.editChanged('  Jesse C  ');
      c.editSave();
      expect(c.state.accountName, 'Jesse C');
      expect(c.state.editField, EditField.none);
      expect(c.state.editDraft, isNull);
      expect(c.accountInitial, 'J');
    });

    test('empty draft cannot be saved', () {
      final ProfileCubit c = ProfileCubit()
        ..editOpenName()
        ..editChanged('   ');
      expect(c.editSaveReady, isFalse);
      c.editSave();
      expect(c.state.editField, EditField.name, reason: 'still editing');
      expect(c.state.accountName, 'Jess Chen');
    });

    test('pronouns editor saves; chips are the documented set', () {
      final ProfileCubit c = ProfileCubit()..editOpenPronouns();
      expect(c.state.editDraft, 'she / her');
      c.editChanged('they / them');
      c.editSave();
      expect(c.state.accountPronouns, 'they / them');
      expect(kPronounChips, <String>[
        'she / her',
        'he / him',
        'they / them',
        'she / they',
        'he / they',
      ]);
    });

    test('editClose discards the draft', () {
      final ProfileCubit c = ProfileCubit()
        ..editOpenName()
        ..editChanged('Someone Else')
        ..editClose();
      expect(c.state.editField, EditField.none);
      expect(c.state.editDraft, isNull);
      expect(c.state.accountName, 'Jess Chen');
    });
  });

  group('delete account (two-step + gated confirm)', () {
    test('open → arm → confirm', () {
      final ProfileCubit c = ProfileCubit()..openDelete();
      expect(c.state.deleteOpen, isTrue);
      expect(c.state.deleteArmed, isFalse);
      c.armDelete();
      expect(c.state.deleteArmed, isTrue);
      c.confirmDelete(); // run as the biometric gate's success callback
      expect(c.state.deleteOpen, isFalse);
      expect(c.state.deleteArmed, isFalse);
      expect(c.state.deleteDone, isTrue);
    });

    test('close disarms without deleting', () {
      final ProfileCubit c = ProfileCubit()
        ..openDelete()
        ..armDelete()
        ..closeDelete();
      expect(c.state.deleteOpen, isFalse);
      expect(c.state.deleteArmed, isFalse);
      expect(c.state.deleteDone, isFalse);
    });
  });

  group('practice safewords', () {
    test('red → yellow → done → close', () {
      final ProfileCubit c = ProfileCubit()..practiceOpen();
      expect(c.state.practiceStep, PracticeStep.red);
      c.practiceHeardRed();
      expect(c.state.practiceStep, PracticeStep.yellow);
      c.practiceHeardYellow();
      expect(c.state.practiceStep, PracticeStep.done);
      c.practiceClose();
      expect(c.state.practiceStep, PracticeStep.none);
    });
  });

  group('change safewords', () {
    test("defaults are 'Red light' / 'Yellow'", () {
      final ProfileCubit c = ProfileCubit();
      expect(c.state.changeWordsRedEffective, 'Red light');
      expect(c.state.changeWordsYellowEffective, 'Yellow');
      expect(
        c.changeWordsReady,
        isTrue,
        reason: 'unset words fall back to defaults',
      );
    });

    test('a 1-char word blocks saving', () {
      final ProfileCubit c = ProfileCubit()
        ..changeWordsOpen()
        ..changeWordsRedChanged('X');
      expect(c.changeWordsReady, isFalse);
      c.changeWordsSave();
      expect(c.state.changeWordsStep, ChangeWordsStep.edit);

      c.changeWordsRedChanged('Crimson');
      expect(c.changeWordsReady, isTrue);
      c.changeWordsSave();
      expect(c.state.changeWordsStep, ChangeWordsStep.saved);
      expect(c.state.changeWordsRedEffective, 'Crimson');
    });

    test('changeWordsPractice jumps straight into the practice flow', () {
      final ProfileCubit c = ProfileCubit()
        ..changeWordsOpen()
        ..changeWordsPractice();
      expect(c.state.changeWordsStep, ChangeWordsStep.none);
      expect(c.state.practiceStep, PracticeStep.red);
    });
  });

  group('voice re-record (0–3)', () {
    test('phrases use the effective safewords, defaults first', () {
      final ProfileCubit c = ProfileCubit()..openReRecord();
      expect(c.state.reRecordOpen, isTrue);
      expect(c.reRecordPhrase, '“Safeword, safeword — this is my voice, and I want Safer Yes to know it well.”');
      expect(c.reRecordButtonLabel, 'Hold to record');
      c.reRecordCapture();
      expect(c.reRecordPhrase, '“Yellow. Yellow.”');
      expect(c.reRecordButtonLabel, 'Record next phrase');
      c.reRecordCapture();
      expect(c.reRecordPhrase, '“Red light. Red light.” — then once more in a whisper');
      c.reRecordCapture();
      expect(c.reRecordPhrase, 'All three re-captured');
      expect(c.reRecordDone, isTrue);
      c.reRecordCapture();
      expect(c.state.reRecordCount, 3, reason: 'caps at 3');
      c.closeReRecord();
      expect(c.state.reRecordOpen, isFalse);
      expect(c.state.reRecordCount, 0);
    });

    test('custom safewords flow into the re-record phrases', () {
      final ProfileCubit c = ProfileCubit()
        ..changeWordsYellowChanged('Pause')
        ..changeWordsRedChanged('Mayday')
        ..openReRecord()
        ..reRecordCapture();
      expect(c.reRecordPhrase, '“Pause. Pause.”');
      c.reRecordCapture();
      expect(c.reRecordPhrase, '“Mayday. Mayday.” — then once more in a whisper');
    });
  });

  group('bystander button (Flic)', () {
    test('pair flow: intro → found → done (+bystanderPaired)', () {
      final ProfileCubit c = ProfileCubit()..bystanderOpen();
      expect(c.state.bystanderStep, BystanderStep.intro);
      c.bystanderScan();
      expect(c.state.bystanderStep, BystanderStep.found);
      c.bystanderConnect();
      expect(c.state.bystanderStep, BystanderStep.done);
      expect(c.state.bystanderPaired, isTrue);
      c.bystanderClose();
      expect(c.state.bystanderStep, BystanderStep.none);
    });

    test('order flow: order → ordered (+bystanderOrdered)', () {
      final ProfileCubit c = ProfileCubit()
        ..bystanderOpen()
        ..bystanderOrder();
      expect(c.state.bystanderStep, BystanderStep.order);
      c.bystanderPay();
      expect(c.state.bystanderStep, BystanderStep.ordered);
      expect(c.state.bystanderOrdered, isTrue);
    });

    test('row strings verbatim: off / ordered / on', () {
      final ProfileCubit c = ProfileCubit();
      expect(
        c.bystanderRowSub,
        r'Flic — press anytime for silent help · $30 in-app',
      );
      c
        ..bystanderOpen()
        ..bystanderOrder()
        ..bystanderPay();
      expect(
        c.bystanderRowSub,
        'On the way — arrives Mon, Jul 8 · pair it then',
      );
      c
        ..bystanderScan()
        ..bystanderConnect();
      expect(
        c.bystanderRowSub,
        'Safer Yes #A4F2 · under the pillow · 92% battery',
      );
    });

    test(
      'real scan: intro → scanning → (button found) → found with its id',
      () async {
        final _FakeFlic flic = _FakeFlic();
        final ProfileCubit c = ProfileCubit(flicButton: flic)..bystanderOpen();

        c.bystanderScan();
        expect(c.state.bystanderStep, BystanderStep.scanning);
        await Future<void>.delayed(Duration.zero);
        expect(flic.scans, 1);

        flic.discover('AA:BB:CC:DD:12:A4F2');
        await Future<void>.delayed(Duration.zero);
        expect(c.state.bystanderStep, BystanderStep.found);
        expect(c.state.bystanderButtonId, '#A4F2');

        c.bystanderConnect();
        expect(c.state.bystanderStep, BystanderStep.done);
        expect(c.state.bystanderPaired, isTrue);

        c.bystanderClose();
        expect(c.state.bystanderButtonId, isNull);
        await c.close();
        await flic.dispose();
      },
    );

    test('real scan that fails to start falls back to intro', () async {
      final _FakeFlic flic = _FakeFlic(scanThrows: true);
      final ProfileCubit c = ProfileCubit(flicButton: flic)..bystanderOpen();

      c.bystanderScan();
      expect(c.state.bystanderStep, BystanderStep.scanning);
      await Future<void>.delayed(Duration.zero);
      expect(c.state.bystanderStep, BystanderStep.intro);

      await c.close();
      await flic.dispose();
    });

    test(
      'a discovery is ignored when the pairing flow is not on screen',
      () async {
        final _FakeFlic flic = _FakeFlic();
        final ProfileCubit c = ProfileCubit(flicButton: flic);

        flic.discover('AA:BB:CC:DD:12:9999');
        await Future<void>.delayed(Duration.zero);
        expect(c.state.bystanderStep, BystanderStep.none);
        expect(c.state.bystanderButtonId, isNull);

        await c.close();
        await flic.dispose();
      },
    );
  });

  group('voice check', () {
    test('menu → test → result marks fresh; strings verbatim', () async {
      final ProfileCubit c = ProfileCubit();
      expect(c.voiceCheckStatusLine, 'Verified 3 days ago · strong match');
      expect(c.voiceCheckRowSub, 'Your voice, verified 3 days ago');

      c.voiceCheckOpen();
      expect(c.state.voiceCheckStep, VoiceCheckStep.menu);
      c.voiceCheckTest();
      expect(c.state.voiceCheckStep, VoiceCheckStep.test);
      await c.voiceCheckRun();
      expect(c.state.voiceCheckStep, VoiceCheckStep.result);
      expect(c.state.voiceCheckFresh, isTrue);
      expect(c.state.voiceCheckPassed, isTrue);
      expect(c.voiceCheckStatusLine, 'Verified just now · strong match');
      expect(c.voiceCheckRowSub, 'Your voice, verified just now');

      c.voiceCheckBackMenu();
      expect(c.state.voiceCheckStep, VoiceCheckStep.menu);
      c.voiceCheckClose();
      expect(c.state.voiceCheckStep, VoiceCheckStep.none);
    });
  });

  group('packages list constant', () {
    test('is the real shipped dependency set with SPDX licenses', () {
      // The real runtime dependency closure (dev/test tooling excluded).
      expect(kPackagesList, hasLength(201));
      // Every entry names a package and a non-empty SPDX license.
      expect(
        kPackagesList.every(
          (final p) => p.name.isNotEmpty && p.license.isNotEmpty,
        ),
        isTrue,
      );
      // Sorted case-insensitively by name (stable, readable listing).
      final List<String> names = kPackagesList
          .map((final p) => p.name.toLowerCase())
          .toList();
      expect(names, orderedEquals(<String>[...names]..sort()));
      // Spot-check a few real, recognizable dependencies + their licenses.
      expect(
        kPackagesList,
        containsAll(<PackageRow>[
          (name: 'flutter', license: 'BSD-3-Clause'),
          (name: 'sherpa_onnx', license: 'Apache-2.0'),
          (name: 'flutter_bloc', license: 'MIT'),
        ]),
      );
      // The fabricated placeholders are gone (they were never dependencies).
      expect(
        kPackagesList.map((final p) => p.name),
        isNot(anyElement(anyOf('lottie', 'flutter_blue_plus'))),
      );
    });
  });
}
