// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';
import 'package:saferyes/data/demo/demo_partner.dart';

/// One sealed journal entry (spec 07 §4.13 / spec 03 §4.4 — static demo set
/// of 5 entries, transcribed verbatim).
class JournalEntry extends Equatable {
  const JournalEntry({
    required this.id,
    required this.partner,
    required this.month,
    required this.date,
    required this.kind,
    required this.kindColor,
    required this.kindBg,
    required this.dots,
    required this.statusColor,
    required this.statusText,
    required this.statusNote,
    required this.detailKind,
  });

  final String id;
  final String partner;
  final String month;
  final String date;

  /// `'Standard'` or `'Practice'`.
  final String kind;
  final int kindColor;
  final int kindBg;

  /// Three dot colors (green `0xFF55875D` / yellow `0xFFC1902F`).
  final List<int> dots;
  final int statusColor;
  final String statusText;
  final String statusNote;

  /// Which detail screen this entry opens: `'clear'` or `'yellow'`.
  final String detailKind;

  /// `'{date} · with {partner}'` (spec 07 §4.13).
  String get title => '$date · with $partner';

  @override
  List<Object?> get props => [
    id,
    partner,
    month,
    date,
    kind,
    kindColor,
    kindBg,
    dots,
    statusColor,
    statusText,
    statusNote,
    detailKind,
  ];
}

/// Entries grouped by month, order preserved (spec 07 §4.13).
class JournalMonthGroup extends Equatable {
  const JournalMonthGroup({required this.month, required this.entries});

  final String month;
  final List<JournalEntry> entries;

  @override
  List<Object?> get props => [month, entries];
}

const int _green = 0xFF55875D;
const int _yellow = 0xFFC1902F;
const int _standardColor = 0xFF5E7B60;
const int _standardBg = 0xFFE7EEE4;
const int _practiceColor = 0xFFC1902F;
const int _practiceBg = 0xFFF3EAD3;

/// The 5 seeded demo entries (spec 03 §4.4, verbatim).
// ── DEMO SEED (delete for pairing-only) ──
const List<JournalEntry> defaultJournalEntries = [
  JournalEntry(
    id: 'j1',
    partner: kDemoPartnerName,
    month: 'June 2026',
    date: 'Sat, Jun 28',
    kind: 'Standard',
    kindColor: _standardColor,
    kindBg: _standardBg,
    dots: [_green, _green, _green],
    statusColor: _green,
    statusText: 'All clear',
    statusNote: '· nothing recorded',
    detailKind: 'clear',
  ),
  JournalEntry(
    id: 'j2',
    partner: kDemoPartnerName,
    month: 'June 2026',
    date: 'Sun, Jun 22',
    kind: 'Practice',
    kindColor: _practiceColor,
    kindBg: _practiceBg,
    dots: [_green, _yellow, _green],
    statusColor: _yellow,
    statusText: 'One yellow',
    statusNote: '· 30-sec clip saved, deletes Jul 22',
    detailKind: 'yellow',
  ),
  JournalEntry(
    id: 'j3',
    partner: kDemoPreviousPartnerName,
    month: 'January 2026',
    date: 'Sat, Jan 18',
    kind: 'Standard',
    kindColor: _standardColor,
    kindBg: _standardBg,
    dots: [_green, _green, _green],
    statusColor: _green,
    statusText: 'All clear',
    statusNote: '· nothing recorded',
    detailKind: 'clear',
  ),
  JournalEntry(
    id: 'j4',
    partner: kDemoPreviousPartnerName,
    month: 'December 2025',
    date: 'Fri, Dec 20',
    kind: 'Standard',
    kindColor: _standardColor,
    kindBg: _standardBg,
    dots: [_green, _green, _green],
    statusColor: _green,
    statusText: 'All clear',
    statusNote: '· nothing recorded',
    detailKind: 'clear',
  ),
  JournalEntry(
    id: 'j5',
    partner: kDemoPreviousPartnerName,
    month: 'December 2025',
    date: 'Sun, Dec 7',
    kind: 'Practice',
    kindColor: _practiceColor,
    kindBg: _practiceBg,
    dots: [_green, _yellow, _green],
    statusColor: _yellow,
    statusText: 'One yellow',
    statusNote: '· clip already expired',
    detailKind: 'yellow',
  ),
];
