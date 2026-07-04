// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/journal/models/journal_entry.dart';
import 'package:saferyes/features/journal/screens/journal_clip_screen.dart';
import 'package:saferyes/features/journal/screens/journal_note_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

// Non-token hexes from spec 03 §4 (see journal_screen.dart / journal_clip_screen.dart
// precedent for design colors that don't yet have a SyColors token).
const Color _clipTitleInk = Color(0xFF4A4636);
const Color _clipMetaGold = Color(0xFF8A6A2C); // == SyColors.goldText
const Color _chevronGold = Color(0xFFB99B57);
const Color _noteRowLabel = Color(0xFF5C5340);
const Color _noteBodyInk = Color(0xFF3C4237);

/// Opens the journal entry-detail host (`jdOpen2`, spec 03 §4) for [entry]: the
/// entry header + status, the private-note section (composer / history), and —
/// for a `'yellow'` entry — the sealed-clip card. The detail reads the ambient
/// [JournalCubit] (and, once the clip surface opens, the `ClipCubit`), so it
/// must be pushed under their providers.
Future<void> showJournalDetail(
  final BuildContext context,
  final JournalEntry entry,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (final _) => JournalDetailScreen(entry: entry),
  ),
);

/// Journal entry detail (`jdOpen2`, spec 03 §4). Hosts the private-note
/// affordances for every entry and the sealed-clip card for a `'yellow'` one.
class JournalDetailScreen extends StatelessWidget {
  const JournalDetailScreen({required this.entry, super.key});

  final JournalEntry entry;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final JournalState state = context.watch<JournalCubit>().state;
    final String kind = entry.detailKind;
    final bool isYellow = kind == 'yellow';

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Back row → journal list.
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                behavior: HitTestBehavior.opaque,
                child: const Row(
                  children: [
                    Icon(
                      Symbols.arrow_back_ios_new,
                      size: 18,
                      color: SyColors.ink,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Journal',
                      style: TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: SyColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Header — title + kind pill.
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      entry.title,
                      style: SyType.screenTitle.copyWith(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Color(entry.kindBg),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      entry.kind,
                      style: TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(entry.kindColor),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Status — dots + status text + note.
              Row(
                children: [
                  for (final dot in entry.dots) ...[
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: Color(dot),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  const SizedBox(width: 3),
                  Text(
                    entry.statusText,
                    style: TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(entry.statusColor),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(entry.statusNote, style: SyType.caption),
                  ),
                ],
              ),
              if (isYellow) ...[
                const SizedBox(height: 16),
                _ClipCard(l10n: l10n),
              ],
              const SizedBox(height: 16),
              _NoteSection(state: state, kind: kind, l10n: l10n),
              const SizedBox(height: 18),
              Text(
                l10n.journalEntryFooter,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 10.5,
                  height: 1.5,
                  color: SyColors.mutedLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The sealed-clip card (spec 03 §4.1) — a tap opens the full clip surface
/// (`showJournalClip`) with its replay / keep / delete affordances.
class _ClipCard extends StatelessWidget {
  const _ClipCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: () => showJournalClip(context),
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: SyColors.goldTint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Symbols.mic, size: 20, color: _clipMetaGold, fill: 1),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.clipCardTitle,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _clipTitleInk,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  l10n.clipCardSub,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 11.5,
                    color: _clipMetaGold,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Symbols.chevron_right, size: 18, color: _chevronGold),
        ],
      ),
    ),
  );
}

/// The private-note section (spec 03 §4.3): the note card (when a note exists),
/// the version-history row (when revisions exist), and the always-present
/// add/edit row. Composer + history are keyed by the entry's [kind].
class _NoteSection extends StatelessWidget {
  const _NoteSection({
    required this.state,
    required this.kind,
    required this.l10n,
  });

  final JournalState state;
  final String kind;
  final AppLocalizations l10n;

  @override
  Widget build(final BuildContext context) {
    final bool hasNote = state.hasNote(kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Note card — only when the entry carries note text.
        if (hasNote) ...[
          GestureDetector(
            onTap: () => showJournalNote(context, kind: kind),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: SyColors.card,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [SyColors.cardShadow],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.journalNoteHeader,
                          style: SyType.overline(),
                        ),
                      ),
                      const Icon(
                        Symbols.edit,
                        size: 17,
                        color: SyColors.mutedLight,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    state.noteText(kind),
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 13.5,
                      height: 1.55,
                      color: _noteBodyInk,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Symbols.schedule,
                        size: 13,
                        color: SyColors.mutedLight,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          state.noteMeta(kind),
                          style: const TextStyle(
                            fontFamily: SyType.sans,
                            fontSize: 10.5,
                            color: SyColors.mutedLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        // Version-history row — only when revisions are sealed with the entry.
        if (state.noteHasRevisions(kind)) ...[
          GestureDetector(
            onTap: () => showJournalNoteHistory(context, kind: kind),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
              decoration: BoxDecoration(
                color: SyColors.card,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [SyColors.cardShadow],
              ),
              child: Row(
                children: [
                  const Icon(Symbols.history, size: 18, color: _clipMetaGold),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      state.noteRevLabel(kind),
                      style: const TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _noteRowLabel,
                      ),
                    ),
                  ),
                  const Icon(
                    Symbols.chevron_right,
                    size: 18,
                    color: _chevronGold,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        // Add/edit row — always shown.
        GestureDetector(
          onTap: () => showJournalNote(context, kind: kind),
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
            decoration: BoxDecoration(
              color: SyColors.sageTint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Symbols.edit_note, size: 20, color: SyColors.sage),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    state.noteRowLabel(kind),
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: SyColors.sage,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
