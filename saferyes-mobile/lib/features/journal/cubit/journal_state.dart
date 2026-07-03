// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

part of 'journal_cubit.dart';

/// A partner row on the Manage-entries screen (spec 03 §10).
class JournalPartnerRow extends Equatable {
  const JournalPartnerRow({
    required this.name,
    required this.initial,
    required this.current,
    required this.deletable,
    required this.avBg,
    required this.avColor,
    required this.tag,
    required this.tagColor,
    required this.tagBg,
    required this.sub,
  });

  final String name;
  final String initial;
  final bool current;
  final bool deletable;
  final int avBg;
  final int avColor;
  final String tag;
  final int tagColor;
  final int tagBg;
  final String sub;

  @override
  List<Object?> get props => [
    name,
    initial,
    current,
    deletable,
    avBg,
    avColor,
    tag,
    tagColor,
    tagBg,
    sub,
  ];
}

/// A card in the note version-history viewer (spec 03 §6).
class NoteRevisionItem extends Equatable {
  const NoteRevisionItem({
    required this.tag,
    required this.at,
    required this.text,
  });

  /// `Current` / `Deleted` / `Earlier`.
  final String tag;

  /// Formatted timestamp, e.g. `'Jun 24, 8:06 AM'`.
  final String at;
  final String text;

  @override
  List<Object?> get props => [tag, at, text];
}

class JournalState extends Equatable {
  const JournalState({
    required this.entries,
    required this.notes,
    this.unlocked = false,
    this.practice = false,
    this.deletedPartners = const [],
    this.confirmPartner = '',
    this.ack = false,
    this.toast = '',
    this.noteKind = '',
    this.noteDraft,
  });

  /// All entries ever recorded (bulk-deleted partners are filtered in
  /// [visibleEntries], mirroring the prototype's `allJ` + `jDelPartners`).
  final List<JournalEntry> entries;

  /// Private notes keyed by entry kind (`'yellow'`/`'clear'`).
  final Map<String, JournalNote> notes;

  /// Journal unlocked (`vals.locked = !unlocked`).
  final bool unlocked;

  /// Practice mode — a practice session never counts toward the bond streak.
  final bool practice;

  /// `jDelPartners` — partner names whose entries were bulk-deleted.
  final List<String> deletedPartners;

  /// `jmConfirm` — partner name pending delete confirmation ('' = closed).
  final String confirmPartner;

  /// `jmAck` — delete acknowledgement checkbox.
  final bool ack;

  /// `jmToast` — post-delete toast text.
  final String toast;

  /// Which entry's note composer is open ('' = closed).
  final String noteKind;

  /// `jnDraft` — note editor draft text.
  final String? noteDraft;

  static const Object _unset = Object();

  JournalState copyWith({
    final List<JournalEntry>? entries,
    final Map<String, JournalNote>? notes,
    final bool? unlocked,
    final bool? practice,
    final List<String>? deletedPartners,
    final String? confirmPartner,
    final bool? ack,
    final String? toast,
    final String? noteKind,
    final Object? noteDraft = _unset,
  }) => JournalState(
    entries: entries ?? this.entries,
    notes: notes ?? this.notes,
    unlocked: unlocked ?? this.unlocked,
    practice: practice ?? this.practice,
    deletedPartners: deletedPartners ?? this.deletedPartners,
    confirmPartner: confirmPartner ?? this.confirmPartner,
    ack: ack ?? this.ack,
    toast: toast ?? this.toast,
    noteKind: noteKind ?? this.noteKind,
    noteDraft: identical(noteDraft, _unset)
        ? this.noteDraft
        : noteDraft as String?,
  );

  // ── Lock & practice (spec 07 §4.3) ─────────────────────────────────────

  bool get locked => !unlocked;

  /// `'On'` / `'Off'`.
  String get practiceStatus => practice ? 'On' : 'Off';

  // ── Entries & month grouping (spec 07 §4.13) ───────────────────────────

  /// Entries whose partner is in `jDelPartners` are hidden.
  List<JournalEntry> get visibleEntries => [
    for (final e in entries)
      if (!deletedPartners.contains(e.partner)) e,
  ];

  /// Groups built by month, preserving order.
  List<JournalMonthGroup> get monthGroups {
    final byMonth = <String, List<JournalEntry>>{};
    for (final e in visibleEntries) {
      byMonth.putIfAbsent(e.month, () => []).add(e);
    }
    return [
      for (final entry in byMonth.entries)
        JournalMonthGroup(month: entry.key, entries: entry.value),
    ];
  }

  // ── Manage entries (spec 03 §10) ───────────────────────────────────────

  int countOf(final String name) =>
      entries.where((final e) => e.partner == name).length;

  /// `jLabelOf` — `'{n} entry/entries'`.
  String entryCountLabel(final String name) {
    final c = countOf(name);
    return c == 1 ? '$c entry' : '$c entries';
  }

  /// Unique partner names (entry order) not yet deleted, as manage rows.
  List<JournalPartnerRow> get partnerRows {
    final names = <String>[];
    for (final e in entries) {
      if (!names.contains(e.partner)) {
        names.add(e.partner);
      }
    }
    return [
      for (final n in names)
        if (!deletedPartners.contains(n))
          JournalPartnerRow(
            name: n,
            initial: n.isEmpty ? '' : n[0],
            current: n == 'Sam',
            deletable: n != 'Sam',
            avBg: n == 'Sam' ? 0xFF5E7B60 : 0xFFD8DDD0,
            avColor: n == 'Sam' ? 0xFFFFFFFF : 0xFF5E6B54,
            tag: n == 'Sam' ? jmTagCurrent : jmTagPast,
            tagColor: n == 'Sam' ? 0xFF55875D : 0xFF8A6A2C,
            tagBg: n == 'Sam' ? 0xFFE7EEE4 : 0xFFF3EAD3,
            sub:
                entryCountLabel(n) +
                (n == 'Sam' ? ' · linked now' : ' · no longer linked'),
          ),
    ];
  }

  bool get confirmOpen => confirmPartner.isNotEmpty;
  bool get toastVisible => toast.isNotEmpty;

  /// `jmConfirmCountLabel`.
  String get confirmCountLabel =>
      confirmPartner.isEmpty ? '' : entryCountLabel(confirmPartner);

  /// `jmConfirmBtnLabel` — `'Delete {n} entries'`.
  String get confirmButtonLabel => confirmPartner.isEmpty
      ? 'Delete'
      : 'Delete ${entryCountLabel(confirmPartner)}';

  // ── Score trend (spec 07 §4.13) ────────────────────────────────────────

  /// Empty if Sam was bulk-deleted; else the fixed series.
  List<TrendSample> get trendSeries =>
      deletedPartners.contains('Sam') ? const [] : trendWithSam;

  bool get trendHas => trendSeries.length >= 2;
  String get trendLast => trendSeries.isEmpty ? '' : trendSeries.last.grade;
  TrendDirection get trendDir => trendDirection(trendSeries);
  String get trendSummaryText => trendSummary(trendSeries);
  List<TrendPoint> get trendChartPoints => trendPoints(trendSeries);

  /// `jSyncChipShown` — hidden once Sam's records are bulk-deleted.
  bool get syncChipShown => !deletedPartners.contains('Sam');

  /// `jdShared` — the open entry is with Sam and Sam is not deleted.
  bool isShared(final String kind) =>
      (kind == 'yellow' || kind == 'clear') && syncChipShown;

  // ── Private notes (spec 03 §§5–6) ──────────────────────────────────────

  JournalNote? noteFor(final String kind) => notes[kind];

  /// `jdHasNote` — true when the note text is non-empty.
  bool hasNote(final String kind) => (notes[kind]?.text ?? '').isNotEmpty;

  String noteText(final String kind) => notes[kind]?.text ?? '';

  /// `jdNoteMeta` — `'Written {ts}'` (+ `' · last edited {ts}'` if edited).
  String noteMeta(final String kind) {
    final n = notes[kind];
    if (n == null) {
      return '';
    }
    final written = jNoteMetaWritten(fmtTs(n.createdAt));
    return n.updatedAt != n.createdAt
        ? written + jNoteMetaEdited(fmtTs(n.updatedAt))
        : written;
  }

  bool noteHasRevisions(final String kind) =>
      (notes[kind]?.revisions ?? const []).isNotEmpty;

  /// `jdNoteRevLabel`.
  String noteRevLabel(final String kind) {
    final n = notes[kind];
    if (n == null) {
      return '';
    }
    return n.text.isNotEmpty
        ? jNoteRevLabelActive(n.revisions.length)
        : jNoteRevLabelDeleted(n.revisions.length);
  }

  /// `jdNoteRowLabel`.
  String noteRowLabel(final String kind) =>
      hasNote(kind) ? jNoteRowEdit : jNoteRowAdd;

  bool get noteEditorOpen => noteKind.isNotEmpty;

  /// Save enabled when the trimmed draft is non-empty.
  bool get canSaveNote => (noteDraft ?? '').trim().isNotEmpty;

  /// Revision viewer list: Current (or Deleted) first, then revisions
  /// newest-first tagged Earlier (spec 03 §6, verbatim ordering).
  List<NoteRevisionItem> revisionItems(final String kind) {
    final n = notes[kind];
    if (n == null) {
      return const [];
    }
    return [
      if (n.text.isNotEmpty)
        NoteRevisionItem(
          tag: jnTagCurrent,
          at: fmtTs(n.updatedAt),
          text: n.text,
        )
      else
        NoteRevisionItem(
          tag: jnTagDeleted,
          at: fmtTs(n.updatedAt),
          text: jNoteDeletedCardText(fmtTs(n.updatedAt)),
        ),
      for (final r in n.revisions.reversed)
        NoteRevisionItem(tag: jnTagEarlier, at: fmtTs(r.at), text: r.text),
    ];
  }

  @override
  List<Object?> get props => [
    entries,
    notes,
    unlocked,
    practice,
    deletedPartners,
    confirmPartner,
    ack,
    toast,
    noteKind,
    noteDraft,
  ];
}
