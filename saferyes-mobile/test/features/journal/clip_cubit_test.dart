// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';

void main() {
  group('clip state machine (spec 07 §4.14)', () {
    test('initial: idle, sealed status line', () {
      final s = ClipCubit().state;
      expect(s.stage, ClipStage.idle);
      expect(s.isIdle, isTrue);
      expect(s.statusLine, 'Sealed & encrypted · auto-deletes Jul 22');
      expect(s.replayable, isTrue);
      expect(s.plays, 0);
    });

    blocTest<ClipCubit, ClipState>(
      'keep is unilateral: idle → kept',
      build: ClipCubit.new,
      act: (final c) => c.keep(),
      verify: (final c) {
        expect(c.state.stage, ClipStage.kept);
        expect(
          c.state.statusLine,
          'Kept — no auto-delete. Either of you can still remove it.',
        );
        expect(c.state.replayable, isTrue);
      },
    );

    blocTest<ClipCubit, ClipState>(
      'delStart opens the confirm sheet without changing the stage',
      build: ClipCubit.new,
      act: (final c) => c.delStart(),
      verify: (final c) {
        expect(c.state.delConfirmOpen, isTrue);
        expect(c.state.stage, ClipStage.idle);
      },
    );

    blocTest<ClipCubit, ClipState>(
      'delCancel keeps the clip',
      build: ClipCubit.new,
      act: (final c) => c
        ..delStart()
        ..delCancel(),
      verify: (final c) {
        expect(c.state.delConfirmOpen, isFalse);
        expect(c.state.stage, ClipStage.idle);
      },
    );

    blocTest<ClipCubit, ClipState>(
      'delSend: idle → delSent, waiting on the partner',
      build: ClipCubit.new,
      act: (final c) => c
        ..delStart()
        ..delSend(),
      verify: (final c) {
        expect(c.state.stage, ClipStage.delSent);
        expect(c.state.delConfirmOpen, isFalse);
        expect(
          c.state.statusLine,
          'Delete requested — waiting for your partner to confirm on their phone',
        );
      },
    );

    blocTest<ClipCubit, ClipState>(
      'kept → delSent → gone (partner confirms)',
      build: ClipCubit.new,
      act: (final c) => c
        ..keep()
        ..delStart()
        ..delSend()
        ..partnerConfirm(),
      verify: (final c) {
        expect(c.state.stage, ClipStage.gone);
        expect(c.state.statusLine, 'Deleted on both phones · nothing remains');
        expect(c.state.replayable, isFalse);
      },
    );
  });

  group('replay covenant (spec 07 §4.14 / spec 03 §8)', () {
    test('playLine before any plays is verbatim', () {
      expect(
        ClipCubit().state.playLine,
        'For your eyes — or a trusted professional’s',
      );
    });

    blocTest<ClipCubit, ClipState>(
      'playOpen resets the agreement every time',
      build: ClipCubit.new,
      act: (final c) => c
        ..playOpen()
        ..covenantToggle()
        ..playCancel()
        ..playOpen(),
      verify: (final c) {
        expect(c.state.covenantOpen, isTrue);
        expect(c.state.covenantAgree, isFalse);
      },
    );

    blocTest<ClipCubit, ClipState>(
      'playStart is guarded by the covenant agreement',
      build: ClipCubit.new,
      act: (final c) => c
        ..playOpen()
        ..playStart(),
      verify: (final c) {
        expect(c.state.playerOn, isFalse);
        expect(c.state.plays, 0);
        expect(c.state.covenantOpen, isTrue);
      },
    );

    blocTest<ClipCubit, ClipState>(
      'agreed playStart opens the player, starts playback, counts the open',
      build: ClipCubit.new,
      act: (final c) => c
        ..playOpen()
        ..covenantToggle()
        ..playStart(),
      verify: (final c) {
        expect(c.state.covenantOpen, isFalse);
        expect(c.state.playerOn, isTrue);
        expect(c.state.playing, isTrue);
        expect(c.state.plays, 1);
        expect(c.state.playLine, 'Opened 1× · your partner notified each time');
        expect(
          c.state.loggedLine,
          'Opened 1× · logged Jul 3 · your partner has been notified.',
        );
        expect(c.state.elapsed, '0:11');
        expect(c.state.playGlyph, 'pause');
      },
    );

    blocTest<ClipCubit, ClipState>(
      'playToggle pauses; playDone closes the player',
      build: ClipCubit.new,
      act: (final c) => c
        ..playOpen()
        ..covenantToggle()
        ..playStart()
        ..playToggle()
        ..playDone(),
      verify: (final c) {
        expect(c.state.playing, isFalse);
        expect(c.state.playerOn, isFalse);
        expect(c.state.elapsed, '0:00');
        expect(c.state.playGlyph, 'play_arrow');
      },
    );

    blocTest<ClipCubit, ClipState>(
      'every unlock increments the persistent play counter',
      build: ClipCubit.new,
      act: (final c) => c
        ..playOpen()
        ..covenantToggle()
        ..playStart()
        ..playDone()
        ..playOpen()
        ..covenantToggle()
        ..playStart(),
      verify: (final c) {
        expect(c.state.plays, 2);
        expect(c.state.playLine, 'Opened 2× · your partner notified each time');
      },
    );

    blocTest<ClipCubit, ClipState>(
      'covenantToggle flips back off and re-guards playStart',
      build: ClipCubit.new,
      act: (final c) => c
        ..playOpen()
        ..covenantToggle()
        ..covenantToggle()
        ..playStart(),
      verify: (final c) => expect(c.state.plays, 0),
    );
  });

  group('waveform (spec 07 §4.14)', () {
    test('42 bars with height 8 + round(|sin(i×1.7 + 0.6)| × 46)', () {
      final heights = clipWaveHeights();
      expect(heights, hasLength(42));
      expect(heights[0], 34); // 8 + round(|sin(0.6)|·46) = 8 + 26
      expect(heights[1], 42); // 8 + round(|sin(2.3)|·46) = 8 + 34
      expect(heights[2], 43); // 8 + round(|sin(4.0)|·46) = 8 + 35
      for (final h in heights) {
        expect(h, inInclusiveRange(8, 54));
      }
    });
  });
}
