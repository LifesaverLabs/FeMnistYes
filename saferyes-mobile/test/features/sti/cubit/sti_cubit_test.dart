// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_copy.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/cubit/sti_state.dart';

/// Captures the parse-timer seam so tests fire the 1600 ms callback manually.
class _TimerRecorder {
  final List<Duration> durations = [];
  final List<void Function()> callbacks = [];
  final List<_FakeTimer> timers = [];

  Timer start(final Duration duration, final void Function() callback) {
    durations.add(duration);
    callbacks.add(callback);
    final t = _FakeTimer();
    timers.add(t);
    return t;
  }

  void fireLast() => callbacks.last();
}

class _FakeTimer implements Timer {
  bool cancelled = false;

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 0;
}

void main() {
  late _TimerRecorder timers;

  StiCubit build() => StiCubit(startTimer: timers.start);

  setUp(() => timers = _TimerRecorder());

  group('navigation', () {
    blocTest<StiCubit, StiState>(
      'open shows the intro; dismiss returns to none keeping answers',
      build: build,
      act: (final cubit) => cubit
        ..open()
        ..ltTap(LastTested.recent)
        ..dismiss(),
      verify: (final cubit) {
        expect(cubit.state.step, StiStep.none);
        expect(cubit.state.isOpen, isFalse);
        expect(cubit.state.lt, LastTested.recent);
        expect(cubit.state.done, isFalse);
      },
    );

    blocTest<StiCubit, StiState>(
      'mineNext is blocked until BOTH last-tested and celibacy are answered',
      build: build,
      seed: () => const StiState(step: StiStep.mine),
      act: (final cubit) => cubit.mineNext(),
      expect: () => const <StiState>[],
    );

    blocTest<StiCubit, StiState>(
      'mineNext is still blocked with only last-tested answered',
      build: build,
      seed: () => const StiState(step: StiStep.mine, lt: LastTested.year),
      act: (final cubit) => cubit.mineNext(),
      expect: () => const <StiState>[],
    );

    blocTest<StiCubit, StiState>(
      'mineNext advances to share once both are answered',
      build: build,
      seed: () => const StiState(
        step: StiStep.mine,
        lt: LastTested.year,
        cel: Celibacy.yes,
      ),
      act: (final cubit) => cubit.mineNext(),
      verify: (final cubit) => expect(cubit.state.step, StiStep.share),
    );

    blocTest<StiCubit, StiState>(
      'shareNext is blocked without a sharing level',
      build: build,
      seed: () => const StiState(step: StiStep.share),
      act: (final cubit) => cubit.shareNext(),
      expect: () => const <StiState>[],
    );

    blocTest<StiCubit, StiState>(
      'shareNext advances to talk once a level is chosen',
      build: build,
      seed: () => const StiState(step: StiStep.share, sh: ShareLevel.full),
      act: (final cubit) => cubit.shareNext(),
      verify: (final cubit) => expect(cubit.state.step, StiStep.talk),
    );

    blocTest<StiCubit, StiState>(
      'complete seals the topic',
      build: build,
      seed: () => const StiState(step: StiStep.finish),
      act: (final cubit) => cubit.complete(),
      verify: (final cubit) {
        expect(cubit.state.step, StiStep.none);
        expect(cubit.state.done, isTrue);
      },
    );
  });

  group('mutual-satisfaction gate truth table', () {
    StiState gate(final SatAnswer you, final SatAnswer sam) =>
        StiState(satYou: you, satSam: sam);

    test('nobody answered → waiting', () {
      const s = StiState();
      expect(s.satBothAnswered, isFalse);
      expect(s.satBothYes, isFalse);
      expect(s.satNeedsMore, isFalse);
      expect(s.satWaiting, isTrue);
      expect(s.satMoreWho, '');
    });

    test('yes / unanswered → still waiting', () {
      final s = gate(SatAnswer.yes, SatAnswer.none);
      expect(s.satBothAnswered, isFalse);
      expect(s.satBothYes, isFalse);
      expect(s.satNeedsMore, isFalse);
      expect(s.satWaiting, isTrue);
    });

    test('unanswered / yes → still waiting', () {
      final s = gate(SatAnswer.none, SatAnswer.yes);
      expect(s.satWaiting, isTrue);
    });

    test('yes / yes → both yes, seal surfaced', () {
      final s = gate(SatAnswer.yes, SatAnswer.yes);
      expect(s.satBothAnswered, isTrue);
      expect(s.satBothYes, isTrue);
      expect(s.satNeedsMore, isFalse);
      expect(s.satWaiting, isFalse);
    });

    test("more / unanswered → needs more, 'You want'", () {
      final s = gate(SatAnswer.more, SatAnswer.none);
      expect(s.satNeedsMore, isTrue);
      expect(s.satWaiting, isFalse);
      expect(s.satMoreWho, 'You');
      expect(s.satMoreVerb, 'want');
    });

    test("unanswered / more → needs more, 'Sam wants'", () {
      final s = gate(SatAnswer.none, SatAnswer.more);
      expect(s.satNeedsMore, isTrue);
      expect(s.satMoreWho, 'Sam');
      expect(s.satMoreVerb, 'wants');
    });

    test("more / more → 'You both want'", () {
      final s = gate(SatAnswer.more, SatAnswer.more);
      expect(s.satMoreWho, 'You both');
      expect(s.satMoreVerb, 'want');
    });

    test("yes / more → needs more, 'Sam wants'", () {
      final s = gate(SatAnswer.yes, SatAnswer.more);
      expect(s.satBothYes, isFalse);
      expect(s.satNeedsMore, isTrue);
      expect(s.satMoreWho, 'Sam');
      expect(s.satMoreVerb, 'wants');
    });

    test("more / yes → needs more, 'You want'", () {
      final s = gate(SatAnswer.more, SatAnswer.yes);
      expect(s.satNeedsMore, isTrue);
      expect(s.satMoreWho, 'You');
      expect(s.satMoreVerb, 'want');
    });

    blocTest<StiCubit, StiState>(
      'answers are freely changeable — the new chip overwrites',
      build: build,
      act: (final cubit) => cubit
        ..satYouTap(SatAnswer.yes)
        ..satYouTap(SatAnswer.more)
        ..satSamTap(SatAnswer.more)
        ..satSamTap(SatAnswer.yes),
      verify: (final cubit) {
        expect(cubit.state.satYou, SatAnswer.more);
        expect(cubit.state.satSam, SatAnswer.yes);
      },
    );

    blocTest<StiCubit, StiState>(
      'satSeal is a no-op unless both said yes',
      build: build,
      seed: () => const StiState(
        step: StiStep.satisfy,
        satYou: SatAnswer.yes,
        satSam: SatAnswer.more,
      ),
      act: (final cubit) => cubit.satSeal(),
      expect: () => const <StiState>[],
    );

    blocTest<StiCubit, StiState>(
      'satSeal advances to finish when both said yes',
      build: build,
      seed: () => const StiState(
        step: StiStep.satisfy,
        satYou: SatAnswer.yes,
        satSam: SatAnswer.yes,
      ),
      act: (final cubit) => cubit.satSeal(),
      verify: (final cubit) => expect(cubit.state.step, StiStep.finish),
    );
  });

  group('verified panels — merge rules', () {
    blocTest<StiCubit, StiState>(
      'openVerify with nothing imported lands on the idle sub-state',
      build: build,
      act: (final cubit) => cubit.openVerify(),
      verify: (final cubit) {
        expect(cubit.state.step, StiStep.verify);
        expect(cubit.state.hv, HvStage.idle);
      },
    );

    blocTest<StiCubit, StiState>(
      'health import writes hiv/ct/gc/syph as verified records',
      build: build,
      act: (final cubit) => cubit.healthImport(),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.hv, HvStage.panel);
        expect(s.panelVerifiedN, 4);
        for (final p in [
          StiPanel.hiv,
          StiPanel.ct,
          StiPanel.gc,
          StiPanel.syph,
        ]) {
          expect(
            s.panels[p],
            const PanelEntry(
              src: stiHealthAppIos,
              date: stiResultDate,
              kind: PanelSourceKind.records,
            ),
          );
        }
        expect(s.provenance, PanelProvenance.records);
        expect(s.provBadgeLabel, 'Verified from records');
        expect(s.provNote, stiProvNoteRecords);
        expect(s.panelHasMissing, isTrue);
        expect(s.missingLabels, [
          'Hepatitis B',
          'Hepatitis C',
          'Herpes (HSV)',
          'Trichomoniasis',
        ]);
        expect(s.panelMissingAre, "aren't");
        expect(s.verTitle, 'Verified — with gaps');
        expect(
          s.verSummary,
          '4 of 8 verified · Hepatitis B, Hepatitis C, Herpes (HSV), '
          'Trichomoniasis not on file',
        );
      },
    );

    blocTest<StiCubit, StiState>(
      'openVerify jumps straight to the panel summary once anything imported',
      build: build,
      act: (final cubit) => cubit
        ..healthImport()
        ..dismiss()
        ..openVerify(),
      verify: (final cubit) => expect(cubit.state.hv, HvStage.panel),
    );

    blocTest<StiCubit, StiState>(
      'chooseUpload starts a 1600 ms parse with the verbatim file name',
      build: build,
      act: (final cubit) => cubit.chooseUpload(UploadSource.portal),
      verify: (final cubit) {
        expect(cubit.state.hv, HvStage.parsing);
        expect(cubit.state.hvFile, 'MyChart_Results_Apr18.pdf');
        expect(timers.durations, [const Duration(milliseconds: 1600)]);
      },
    );

    test('upload file names match the spec verbatim', () {
      expect(stiUploadFileFiles, 'LabCorp_STI_Panel_Apr18.pdf');
      expect(stiUploadFilePhotos, 'IMG_4821_lab.jpg');
      expect(stiUploadFilePortal, 'MyChart_Results_Apr18.pdf');
      expect(stiUploadFileFallback, 'lab_report.pdf');
    });

    blocTest<StiCubit, StiState>(
      'document parse fills every empty slot except hsv — herpes never comes '
      'from a standard panel',
      build: build,
      act: (final cubit) {
        cubit.chooseUpload(UploadSource.files);
        timers.fireLast();
      },
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.hv, HvStage.panel);
        expect(s.panelVerifiedN, 7);
        expect(s.panels.containsKey(StiPanel.hsv), isFalse);
        expect(
          s.panels[StiPanel.hepb],
          const PanelEntry(
            src: 'LabCorp_STI_Panel_Apr18.pdf',
            date: stiResultDate,
            kind: PanelSourceKind.document,
          ),
        );
        expect(s.provenance, PanelProvenance.document);
        expect(s.provBadgeLabel, 'From a document you uploaded');
        expect(s.provNote, stiProvNoteDocument);
        expect(s.missingLabels, ['Herpes (HSV)']);
        expect(s.panelMissingAre, "isn't");
        expect(s.verSummary, '7 of 8 verified · Herpes (HSV) not on file');
      },
    );

    blocTest<StiCubit, StiState>(
      'document merge never overwrites existing records entries',
      build: build,
      act: (final cubit) {
        cubit
          ..healthImport()
          ..chooseUpload(UploadSource.photos);
        timers.fireLast();
      },
      verify: (final cubit) {
        final s = cubit.state;
        // The four records slots keep their records provenance.
        for (final p in [
          StiPanel.hiv,
          StiPanel.ct,
          StiPanel.gc,
          StiPanel.syph,
        ]) {
          expect(s.panels[p]!.kind, PanelSourceKind.records);
          expect(s.panels[p]!.src, stiHealthAppIos);
        }
        // The empty slots (minus hsv) got the document.
        for (final p in [StiPanel.hepb, StiPanel.hepc, StiPanel.trich]) {
          expect(s.panels[p]!.kind, PanelSourceKind.document);
          expect(s.panels[p]!.src, 'IMG_4821_lab.jpg');
        }
        expect(s.panels.containsKey(StiPanel.hsv), isFalse);
        expect(s.provenance, PanelProvenance.mixed);
        expect(s.provBadgeLabel, 'Records + uploaded report');
        expect(s.provNote, '4 from records, 3 from an uploaded report.');
      },
    );

    blocTest<StiCubit, StiState>(
      'records import DOES overwrite document entries in its four slots',
      build: build,
      act: (final cubit) {
        cubit.chooseUpload(UploadSource.files);
        timers.fireLast();
        cubit.healthImport();
      },
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.panels[StiPanel.hiv]!.kind, PanelSourceKind.records);
        expect(s.panels[StiPanel.hiv]!.src, stiHealthAppIos);
        expect(s.panels[StiPanel.hepb]!.kind, PanelSourceKind.document);
        expect(s.provenance, PanelProvenance.mixed);
      },
    );

    blocTest<StiCubit, StiState>(
      'a stale parse callback is ignored once hv left parsing',
      build: build,
      act: (final cubit) {
        cubit
          ..chooseUpload(UploadSource.files)
          ..uploadOpen();
        timers.fireLast();
      },
      verify: (final cubit) {
        expect(cubit.state.hv, HvStage.upload);
        expect(cubit.state.panels, isEmpty);
      },
    );

    test('all 8 verified reads as the clean verified card', () {
      const entry = PanelEntry(
        src: stiHealthAppIos,
        date: stiResultDate,
        kind: PanelSourceKind.records,
      );
      final s = StiState(panels: {for (final p in StiPanel.values) p: entry});
      expect(s.panelAllDone, isTrue);
      expect(s.panelHasMissing, isFalse);
      expect(s.verTitle, 'Verified status');
      expect(s.verSummary, 'All 8 panels verified · Apr 18');
    });

    test('panel rows derive the verbatim status and source strings', () {
      const entry = PanelEntry(
        src: 'Apple Health',
        date: 'Apr 18',
        kind: PanelSourceKind.records,
      );
      const doc = PanelEntry(
        src: 'IMG_4821_lab.jpg',
        date: 'Apr 18',
        kind: PanelSourceKind.document,
      );
      const s = StiState(panels: {StiPanel.hiv: entry, StiPanel.hepb: doc});
      final rows = s.panelRows;
      final hiv = rows.firstWhere((final r) => r.panel == StiPanel.hiv);
      expect(hiv.ok, isTrue);
      expect(hiv.statusShort, 'Negative');
      expect(hiv.status, 'Negative · Apr 18');
      expect(hiv.sourceLabel, 'From records · Apple Health');
      final hepb = rows.firstWhere((final r) => r.panel == StiPanel.hepb);
      expect(hepb.sourceLabel, 'From uploaded report');
      final hsv = rows.firstWhere((final r) => r.panel == StiPanel.hsv);
      expect(hsv.ok, isFalse);
      expect(hsv.statusShort, 'Not on file');
      expect(hsv.status, 'Not on file');
      expect(hsv.sourceLabel, 'No result on file');
      expect(hsv.label, 'Herpes (HSV)');
    });

    blocTest<StiCubit, StiState>(
      'usePanel and selfReport return to the mine step',
      build: build,
      act: (final cubit) => cubit
        ..openVerify()
        ..backToMine(),
      verify: (final cubit) => expect(cubit.state.step, StiStep.mine),
    );

    blocTest<StiCubit, StiState>(
      'connectOpen shows the connect sub-state',
      build: build,
      act: (final cubit) => cubit.connectOpen(),
      verify: (final cubit) => expect(cubit.state.hv, HvStage.connect),
    );
  });

  group('testing appointment', () {
    blocTest<StiCubit, StiState>(
      'start edit → editing; cancel edit → entry card again',
      build: build,
      act: (final cubit) => cubit.apptStartEdit(),
      verify: (final cubit) {
        expect(cubit.state.apptEditing, isTrue);
        expect(cubit.state.apptNotBooked, isFalse);
        expect(cubit.state.apptBooked, isFalse);
      },
    );

    blocTest<StiCubit, StiState>(
      'cancel edit returns to the not-booked entry card',
      build: build,
      act: (final cubit) => cubit
        ..apptStartEdit()
        ..apptCancelEdit(),
      verify: (final cubit) {
        expect(cubit.state.apptEditing, isFalse);
        expect(cubit.state.apptNotBooked, isTrue);
      },
    );

    blocTest<StiCubit, StiState>(
      'save requires a place',
      build: build,
      seed: () => const StiState(apptEdit: true),
      act: (final cubit) =>
          cubit.apptSave(place: '   ', date: DateTime(2026, 7, 6)),
      expect: () => const <StiState>[],
    );

    blocTest<StiCubit, StiState>(
      'save requires a date',
      build: build,
      seed: () => const StiState(apptEdit: true),
      act: (final cubit) => cubit.apptSave(place: 'City Health Clinic'),
      expect: () => const <StiState>[],
    );

    blocTest<StiCubit, StiState>(
      'save books the appointment, formats the date, and is not yet told',
      build: build,
      act: (final cubit) => cubit
        ..apptStartEdit()
        ..apptSave(place: 'City Health Clinic', date: DateTime(2026, 7, 6)),
      verify: (final cubit) {
        final s = cubit.state;
        expect(s.apptBooked, isTrue);
        expect(s.apptEditing, isFalse);
        expect(s.apptPlace, 'City Health Clinic');
        expect(s.apptDate, 'Mon, Jul 6');
        expect(s.apptTold, isFalse);
        expect(s.apptNotTold, isTrue);
        expect(s.apptStatusLine, 'Tap to let Sam know');
      },
    );

    blocTest<StiCubit, StiState>(
      'tell partner marks told and flips the status line',
      build: build,
      act: (final cubit) => cubit
        ..apptSave(place: 'City Health Clinic', date: DateTime(2026, 7, 6))
        ..apptTellPartner(),
      verify: (final cubit) {
        expect(cubit.state.apptTold, isTrue);
        expect(cubit.state.apptNotTold, isFalse);
        expect(cubit.state.apptStatusLine, 'Sam has been notified');
      },
    );

    blocTest<StiCubit, StiState>(
      'change-or-cancel clears the booking entirely',
      build: build,
      act: (final cubit) => cubit
        ..apptSave(place: 'City Health Clinic', date: DateTime(2026, 7, 6))
        ..apptClearBook(),
      verify: (final cubit) {
        expect(cubit.state.appt, isNull);
        expect(cubit.state.apptNotBooked, isTrue);
      },
    );

    blocTest<StiCubit, StiState>(
      'tell partner without a booking is a no-op',
      build: build,
      act: (final cubit) => cubit.apptTellPartner(),
      expect: () => const <StiState>[],
    );

    test('appointment date format matches "Day, Mon D"', () {
      expect(StiCubit.formatApptDate(DateTime(2026, 7, 8)), 'Wed, Jul 8');
    });
  });

  group('partner-facing disclosure', () {
    test('sharing level display falls back to Verbal', () {
      const s = StiState();
      expect(s.shDisplay, ShareLevel.verbal);
      expect(s.youLevelLabel, 'Conversation only');
      expect(const StiState(sh: ShareLevel.full).youLevelLabel, 'Full results');
      expect(
        const StiState(sh: ShareLevel.date).youLevelLabel,
        'Tested-date only',
      );
    });

    test('celibacy warning line', () {
      expect(
        const StiState(cel: Celibacy.no).celLine,
        'You reported partners since your last test — retest pending',
      );
      expect(
        const StiState(cel: Celibacy.yes).celLine,
        'No new partners reported since your last test',
      );
      expect(const StiState(cel: Celibacy.no).celWarn, isTrue);
    });
  });

  group('android health source', () {
    blocTest<StiCubit, StiState>(
      'imports carry the CommonHealth source on Android',
      build: () => StiCubit(
        healthAppName: stiHealthAppAndroid,
        startTimer: (final d, final cb) => _FakeTimer(),
      ),
      act: (final cubit) => cubit.healthImport(),
      verify: (final cubit) =>
          expect(cubit.state.panels[StiPanel.hiv]!.src, 'CommonHealth'),
    );

    test('connect provider copy is platform-worded', () {
      expect(
        stiConnectProviderAndroid,
        'CommonHealth connects to thousands of US clinics, labs, and health '
        'systems.',
      );
      expect(
        stiConnectProviderIos,
        'Health Records works with most US hospitals, labs, and patient '
        'portals.',
      );
    });
  });
}
