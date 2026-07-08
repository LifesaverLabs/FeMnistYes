// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

part of 'journal_cubit.dart';

/// A partner row on the Manage-entries screen (spec 03 §10).
class JournalPartnerRow extends Equatable {
  const JournalPartnerRow({
    required this.name,
    required this.initial,
    required this.current,
    required this.deletable,
    required this.avatarBg,
    required this.avatarColor,
    required this.tag,
    required this.tagColor,
    required this.tagBg,
    required this.sub,
  });

  final String name;
  final String initial;
  final bool current;
  final bool deletable;
  final int avatarBg;
  final int avatarColor;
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
    avatarBg,
    avatarColor,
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
    this.currentPartnerName = kDemoPartnerName,
    this.unlocked = false,
    this.practice = false,
    this.deletedPartners = const [],
    this.confirmPartner = '',
    this.deleteAcknowledged = false,
    this.toast = '',
    this.noteKind = '',
    this.noteDraft,
  });

  /// All entries ever recorded (bulk-deleted partners are filtered out in
  /// [visibleEntries]).
  final List<JournalEntry> entries;

  /// Private notes keyed by entry kind (`'yellow'`/`'clear'`).
  final Map<String, JournalNote> notes;

  /// Name of the currently linked partner (used to mark their entries as the
  /// current, non-deletable partner). Defaults to the demo partner until a
  /// real pairing supplies the partner's name.
  final String currentPartnerName;

  /// Journal unlocked (`vals.locked = !unlocked`).
  final bool unlocked;

  /// Practice mode — a practice session never counts toward the bond streak.
  final bool practice;

  /// Partner names whose entries were bulk-deleted.
  final List<String> deletedPartners;

  /// Partner name pending delete confirmation ('' = closed).
  final String confirmPartner;

  /// Delete acknowledgement checkbox.
  final bool deleteAcknowledged;

  /// Post-delete toast text.
  final String toast;

  /// Which entry's note composer is open ('' = closed).
  final String noteKind;

  /// Note editor draft text.
  final String? noteDraft;

  static const Object _unset = Object();

  JournalState copyWith({
    final List<JournalEntry>? entries,
    final Map<String, JournalNote>? notes,
    final String? currentPartnerName,
    final bool? unlocked,
    final bool? practice,
    final List<String>? deletedPartners,
    final String? confirmPartner,
    final bool? deleteAcknowledged,
    final String? toast,
    final String? noteKind,
    final Object? noteDraft = _unset,
  }) => JournalState(
    entries: entries ?? this.entries,
    notes: notes ?? this.notes,
    currentPartnerName: currentPartnerName ?? this.currentPartnerName,
    unlocked: unlocked ?? this.unlocked,
    practice: practice ?? this.practice,
    deletedPartners: deletedPartners ?? this.deletedPartners,
    confirmPartner: confirmPartner ?? this.confirmPartner,
    deleteAcknowledged: deleteAcknowledged ?? this.deleteAcknowledged,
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

  /// Entries whose partner is in [deletedPartners] are hidden.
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

  /// `'{n} entry/entries'`.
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
            initial: n.isEmpty ? '' : n[0].toUpperCase(),
            current: n == currentPartnerName,
            deletable: n != currentPartnerName,
            avatarBg: n == currentPartnerName ? 0xFF5E7B60 : 0xFFD8DDD0,
            avatarColor: n == currentPartnerName ? 0xFFFFFFFF : 0xFF5E6B54,
            tag: n == currentPartnerName
                ? journalManageTagCurrent
                : journalManageTagPast,
            tagColor: n == currentPartnerName ? 0xFF55875D : 0xFF8A6A2C,
            tagBg: n == currentPartnerName ? 0xFFE7EEE4 : 0xFFF3EAD3,
            sub:
                entryCountLabel(n) +
                (n == currentPartnerName
                    ? ' · linked now'
                    : ' · no longer linked'),
          ),
    ];
  }

  bool get confirmOpen => confirmPartner.isNotEmpty;
  bool get toastVisible => toast.isNotEmpty;

  /// Entry-count label for the partner pending delete confirmation.
  String get confirmCountLabel =>
      confirmPartner.isEmpty ? '' : entryCountLabel(confirmPartner);

  /// `'Delete {n} entries'`.
  String get confirmButtonLabel => confirmPartner.isEmpty
      ? 'Delete'
      : 'Delete ${entryCountLabel(confirmPartner)}';

  // ── Score trend (spec 07 §4.13) ────────────────────────────────────────

  /// The chartable score series, oldest-first.
  ///
  /// Real entries (minted from real session ends, carrying `endedAt`/`grade`)
  /// chart their own series for the current partner. A journal holding only
  /// the demo seeds keeps the demo's fixed series; an empty journal (a device
  /// with no real history yet) or a bulk-deleted current partner charts
  /// nothing. Real and demo data never mix: one real entry anywhere switches
  /// the chart to real-only.
  List<TrendSample> get trendSeries {
    if (deletedPartners.contains(currentPartnerName)) {
      return const [];
    }
    final bool anyReal = entries.any((final e) => e.endedAt != null);
    if (!anyReal) {
      return entries.isEmpty ? const [] : demoScoreTrend;
    }
    // Entries are held newest-first; the chart runs oldest → newest.
    return [
      for (final e in entries.reversed)
        if (e.endedAt != null &&
            e.grade != null &&
            e.partner == currentPartnerName)
          TrendSample(
            date: trendDateLabel(e.endedAt!),
            grade: e.grade!,
            value: trendValueForGrade(e.grade!),
          ),
    ];
  }

  bool get hasTrend => trendSeries.length >= 2;
  String get trendLast => trendSeries.isEmpty ? '' : trendSeries.last.grade;
  TrendDirection get trendDir => trendDirection(trendSeries);
  String get trendSummaryText => trendSummary(trendSeries);
  List<TrendPoint> get trendChartPoints => trendPoints(trendSeries);

  /// Hidden once the current partner's records are bulk-deleted.
  bool get syncChipShown => !deletedPartners.contains(currentPartnerName);

  /// The open entry is with the current partner and they are not deleted.
  bool isShared(final String kind) =>
      (kind == 'yellow' || kind == 'clear') && syncChipShown;

  // ── Private notes (spec 03 §§5–6) ──────────────────────────────────────

  JournalNote? noteFor(final String kind) => notes[kind];

  /// True when the note text is non-empty.
  bool hasNote(final String kind) => (notes[kind]?.text ?? '').isNotEmpty;

  String noteText(final String kind) => notes[kind]?.text ?? '';

  /// `'Written {ts}'` (+ `' · last edited {ts}'` if edited).
  String noteMeta(final String kind) {
    final n = notes[kind];
    if (n == null) {
      return '';
    }
    final written = journalNoteMetaWritten(fmtTs(n.createdAt));
    return n.updatedAt != n.createdAt
        ? written + journalNoteMetaEdited(fmtTs(n.updatedAt))
        : written;
  }

  bool noteHasRevisions(final String kind) =>
      (notes[kind]?.revisions ?? const []).isNotEmpty;

  /// Version-history label for the note.
  String noteRevLabel(final String kind) {
    final n = notes[kind];
    if (n == null) {
      return '';
    }
    return n.text.isNotEmpty
        ? journalNoteRevLabelActive(n.revisions.length)
        : journalNoteRevLabelDeleted(n.revisions.length);
  }

  /// Row label for adding or editing the note.
  String noteRowLabel(final String kind) =>
      hasNote(kind) ? journalNoteRowEdit : journalNoteRowAdd;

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
          tag: journalNoteTagCurrent,
          at: fmtTs(n.updatedAt),
          text: n.text,
        )
      else
        NoteRevisionItem(
          tag: journalNoteTagDeleted,
          at: fmtTs(n.updatedAt),
          text: journalNoteDeletedCardText(fmtTs(n.updatedAt)),
        ),
      for (final r in n.revisions.reversed)
        NoteRevisionItem(
          tag: journalNoteTagEarlier,
          at: fmtTs(r.at),
          text: r.text,
        ),
    ];
  }

  @override
  List<Object?> get props => [
    entries,
    notes,
    currentPartnerName,
    unlocked,
    practice,
    deletedPartners,
    confirmPartner,
    deleteAcknowledged,
    toast,
    noteKind,
    noteDraft,
  ];
}
