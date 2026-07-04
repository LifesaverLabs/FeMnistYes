// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/journal/models/journal_entry.dart';
import 'package:saferyes/features/journal/models/score_trend.dart';
import 'package:saferyes/features/journal/screens/journal_detail_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Journal tab (spec 01 §6). Locked by default; unlocking is biometric-gated
/// in a later slice (this slice unlocks directly). The unlocked entry list is
/// built in a later slice.
class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final JournalCubit cubit = context.watch<JournalCubit>();
    if (cubit.state.locked) {
      return _LockedView(onUnlock: cubit.unlockJournal);
    }
    return _Unlocked(state: cubit.state);
  }
}

/// Locked journal state (spec 01 §6.1): centered lock, title, body, unlock.
class _LockedView extends StatelessWidget {
  const _LockedView({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: SyColors.sageTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Symbols.lock,
              size: 34,
              color: SyColors.sage,
              fill: 1,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.journalLockedTitle,
            textAlign: TextAlign.center,
            style: SyType.screenTitle.copyWith(fontSize: 23),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.journalLockedBody,
            textAlign: TextAlign.center,
            style: SyType.caption.copyWith(fontSize: 13.5, height: 1.55),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: onUnlock,
            icon: const Icon(Symbols.familiar_face_and_zone, size: 19),
            label: Text(l10n.journalUnlockButton),
          ),
        ],
      ),
    );
  }
}

/// Unlocked journal (spec 01 §6.2): header, chips, score trend, entries.
class _Unlocked extends StatelessWidget {
  const _Unlocked({required this.state});

  final JournalState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 64, 24, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                l10n.journalTitle,
                style: SyType.screenTitle.copyWith(fontSize: 28),
              ),
              Row(
                children: [
                  const Icon(Symbols.lock, size: 15, color: SyColors.muted),
                  const SizedBox(width: 5),
                  Text(l10n.journalOnDeviceOnly, style: SyType.caption),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (state.syncChipShown) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: SyColors.sageTint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Symbols.cloud_done,
                        size: 15,
                        color: SyColors.sageSuccess,
                        fill: 1,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.journalSyncChipLabel,
                        style: const TextStyle(
                          fontFamily: SyType.sans,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: SyColors.sageSuccess,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ] else
                const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Symbols.tune, size: 16, color: SyColors.sage),
                  const SizedBox(width: 5),
                  Text(
                    l10n.journalManageEntriesLabel,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: SyColors.sage,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (state.hasTrend) ...[
            const SizedBox(height: 16),
            _TrendCard(state: state),
          ],
          const SizedBox(height: 8),
          for (final group in state.monthGroups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 16, 2, 4),
              child: Text(group.month, style: SyType.overline(size: 13)),
            ),
            for (final entry in group.entries) ...[
              _EntryCard(entry: entry),
              const SizedBox(height: 10),
            ],
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            decoration: BoxDecoration(
              color: SyColors.sageTint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.journalReflectionHeader,
                  style: SyType.overline(color: SyColors.sage),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.journalReflectionBody,
                  style: SyType.body.copyWith(
                    color: SyColors.ink2,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.journalReflectionCta,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SyColors.sage,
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

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.state});

  final JournalState state;

  @override
  Widget build(final BuildContext context) {
    final (IconData icon, Color color) = switch (state.trendDir) {
      TrendDirection.up => (Symbols.trending_up, SyColors.sageDeep),
      TrendDirection.down => (Symbols.trending_down, SyColors.red),
      TrendDirection.flat => (Symbols.trending_flat, SyColors.muted),
    };
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 13),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(l10n.journalTrendHeader, style: SyType.overline()),
              ),
              Text(
                state.trendLast,
                style: const TextStyle(
                  fontFamily: SyType.serif,
                  fontSize: 23,
                  color: SyColors.sageSuccess,
                  height: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 5),
              Expanded(
                child: Text(state.trendSummaryText, style: SyType.caption),
              ),
            ],
          ),
          const SizedBox(height: 11),
          SizedBox(
            height: 92,
            width: double.infinity,
            child: CustomPaint(painter: _TrendPainter(state.trendChartPoints)),
          ),
        ],
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter(this.points);

  final List<TrendPoint> points;

  @override
  void paint(final Canvas canvas, final Size size) {
    if (points.length < 2) {
      return;
    }
    // Prototype viewBox is 300×92; scale x to the widget width, keep y in 0–92.
    Offset at(final TrendPoint p) => Offset(p.x / 300 * size.width, p.y);

    final line = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (final p in points.skip(1)) {
      final o = at(p);
      line.lineTo(o.dx, o.dy);
    }

    final area = Path.from(line)
      ..lineTo(at(points.last).dx, 74)
      ..lineTo(at(points.first).dx, 74)
      ..close();
    canvas.drawPath(area, Paint()..color = const Color(0xB3E7EEE4));

    canvas.drawPath(
      line,
      Paint()
        ..color = SyColors.sage
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final last = at(points.last);
    canvas
      ..drawCircle(last, 4.5, Paint()..color = SyColors.sageSuccess)
      ..drawCircle(
        last,
        4.5,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(final _TrendPainter oldDelegate) =>
      oldDelegate.points != points;
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: () => showJournalDetail(context, entry),
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 15),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  entry.title,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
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
          const SizedBox(height: 9),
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
              Expanded(child: Text(entry.statusNote, style: SyType.caption)),
            ],
          ),
        ],
      ),
    ),
  );
}
