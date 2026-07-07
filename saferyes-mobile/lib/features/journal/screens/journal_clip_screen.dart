// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/journal/cubit/journal_copy.dart';
import 'package:saferyes/l10n/app_localizations.dart';

// Non-token hexes from spec 03 §§7–9 (inline, per journal_screen.dart
// precedent for design colors without a SyColors token yet).
const Color _clipTitleInk = Color(0xFF4A4636);
const Color _clipMetaGold = Color(0xFF8A6A2C); // == SyColors.goldText
const Color _chevronGold = Color(0xFFB99B57);
const Color _rowMuted = Color(0xFF6C7264);
const Color _keptChipBg = Color(0xFFF0E6CE);
const Color _covText = Color(0xFF3E4A3F); // == SyColors.ink2
const Color _covDivider = Color(0xFFEEF0E9); // == SyColors.sageTint2
const Color _exceptionBg = Color(0xFFEAF0E6);
const Color _exceptionText = Color(0xFF33502F);
const Color _radioUnchecked = Color(0xFFB7BEAE);
const Color _unlockDisabledBg = Color(0xFFD9CDB0);
// Player (spec 03 §9).
const Color _playerEyebrow = Color(0xFF8FBE97);
const Color _waveGold = Color(0xFFE8CE9A);
const Color _wavePaused = Color(0x66E8CE9A); // rgba(232,206,154,.4)
const Color _playGlyphInk = Color(0xFF3A2F18);
const Color _playerTimeGray = Color(0xFF7E877D);
const Color _playerFooterBg = Color(0x0FFFFFFF); // rgba(255,255,255,.06)

/// Opens the sealed conflict-clip surface (spec 03 §§7–9 / spec 07 §4.14): the
/// clip card with its keep/delete affordances, the access-covenant sheet, and
/// the in-memory player. Keeping is unilateral; deleting a copy the partner
/// also holds needs both signatures.
Future<void> showJournalClip(final BuildContext context) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (final _) => const JournalClipScreen()),
    );

/// Sealed-clip detail. Renders the player full-screen when open, otherwise the
/// clip card with the covenant / delete sheets layered on top.
class JournalClipScreen extends StatelessWidget {
  const JournalClipScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final ClipCubit cubit = context.watch<ClipCubit>();
    final ClipState state = cubit.state;

    if (state.playerOn) {
      return _Player(cubit: cubit, state: state);
    }

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: Stack(
          children: [
            _ClipDetail(cubit: cubit, state: state),
            if (state.delConfirmOpen) _DeleteSheet(cubit: cubit),
            if (state.covenantOpen) _CovenantSheet(cubit: cubit, state: state),
          ],
        ),
      ),
    );
  }
}

// ── Clip card (spec 03 §4.1 sealed-clip card) ──────────────────────────────

class _ClipDetail extends StatelessWidget {
  const _ClipDetail({required this.cubit, required this.state});

  final ClipCubit cubit;
  final ClipState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            behavior: HitTestBehavior.opaque,
            child: const Row(
              children: [
                Icon(Symbols.arrow_back_ios_new, size: 18, color: SyColors.ink),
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
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: SyColors.goldTint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header — mic + title/sub.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Symbols.mic,
                      size: 20,
                      color: _clipMetaGold,
                      fill: 1,
                    ),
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
                  ],
                ),
                // Replay row — hidden once the clip is gone.
                if (state.replayable) ...[
                  const SizedBox(height: 11),
                  _ReplayRow(state: state, onTap: cubit.playOpen),
                ],
                const SizedBox(height: 11),
                _StateRow(cubit: cubit, state: state),
                const SizedBox(height: 8),
                Text(
                  l10n.clipBothFooter,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 10.5,
                    height: 1.45,
                    color: _clipMetaGold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReplayRow extends StatelessWidget {
  const _ReplayRow({required this.state, required this.onTap});

  final ClipState state;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // Static "for your eyes" line until first open, then the logged count.
    final String sub = state.plays == 0
        ? l10n.clipPlayLineFresh
        : clipPlayLineOpened(state.plays);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: SyColors.card,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: _clipMetaGold,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Symbols.play_arrow,
                size: 19,
                color: Colors.white,
                fill: 1,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.clipPlayRowTitle,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _clipTitleInk,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    sub,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 11,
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
}

/// The clip state row: idle → two buttons, kept → chip + delete, delSent →
/// waiting + demo confirm, gone → tombstone (spec 03 §4.1).
class _StateRow extends StatelessWidget {
  const _StateRow({required this.cubit, required this.state});

  final ClipCubit cubit;
  final ClipState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    switch (state.stage) {
      case ClipStage.idle:
        return Row(
          children: [
            Expanded(
              child: _PillButton(
                label: l10n.clipKeepButton,
                color: _clipTitleInk,
                onTap: cubit.keep,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _PillButton(
                label: l10n.clipDeleteNowButton,
                color: SyColors.red,
                onTap: cubit.delStart,
              ),
            ),
          ],
        );
      case ClipStage.kept:
        return Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _keptChipBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.clipKeptChip,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _clipTitleInk,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _PillButton(
                label: 'Delete',
                color: SyColors.red,
                onTap: cubit.delStart,
              ),
            ),
          ],
        );
      case ClipStage.delSent:
        return Container(
          padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
          decoration: BoxDecoration(
            color: SyColors.card,
            borderRadius: BorderRadius.circular(12),
          ),
          // The partner confirms the deletion on their own phone; that
          // acceptance arrives over the couple-sync channel and drives
          // ClipCubit.partnerConfirm — no self-serve confirm on this device.
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Symbols.hourglass_top, size: 19, color: _clipMetaGold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.clipDelSentRow,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    color: _rowMuted,
                  ),
                ),
              ),
            ],
          ),
        );
      case ClipStage.gone:
        return Container(
          padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
          decoration: BoxDecoration(
            color: SyColors.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Symbols.delete_forever, size: 19, color: _rowMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.clipGoneRow,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    color: _rowMuted,
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    ),
  );
}

// ── Delete confirm sheet (spec 03 §7) ──────────────────────────────────────

class _DeleteSheet extends StatelessWidget {
  const _DeleteSheet({required this.cubit});

  final ClipCubit cubit;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // The same sheet serves both directions of the own-copy delete: this
    // user asking (delSend), or the PARTNER's request arriving over the
    // link — agreeing then deletes THIS phone's copy and reports back.
    final bool fromPartner = cubit.state.partnerDeleteRequested;
    return _SheetScaffold(
      onScrimTap: cubit.delCancel,
      children: [
        Center(
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: SyColors.redTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Symbols.delete,
              size: 26,
              color: SyColors.red,
              fill: 1,
            ),
          ),
        ),
        const SizedBox(height: 13),
        Text(
          fromPartner
              ? 'Your partner deleted their copy'
              : l10n.clipDeleteTitle,
          textAlign: TextAlign.center,
          style: SyType.screenTitle.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 13),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            fromPartner
                ? 'They asked you to delete yours too. Your copy is yours '
                      'alone — nothing happens unless you agree here.'
                : l10n.clipDeleteBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              height: 1.6,
              color: _rowMuted,
            ),
          ),
        ),
        const SizedBox(height: 17),
        GestureDetector(
          onTap: fromPartner ? cubit.agreeToPartnerDelete : cubit.delSend,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: SyColors.red,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              l10n.clipRequestDeletion,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        TextButton(
          onPressed: cubit.delCancel,
          child: Text(
            l10n.clipKeepIt,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: SyColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Access-covenant sheet (spec 03 §8) ─────────────────────────────────────

class _CovenantSheet extends StatelessWidget {
  const _CovenantSheet({required this.cubit, required this.state});

  final ClipCubit cubit;
  final ClipState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return _SheetScaffold(
      onScrimTap: cubit.playCancel,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: SyColors.mutedLight2,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: SyColors.goldTint,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Symbols.hearing,
            size: 26,
            color: _clipMetaGold,
            fill: 1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.clipCovTitle,
          style: SyType.screenTitle.copyWith(fontSize: 22, height: 1.2),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.clipCovBody,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13,
            height: 1.6,
            color: _rowMuted,
          ),
        ),
        const SizedBox(height: 12),
        // Covenant promises.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: SyColors.card,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [SyColors.cardShadow],
          ),
          child: Column(
            children: [
              _CovRow(
                icon: Symbols.groups,
                text: l10n.clipCovTrust,
                border: true,
              ),
              _CovRow(
                icon: Symbols.block,
                text: l10n.clipCovNoPost,
                border: true,
              ),
              _CovRow(
                icon: Symbols.visibility,
                text: l10n.clipCovLogged,
                border: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Exception banner.
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: _exceptionBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Symbols.gavel,
                  size: 20,
                  color: SyColors.sageSuccess,
                  fill: 1,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.clipCovException,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    height: 1.5,
                    color: _exceptionText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Agree toggle.
        GestureDetector(
          onTap: cubit.covenantToggle,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Row(
              children: [
                Icon(
                  state.covenantAgree
                      ? Symbols.check_circle
                      : Symbols.radio_button_unchecked,
                  size: 24,
                  color: state.covenantAgree ? SyColors.sage : _radioUnchecked,
                  fill: state.covenantAgree ? 1 : 0,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.clipCovAgreeLabel,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: SyColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Unlock & play — guarded by the covenant agreement.
        GestureDetector(
          onTap: state.covenantAgree ? cubit.playStart : null,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.all(14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: state.covenantAgree ? _clipMetaGold : _unlockDisabledBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Symbols.fingerprint, size: 19, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  l10n.clipUnlockPlay,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        Center(
          child: TextButton(
            onPressed: cubit.playCancel,
            child: Text(
              l10n.clipNotNow,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: SyColors.muted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CovRow extends StatelessWidget {
  const _CovRow({required this.icon, required this.text, required this.border});

  final IconData icon;
  final String text;
  final bool border;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: border
          ? const Border(bottom: BorderSide(color: _covDivider))
          : null,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 20, color: SyColors.sage),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12.5,
              height: 1.5,
              color: _covText,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Scrim + bottom-anchored rounded sheet shared by the covenant and delete
/// sheets. Scrollable so tall content (the covenant) never overflows.
class _SheetScaffold extends StatelessWidget {
  const _SheetScaffold({
    required this.onScrimTap,
    required this.children,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  final VoidCallback onScrimTap;
  final List<Widget> children;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(final BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: GestureDetector(
          onTap: onScrimTap,
          behavior: HitTestBehavior.opaque,
          child: const ColoredBox(color: SyColors.scrim),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          decoration: const BoxDecoration(
            color: SyColors.canvas,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: crossAxisAlignment,
              children: children,
            ),
          ),
        ),
      ),
    ],
  );
}

// ── Sealed clip player (spec 03 §9) ────────────────────────────────────────

class _Player extends StatelessWidget {
  const _Player({required this.cubit, required this.state});

  final ClipCubit cubit;
  final ClipState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: SyColors.darkGreen,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 16, 26, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: cubit.playDone,
                behavior: HitTestBehavior.opaque,
                child: const Row(
                  children: [
                    Icon(
                      Symbols.arrow_back_ios_new,
                      size: 18,
                      color: SyColors.mutedLight,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Done',
                      style: TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: SyColors.mutedLight,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.clipPlayerEyebrow,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                        color: _playerEyebrow,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      cubit.playerTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: SyType.serif,
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      cubit.playerSub,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 12,
                        color: SyColors.mutedLight,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _Waveform(playing: state.playing),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 230,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            state.playing
                                ? l10n.clipElapsedPlaying
                                : l10n.clipElapsedPaused,
                            style: const TextStyle(
                              fontFamily: SyType.sans,
                              fontSize: 11,
                              color: _playerTimeGray,
                            ),
                          ),
                          Text(
                            l10n.clipTotal,
                            style: const TextStyle(
                              fontFamily: SyType.sans,
                              fontSize: 11,
                              color: _playerTimeGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: cubit.playToggle,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: _waveGold,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x47E8CE9A),
                              blurRadius: 24,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          state.playing ? Symbols.pause : Symbols.play_arrow,
                          size: 38,
                          color: _playGlyphInk,
                          fill: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Footer — memory note + logged/notified line.
              _PlayerFooterRow(
                icon: Symbols.lock,
                iconColor: _playerEyebrow,
                text: l10n.clipMemoryNote,
              ),
              const SizedBox(height: 8),
              _PlayerFooterRow(
                icon: Symbols.visibility,
                iconColor: _waveGold,
                text: clipLoggedLineFor(state.plays),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Waveform extends StatelessWidget {
  const _Waveform({required this.playing});

  final bool playing;

  @override
  Widget build(final BuildContext context) {
    final List<int> heights = clipWaveHeights();
    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < heights.length; i++) ...[
            Container(
              width: 3,
              height: heights[i].toDouble(),
              decoration: BoxDecoration(
                color: playing ? _waveGold : _wavePaused,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (i != heights.length - 1) const SizedBox(width: 3),
          ],
        ],
      ),
    );
  }
}

class _PlayerFooterRow extends StatelessWidget {
  const _PlayerFooterRow({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
    decoration: BoxDecoration(
      color: _playerFooterBg,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 11.5,
              height: 1.45,
              color: SyColors.darkGreenText,
            ),
          ),
        ),
      ],
    ),
  );
}
