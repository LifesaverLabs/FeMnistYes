// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/demo/demo_partner.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/journal/models/journal_note.dart';
import 'package:saferyes/features/journal/models/score_trend.dart';
import 'package:saferyes/features/session/cubit/session_state.dart';

void main() {
  late FixedClock clock;

  setUp(() {
    clock = FixedClock(DateTime(2026, 7, 3, 12));
  });

  JournalCubit build({final Map<String, JournalNote>? notes}) =>
      JournalCubit(clock: clock, notes: notes);

  group('lock (spec 07 §4.3)', () {
    test('starts locked', () {
      final cubit = build();
      expect(cubit.state.locked, isTrue);
      expect(cubit.state.unlocked, isFalse);
    });

    blocTest<JournalCubit, JournalState>(
      'unlockJournal unlocks',
      build: build,
      act: (final c) => c.unlockJournal(),
      verify: (final c) => expect(c.state.unlocked, isTrue),
    );

    blocTest<JournalCubit, JournalState>(
      'relock locks again',
      build: build,
      act: (final c) => c
        ..unlockJournal()
        ..relock(),
      verify: (final c) => expect(c.state.locked, isTrue),
    );

    test('relocks after 2 minutes in the background', () {
      final cubit = build()
        ..unlockJournal()
        ..onAppBackgrounded();
      clock.advance(const Duration(minutes: 2));
      cubit.onAppResumed();
      expect(cubit.state.locked, isTrue);
    });

    test('does NOT relock after 1m59s in the background', () {
      final cubit = build()
        ..unlockJournal()
        ..onAppBackgrounded();
      clock.advance(const Duration(minutes: 1, seconds: 59));
      cubit.onAppResumed();
      expect(cubit.state.unlocked, isTrue);
    });

    test('resume without a recorded background is a no-op', () {
      final cubit = build()..unlockJournal();
      clock.advance(const Duration(hours: 1));
      cubit.onAppResumed();
      expect(cubit.state.unlocked, isTrue);
    });

    test('background while locked never relocks a later unlock', () {
      final cubit = build()..onAppBackgrounded();
      clock.advance(const Duration(hours: 1));
      cubit
        ..unlockJournal()
        ..onAppResumed();
      expect(cubit.state.unlocked, isTrue);
    });

    test('honours an injected autoRelockAfter', () {
      final cubit =
          JournalCubit(
              clock: clock,
              autoRelockAfter: const Duration(seconds: 30),
            )
            ..unlockJournal()
            ..onAppBackgrounded();
      clock.advance(const Duration(seconds: 30));
      cubit.onAppResumed();
      expect(cubit.state.locked, isTrue);
    });
  });

  group('practice toggle (spec 07 §4.3)', () {
    test('defaults off', () {
      expect(build().state.practice, isFalse);
      expect(build().state.practiceStatus, 'Off');
    });

    blocTest<JournalCubit, JournalState>(
      'togglePractice flips',
      build: build,
      act: (final c) => c.togglePractice(),
      verify: (final c) {
        expect(c.state.practice, isTrue);
        expect(c.state.practiceStatus, 'On');
      },
    );
  });

  group('entries & month grouping (spec 07 §4.13)', () {
    test('seeds the 5 static entries verbatim', () {
      final entries = build().state.entries;
      expect(entries, hasLength(5));
      final j1 = entries[0];
      expect(j1.id, 'j1');
      expect(j1.partner, kDemoPartnerName);
      expect(j1.month, 'June 2026');
      expect(j1.date, 'Sat, Jun 28');
      expect(j1.kind, 'Standard');
      expect(j1.statusText, 'All clear');
      expect(j1.statusNote, '· nothing recorded');
      expect(j1.detailKind, 'clear');
      expect(j1.title, 'Sat, Jun 28 · with $kDemoPartnerName');
      final j2 = entries[1];
      expect(j2.kind, 'Practice');
      expect(j2.statusText, 'One yellow');
      expect(j2.statusNote, '· 30-sec clip saved, deletes Jul 22');
      expect(j2.detailKind, 'yellow');
      final j5 = entries[4];
      expect(j5.id, 'j5');
      expect(j5.partner, kDemoPreviousPartnerName);
      expect(j5.statusNote, '· clip already expired');
    });

    test('groups by month preserving order', () {
      final groups = build().state.monthGroups;
      expect(groups.map((final g) => g.month).toList(), [
        'June 2026',
        'January 2026',
        'December 2025',
      ]);
      expect(groups[0].entries.map((final e) => e.id).toList(), ['j1', 'j2']);
      expect(groups[1].entries.map((final e) => e.id).toList(), ['j3']);
      expect(groups[2].entries.map((final e) => e.id).toList(), ['j4', 'j5']);
    });
  });

  group('manage entries / partner-scoped delete (spec 03 §10)', () {
    test('partner rows: current partner current, previous partner past, '
        'with verbatim subs', () {
      final rows = build().state.partnerRows;
      expect(rows, hasLength(2));
      expect(rows[0].name, kDemoPartnerName);
      expect(rows[0].current, isTrue);
      expect(rows[0].deletable, isFalse);
      expect(rows[0].tag, 'CURRENT');
      expect(rows[0].sub, '2 entries · linked now');
      expect(rows[1].name, kDemoPreviousPartnerName);
      expect(rows[1].current, isFalse);
      expect(rows[1].deletable, isTrue);
      expect(rows[1].tag, 'PAST');
      expect(rows[1].sub, '3 entries · no longer linked');
    });

    blocTest<JournalCubit, JournalState>(
      'requestDelete opens the confirm sheet with acknowledgement reset',
      build: build,
      act: (final c) => c
        ..toggleDeleteAcknowledged()
        ..requestDelete(kDemoPreviousPartnerName),
      verify: (final c) {
        expect(c.state.confirmOpen, isTrue);
        expect(c.state.confirmPartner, kDemoPreviousPartnerName);
        expect(c.state.deleteAcknowledged, isFalse);
        expect(c.state.confirmCountLabel, '3 entries');
        expect(c.state.confirmButtonLabel, 'Delete 3 entries');
      },
    );

    blocTest<JournalCubit, JournalState>(
      'doDelete without acknowledgement is a no-op',
      build: build,
      act: (final c) => c
        ..requestDelete(kDemoPreviousPartnerName)
        ..doDelete(),
      verify: (final c) {
        expect(c.state.deletedPartners, isEmpty);
        expect(c.state.confirmPartner, kDemoPreviousPartnerName);
        expect(c.state.toast, '');
      },
    );

    blocTest<JournalCubit, JournalState>(
      'doDelete with acknowledgement deletes, toasts verbatim and hides '
      'entries',
      build: build,
      act: (final c) => c
        ..requestDelete(kDemoPreviousPartnerName)
        ..toggleDeleteAcknowledged()
        ..doDelete(),
      verify: (final c) {
        expect(c.state.deletedPartners, [kDemoPreviousPartnerName]);
        expect(c.state.confirmPartner, '');
        expect(c.state.deleteAcknowledged, isFalse);
        expect(
          c.state.toast,
          'Deleted all entries with $kDemoPreviousPartnerName.',
        );
        expect(c.state.toastVisible, isTrue);
        expect(c.state.visibleEntries.map((final e) => e.partner).toSet(), {
          kDemoPartnerName,
        });
        expect(c.state.monthGroups.map((final g) => g.month).toList(), [
          'June 2026',
        ]);
        expect(c.state.partnerRows.map((final r) => r.name).toList(), [
          kDemoPartnerName,
        ]);
      },
    );

    blocTest<JournalCubit, JournalState>(
      'cancelDelete closes the sheet',
      build: build,
      act: (final c) => c
        ..requestDelete(kDemoPreviousPartnerName)
        ..toggleDeleteAcknowledged()
        ..cancelDelete(),
      verify: (final c) {
        expect(c.state.confirmOpen, isFalse);
        expect(c.state.deleteAcknowledged, isFalse);
      },
    );

    blocTest<JournalCubit, JournalState>(
      'openManage resets toast, confirm and acknowledgement',
      build: build,
      act: (final c) => c
        ..requestDelete(kDemoPreviousPartnerName)
        ..toggleDeleteAcknowledged()
        ..doDelete()
        ..openManage(),
      verify: (final c) {
        expect(c.state.toast, '');
        expect(c.state.confirmPartner, '');
        expect(c.state.deleteAcknowledged, isFalse);
      },
    );
  });

  group('score trend (spec 07 §4.13)', () {
    test('fixed demo series, verbatim', () {
      final s = build().state;
      expect(s.trendSeries, hasLength(7));
      expect(
        s.trendSeries.first,
        const TrendSample(date: 'Apr 12', grade: 'B', value: 80),
      );
      expect(
        s.trendSeries.last,
        const TrendSample(date: 'Jun 28', grade: 'A+', value: 97),
      );
      expect(s.hasTrend, isTrue);
      expect(s.trendLast, 'A+');
      expect(s.trendDir, TrendDirection.up);
      expect(s.trendSummaryText, '7 sessions · trending up from B');
      expect(s.syncChipShown, isTrue);
      expect(s.isShared('yellow'), isTrue);
    });

    test('chart geometry: x 8→292, y = 74 − 64·((v−75)/25), 1 decimal', () {
      final pts = build().state.trendChartPoints;
      expect(pts, hasLength(7));
      expect(pts.first.x, 8);
      expect(pts.first.y, 61.2); // 74 − 64·(5/25)
      expect(pts.last.x, 292);
      expect(pts.last.y, 17.7); // 74 − 64·(22/25) = 17.68 → 17.7
    });

    test('an EMPTY journal (device boot) never charts the demo trend', () {
      final s = JournalCubit(clock: clock, entries: const []).state;
      expect(s.trendSeries, isEmpty);
      expect(s.hasTrend, isFalse);
    });

    blocTest<JournalCubit, JournalState>(
      'trend goes empty when the current partner is deleted',
      build: build,
      act: (final c) => c
        ..requestDelete(kDemoPartnerName)
        ..toggleDeleteAcknowledged()
        ..doDelete(),
      verify: (final c) {
        expect(c.state.trendSeries, isEmpty);
        expect(c.state.hasTrend, isFalse);
        expect(c.state.trendLast, '');
        expect(c.state.trendSummaryText, '');
        expect(c.state.syncChipShown, isFalse);
        expect(c.state.isShared('yellow'), isFalse);
      },
    );
  });

  group('private notes — seed (spec 03 §5.1)', () {
    test('yellow entry seeds a note with 2 revisions and verbatim meta', () {
      final s = build().state;
      expect(s.hasNote('yellow'), isTrue);
      expect(s.hasNote('clear'), isFalse);
      expect(
        s.noteText('yellow'),
        'Talked it all the way through the next morning. They heard me, '
        'owned it, and we agreed on a signal for next time. I feel '
        'respected — and safer with them, not less.',
      );
      expect(
        s.noteMeta('yellow'),
        'Written Jun 22, 11:41 PM · last edited Jun 24, 8:06 AM',
      );
      expect(s.noteRevLabel('yellow'), 'Version history · 2 earlier versions');
      expect(s.noteRowLabel('yellow'), 'Edit your private note');
      expect(
        s.noteRowLabel('clear'),
        'Add a private note — only you ever see it',
      );
    });

    test('revision viewer: Current first, then revisions newest-first', () {
      final items = build().state.revisionItems('yellow');
      expect(items, hasLength(3));
      expect(items[0].tag, 'Current');
      expect(items[0].at, 'Jun 24, 8:06 AM');
      expect(items[1].tag, 'Earlier');
      expect(items[1].at, 'Jun 23, 9:15 AM');
      expect(items[1].text, startsWith('Talked a little.'));
      expect(items[2].tag, 'Earlier');
      expect(items[2].at, 'Jun 22, 11:41 PM');
      expect(items[2].text, startsWith('Still shaken.'));
    });
  });

  group('private notes — revision chain create/edit/edit/delete', () {
    test('full chain keeps history contents and order', () {
      final t0 = DateTime(2026, 7, 1, 10);
      clock.setNow(t0);
      final cubit = build(notes: const {})
        ..openNote('clear')
        ..changeNoteDraft('  v1  ');
      expect(cubit.state.canSaveNote, isTrue);
      cubit.saveNote();

      var note = cubit.state.notes['clear']!;
      expect(note.text, 'v1'); // trimmed
      expect(note.createdAt, t0);
      expect(note.updatedAt, t0);
      expect(note.revisions, isEmpty);
      expect(cubit.state.noteEditorOpen, isFalse);
      expect(cubit.state.noteDraft, isNull);

      final t1 = DateTime(2026, 7, 1, 11);
      clock.setNow(t1);
      cubit
        ..openNote('clear')
        ..changeNoteDraft('v2')
        ..saveNote();
      note = cubit.state.notes['clear']!;
      expect(note.text, 'v2');
      expect(note.createdAt, t0); // kept
      expect(note.updatedAt, t1);
      expect(note.revisions, [NoteRevision(text: 'v1', at: t0)]);

      final t2 = DateTime(2026, 7, 1, 12);
      clock.setNow(t2);
      cubit
        ..openNote('clear')
        ..changeNoteDraft('v3')
        ..saveNote();
      note = cubit.state.notes['clear']!;
      expect(note.text, 'v3');
      expect(note.revisions, [
        NoteRevision(text: 'v1', at: t0),
        NoteRevision(text: 'v2', at: t1),
      ]);

      final t3 = DateTime(2026, 7, 1, 13);
      clock.setNow(t3);
      cubit
        ..openNote('clear')
        ..deleteNote();
      note = cubit.state.notes['clear']!;
      expect(note.text, '');
      expect(note.deleted, isTrue);
      expect(note.createdAt, t0); // kept
      expect(note.updatedAt, t3);
      expect(note.revisions, [
        NoteRevision(text: 'v1', at: t0),
        NoteRevision(text: 'v2', at: t1),
        NoteRevision(text: 'v3', at: t2),
      ]);

      // Derived strings after delete.
      expect(cubit.state.hasNote('clear'), isFalse);
      expect(
        cubit.state.noteRevLabel('clear'),
        'A deleted note’s 3 earlier versions are still sealed here',
      );

      // Viewer: Deleted card first, then revisions newest-first.
      final items = cubit.state.revisionItems('clear');
      expect(items.map((final i) => i.tag).toList(), [
        'Deleted',
        'Earlier',
        'Earlier',
        'Earlier',
      ]);
      expect(
        items[0].text,
        'You deleted this note on Jul 1, 1:00 PM. '
        'Its earlier versions stay sealed with the entry.',
      );
      expect(items[1].text, 'v3');
      expect(items[2].text, 'v2');
      expect(items[3].text, 'v1');
    });

    test('unchanged save is a no-op on the note record', () {
      final t0 = DateTime(2026, 7, 1, 10);
      clock.setNow(t0);
      final cubit = build(notes: const {})
        ..openNote('clear')
        ..changeNoteDraft('same')
        ..saveNote();
      clock.setNow(DateTime(2026, 7, 2, 10));
      cubit
        ..openNote('clear')
        ..changeNoteDraft('same')
        ..saveNote();
      final note = cubit.state.notes['clear']!;
      expect(note.updatedAt, t0); // untouched
      expect(note.revisions, isEmpty);
      expect(cubit.state.noteEditorOpen, isFalse); // editor still closes
    });

    test('empty/whitespace save is fully guarded', () {
      final cubit = build(notes: const {})
        ..openNote('clear')
        ..changeNoteDraft('   ');
      expect(cubit.state.canSaveNote, isFalse);
      cubit.saveNote();
      expect(cubit.state.notes['clear'], isNull);
      expect(cubit.state.noteEditorOpen, isTrue); // guard returns early
    });

    test('re-saving after delete revives the note and keeps history', () {
      clock.setNow(DateTime(2026, 7, 1, 10));
      final cubit = build(notes: const {})
        ..openNote('clear')
        ..changeNoteDraft('v1')
        ..saveNote()
        ..openNote('clear')
        ..deleteNote()
        ..openNote('clear')
        ..changeNoteDraft('v2')
        ..saveNote();
      final note = cubit.state.notes['clear']!;
      expect(note.text, 'v2');
      expect(note.deleted, isFalse);
      expect(note.revisions.map((final r) => r.text).toList(), ['v1']);
    });

    test('openNote seeds the draft with the current text', () {
      final cubit = build()..openNote('yellow');
      expect(cubit.state.noteDraft, startsWith('Talked it all the way'));
      cubit.closeNote();
      expect(cubit.state.noteDraft, isNull);
      expect(cubit.state.noteEditorOpen, isFalse);
    });
  });

  group('real entries (recordSessionEnd)', () {
    const clean = SessionEndOutcome(
      wasRed: false,
      yellowOpen: false,
      practice: false,
      gradeIndex: 3,
    );

    JournalCubit device({final Future<String?> Function()? partnerName}) =>
        JournalCubit(
          clock: clock,
          entries: const [],
          notes: const {},
          partnerName: partnerName,
        );

    test('a clean end mints an all-clear entry, real date labels', () async {
      final cubit = device();
      await cubit.recordSessionEnd(clean);
      final e = cubit.state.entries.single;
      expect(e.statusText, 'All clear');
      expect(e.statusNote, '· nothing recorded');
      expect(e.detailKind, 'clear');
      expect(e.kind, 'Standard');
      expect(e.dots, [0xFF55875D, 0xFF55875D, 0xFF55875D]);
      expect(e.month, 'July 2026');
      expect(e.date, 'Fri, Jul 3'); // 2026-07-03 is a Friday
      expect(e.endedAt, clock.now());
      expect(e.grade, 'A+'); // gradeIndex 3 on the live ladder
      expect(e.partner, kDemoPartnerName, reason: 'no pairing → generic label');
    });

    test('an honored pause reads One yellow, arc green-yellow-green', () async {
      final cubit = device();
      await cubit.recordSessionEnd(
        const SessionEndOutcome(
          wasRed: false,
          yellowOpen: false,
          practice: false,
          pauseHonored: true,
        ),
      );
      final e = cubit.state.entries.single;
      expect(e.statusText, 'One yellow');
      expect(e.detailKind, 'yellow');
      expect(e.dots, [0xFF55875D, 0xFFC1902F, 0xFF55875D]);
      expect(e.statusNote, '', reason: 'no clip claim without clip linkage');
    });

    test('a yellow still open at end keeps the arc on yellow', () async {
      final cubit = device();
      await cubit.recordSessionEnd(
        const SessionEndOutcome(
          wasRed: false,
          yellowOpen: true,
          practice: false,
        ),
      );
      expect(cubit.state.entries.single.dots, [
        0xFF55875D,
        0xFFC1902F,
        0xFFC1902F,
      ]);
    });

    test('a red stop reads Stopped at red, yellow detail layout', () async {
      final cubit = device();
      await cubit.recordSessionEnd(
        const SessionEndOutcome(
          wasRed: true,
          yellowOpen: false,
          practice: false,
        ),
      );
      final e = cubit.state.entries.single;
      expect(e.statusText, 'Stopped at red');
      expect(e.statusColor, 0xFFBE5747);
      expect(e.detailKind, 'yellow');
      expect(e.dots, [0xFF55875D, 0xFF55875D, 0xFFBE5747]);
    });

    test('a practice session is tagged Practice', () async {
      final cubit = device();
      await cubit.recordSessionEnd(
        const SessionEndOutcome(
          wasRed: false,
          yellowOpen: false,
          practice: true,
        ),
      );
      expect(cubit.state.entries.single.kind, 'Practice');
    });

    test('entries prepend newest-first and use the REAL paired name', () async {
      final cubit = device(partnerName: () async => 'Alex');
      await cubit.recordSessionEnd(clean);
      clock.advance(const Duration(days: 1));
      await cubit.recordSessionEnd(clean);
      expect(cubit.state.entries, hasLength(2));
      expect(cubit.state.entries.first.date, 'Sat, Jul 4');
      expect(cubit.state.entries.last.date, 'Fri, Jul 3');
      expect(cubit.state.entries.first.partner, 'Alex');
      expect(cubit.state.currentPartnerName, 'Alex');
    });

    test('real entries chart a REAL trend, never the demo series', () async {
      final cubit = device();
      await cubit.recordSessionEnd(
        const SessionEndOutcome(
          wasRed: false,
          yellowOpen: true,
          practice: false,
          gradeIndex: 0,
        ),
      );
      clock.advance(const Duration(days: 7));
      await cubit.recordSessionEnd(clean);
      final series = cubit.state.trendSeries;
      expect(series, hasLength(2));
      expect(series.first.date, 'Jul 3'); // oldest first
      expect(series.first.grade, 'B');
      expect(series.first.value, 80);
      expect(series.last.date, 'Jul 10');
      expect(series.last.grade, 'A+');
      expect(series.last.value, 97);
      expect(cubit.state.hasTrend, isTrue);
      expect(cubit.state.trendSummaryText, '2 sessions · trending up from B');
    });

    test('one real entry is not yet a trend', () async {
      final cubit = device(partnerName: () async => 'Alex');
      await cubit.recordSessionEnd(clean);
      expect(cubit.state.trendSeries, hasLength(1));
      expect(cubit.state.hasTrend, isFalse);
    });
  });
}
