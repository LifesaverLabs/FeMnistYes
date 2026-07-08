// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';
import 'package:saferyes/data/demo/demo_partner.dart';

/// One sealed journal entry (spec 07 §4.13 / spec 03 §4.4). The demo set of 5
/// entries below is transcribed verbatim from the spec; real entries are
/// minted from real session ends via [JournalEntry.fromSessionEnd] and carry
/// the raw [endedAt]/[grade] the demo seeds lack.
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
    this.endedAt,
    this.grade,
  });

  /// Builds a real entry from the outcome of a real session (the same
  /// pre-reset snapshot `BondCubit.applySessionEnd` counts from). Display
  /// strings are rendered once here — an entry is a sealed historical record,
  /// so its rendered date never changes after the fact.
  factory JournalEntry.fromSessionEnd({
    required final String id,
    required final String partner,
    required final DateTime endedAt,
    required final bool practice,
    required final bool wasRed,
    required final bool yellowOpen,
    required final bool pauseHonored,
    required final String grade,
  }) {
    final bool anyYellow = yellowOpen || pauseHonored;
    final List<int> dots;
    final int statusColor;
    final String statusText;
    if (wasRed) {
      dots = [_green, if (pauseHonored) _yellow else _green, _red];
      statusColor = _red;
      statusText = 'Stopped at red';
    } else if (anyYellow) {
      dots = [_green, _yellow, if (yellowOpen) _yellow else _green];
      statusColor = _yellow;
      statusText = 'One yellow';
    } else {
      dots = const [_green, _green, _green];
      statusColor = _green;
      statusText = 'All clear';
    }
    return JournalEntry(
      id: id,
      partner: partner,
      month: _monthLabel(endedAt),
      date: _dateLabel(endedAt),
      kind: practice ? 'Practice' : 'Standard',
      kindColor: practice ? _practiceColor : _standardColor,
      kindBg: practice ? _practiceBg : _standardBg,
      dots: dots,
      statusColor: statusColor,
      statusText: statusText,
      // A clear session triggers no capture, so "nothing recorded" is a fact;
      // for yellow/red sessions clip linkage is not derived yet — claim
      // nothing rather than guess.
      statusNote: wasRed || anyYellow ? '' : '· nothing recorded',
      detailKind: anyYellow || wasRed ? 'yellow' : 'clear',
      endedAt: endedAt,
      grade: grade,
    );
  }

  factory JournalEntry.fromJson(final Map<String, Object?> json) =>
      JournalEntry(
        id: json['id']! as String,
        partner: json['partner']! as String,
        month: json['month']! as String,
        date: json['date']! as String,
        kind: json['kind']! as String,
        kindColor: json['kindColor']! as int,
        kindBg: json['kindBg']! as int,
        dots: [for (final d in json['dots']! as List<Object?>) d! as int],
        statusColor: json['statusColor']! as int,
        statusText: json['statusText']! as String,
        statusNote: json['statusNote']! as String,
        detailKind: json['detailKind']! as String,
        endedAt: json['endedAt'] == null
            ? null
            : DateTime.parse(json['endedAt']! as String),
        grade: json['grade'] as String?,
      );

  final String id;
  final String partner;
  final String month;
  final String date;

  /// `'Standard'` or `'Practice'`.
  final String kind;
  final int kindColor;
  final int kindBg;

  /// Three dot colors (green `0xFF55875D` / yellow `0xFFC1902F` /
  /// red `0xFFBE5747`).
  final List<int> dots;
  final int statusColor;
  final String statusText;
  final String statusNote;

  /// Which detail screen this entry opens: `'clear'` or `'yellow'`.
  final String detailKind;

  /// When the real session ended. Null on the demo seeds — this is what
  /// separates a real record (feeds the real score trend) from a seed.
  final DateTime? endedAt;

  /// The session's end grade (e.g. `'A−'`), from the live-scoring ladder.
  /// Null on the demo seeds.
  final String? grade;

  /// `'{date} · with {partner}'` (spec 07 §4.13).
  String get title => '$date · with $partner';

  Map<String, Object?> toJson() => {
    'id': id,
    'partner': partner,
    'month': month,
    'date': date,
    'kind': kind,
    'kindColor': kindColor,
    'kindBg': kindBg,
    'dots': dots,
    'statusColor': statusColor,
    'statusText': statusText,
    'statusNote': statusNote,
    'detailKind': detailKind,
    'endedAt': endedAt?.toIso8601String(),
    'grade': grade,
  };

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
    endedAt,
    grade,
  ];
}

const List<String> _monthsShort = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _monthsLong = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _weekdaysShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// `'June 2026'` — the month-group header form used by the demo seeds.
String _monthLabel(final DateTime d) => '${_monthsLong[d.month - 1]} ${d.year}';

/// `'Sat, Jun 28'` — the entry-row date form used by the demo seeds.
String _dateLabel(final DateTime d) =>
    '${_weekdaysShort[d.weekday - 1]}, ${_monthsShort[d.month - 1]} ${d.day}';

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
const int _red = 0xFFBE5747; // SyColors.red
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
