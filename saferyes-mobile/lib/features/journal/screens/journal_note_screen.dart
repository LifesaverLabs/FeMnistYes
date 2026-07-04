// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/journal/cubit/journal_copy.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

// Non-token hexes from spec 03 §§5–6 (see journal_screen.dart precedent for
// inline colors that don't yet have SyColors tokens).
const Color _privacyText = Color(0xFF4A5A44);
const Color _evidenceText = Color(0xFF5C5340);
const Color _textareaBorder = Color(0xFFE8EBE3);
const Color _saveDisabledBg = Color(0xFFC2C8BC);

/// Opens the private-note composer for [kind] (`'yellow'`/`'clear'`) — spec 03
/// §5 / spec 07 §4.13. Seeds the draft from the current note via
/// [JournalCubit.openNote].
Future<void> showJournalNote(
  final BuildContext context, {
  required final String kind,
}) {
  context.read<JournalCubit>().openNote(kind);
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (final _) => const JournalNoteScreen()),
  );
}

/// Opens the tamper-evident version history for the note on [kind] — spec 03
/// §6. Read-only; no cubit mutation.
Future<void> showJournalNoteHistory(
  final BuildContext context, {
  required final String kind,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (final _) => JournalNoteHistoryScreen(kind: kind),
  ),
);

/// Private-note composer (spec 03 §5). One note per entry, on this phone only;
/// every saved version is timestamped and kept as tamper-evident history.
class JournalNoteScreen extends StatefulWidget {
  const JournalNoteScreen({super.key});

  @override
  State<JournalNoteScreen> createState() => _JournalNoteScreenState();
}

class _JournalNoteScreenState extends State<JournalNoteScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<JournalCubit>().state.noteDraft ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final JournalCubit cubit = context.watch<JournalCubit>();
    final JournalState state = cubit.state;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String kind = state.noteKind;

    void cancel() {
      cubit.closeNote();
      Navigator.of(context).pop();
    }

    void save() {
      cubit.saveNote();
      Navigator.of(context).pop();
    }

    void delete() {
      cubit.deleteNote();
      Navigator.of(context).pop();
    }

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top bar — Cancel (back-row style) / Save.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: cancel,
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
                          'Cancel',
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
                  GestureDetector(
                    onTap: state.canSaveNote ? save : null,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: state.canSaveNote
                            ? SyColors.sage
                            : _saveDisabledBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          fontFamily: SyType.sans,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.journalNoteTitle,
                style: SyType.screenTitle.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 14),
              // Privacy banner.
              _Banner(
                bg: SyColors.sageTint,
                icon: Symbols.lock,
                iconColor: SyColors.sage,
                text: l10n.journalNotePrivacyBanner,
                textColor: _privacyText,
                fontSize: 12,
                alignTop: false,
              ),
              const SizedBox(height: 10),
              // Evidence banner.
              _Banner(
                bg: SyColors.goldTint,
                icon: Symbols.history_edu,
                iconColor: SyColors.goldText,
                text: l10n.journalNoteEvidenceBanner,
                textColor: _evidenceText,
                fontSize: 11.5,
                alignTop: true,
              ),
              const SizedBox(height: 14),
              // Textarea.
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: SyColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _textareaBorder, width: 1.5),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
                  child: TextField(
                    controller: _controller,
                    onChanged: cubit.changeNoteDraft,
                    expands: true,
                    maxLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    keyboardType: TextInputType.multiline,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 14.5,
                      height: 1.6,
                      color: SyColors.ink,
                    ),
                    decoration: InputDecoration.collapsed(
                      hintText: l10n.journalNotePlaceholder,
                      hintStyle: const TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 14.5,
                        height: 1.6,
                        color: SyColors.mutedLight,
                      ),
                    ),
                  ),
                ),
              ),
              // Delete link — only when a saved note exists.
              if (state.hasNote(kind)) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: delete,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Text(
                      l10n.journalNoteDeleteLink,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: SyColors.red,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Note version-history viewer (spec 03 §6). Renders [JournalState.revisionItems]
/// newest-first: the current (or deleted) card, then each earlier version.
class JournalNoteHistoryScreen extends StatelessWidget {
  const JournalNoteHistoryScreen({required this.kind, super.key});

  final String kind;

  @override
  Widget build(final BuildContext context) {
    final JournalState state = context.watch<JournalCubit>().state;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final items = state.revisionItems(kind);
    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                      'Back',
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
              const SizedBox(height: 12),
              Text(
                l10n.journalNoteHistoryTitle,
                style: SyType.screenTitle.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 13),
              _Banner(
                bg: SyColors.goldTint,
                icon: Symbols.verified_user,
                iconColor: SyColors.goldText,
                text: l10n.journalNoteHistoryBanner,
                textColor: _evidenceText,
                fontSize: 12,
                alignTop: true,
              ),
              const SizedBox(height: 13),
              for (final item in items) ...[
                _RevisionCard(item: item),
                const SizedBox(height: 13),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RevisionCard extends StatelessWidget {
  const _RevisionCard({required this.item});

  final NoteRevisionItem item;

  @override
  Widget build(final BuildContext context) {
    // Tag palette (spec 03 §6): Current green / Deleted red / Earlier muted.
    final (Color tagColor, Color tagBg, Color textColor) = switch (item.tag) {
      journalNoteTagCurrent => (
        SyColors.sageSuccess,
        SyColors.sageTint,
        SyColors.ink,
      ),
      journalNoteTagDeleted => (
        SyColors.red,
        SyColors.redTint,
        SyColors.goldText,
      ),
      _ => (SyColors.muted, const Color(0xFFEDEFE8), SyColors.ink2Alt),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: tagBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.tag.toUpperCase(),
                  style: TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: tagColor,
                  ),
                ),
              ),
              Text(
                item.at,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 11,
                  color: SyColors.mutedLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            item.text,
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              height: 1.55,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// A leading-icon informational banner used by the composer and history views.
class _Banner extends StatelessWidget {
  const _Banner({
    required this.bg,
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
    required this.fontSize,
    required this.alignTop,
  });

  final Color bg;
  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;
  final double fontSize;
  final bool alignTop;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(13, 9, 13, 9),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: alignTop
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(top: alignTop ? 1 : 0),
          child: Icon(icon, size: 18, color: iconColor, fill: 1),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: fontSize,
              height: 1.45,
              color: textColor,
            ),
          ),
        ),
      ],
    ),
  );
}
