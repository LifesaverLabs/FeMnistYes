// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/cubit/sti_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

// Structural copy with no AppLocalizations entry yet (the ARB is out of scope
// for this slice). Only the "You → partner" side is rendered: per the app's
// deliberate divergence, the specs' placeholder partner is never fabricated in
// code, so the partner's own disclosure card is supplied by a real pairing and
// is not stubbed here. These transitional literals get swept into the ARB later.
const String _screenTitle = 'Shared health status';
const String _screenSub =
    'What each of you can see is set by the level you each chose — they can '
    "differ, and that's fine.";
const String _youSharedPrefix = 'You shared · ';
const String _youCardTitle = 'You';
const String _youCardSub = 'This is exactly what your partner can see';
const String _dateOnlyLine =
    'Tested-date only — your partner sees the date and that it was verified, '
    'not the individual results.';
const String _verbalLine =
    'Conversation only — nothing is stored in-app. The disclosure lived in '
    'your talk.';
const String _missingSuffix =
    " on file — your partner sees this gap, so nothing's hidden.";
const String _bookedPrefix = 'Test booked for ';
const String _bookedSuffix = ' — your partner can see this is on the way';
const String _legalBanner =
    "Safer Yes doesn't certify anyone is STI-free. This shows that dated lab "
    'results were attested for the major panels — HIV, chlamydia, gonorrhea, '
    'syphilis, hepatitis B & C, herpes, and trichomoniasis. Treat it as '
    'informed confidence, not a medical clearance.';

/// Opens the partner-facing disclosure — "what your partner can see" (spec 05
/// §10 / spec 07 §4.6). Reads the ambient [StiCubit]; renders the local user's
/// shared health status at their chosen sharing level.
Future<void> showStiDisclosure(final BuildContext context) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (final _) => const StiDisclosureScreen(),
      ),
    );

class StiDisclosureScreen extends StatelessWidget {
  const StiDisclosureScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final StiState state = context.watch<StiCubit>().state;
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                behavior: HitTestBehavior.opaque,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Symbols.arrow_back,
                    size: 24,
                    color: SyColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _screenTitle,
                style: SyType.screenTitle.copyWith(fontSize: 26),
              ),
              const SizedBox(height: 8),
              Text(
                _screenSub,
                style: SyType.body.copyWith(fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 16),
              Text(
                '$_youSharedPrefix${state.youLevelLabel}',
                style: SyType.overline(),
              ),
              const SizedBox(height: 8),
              _YouCard(state: state, l10n: l10n),
              const SizedBox(height: 16),
              const _LegalBanner(),
            ],
          ),
        ),
      ),
    );
  }
}

// ── You → partner card (spec 05 §10.2) ─────────────────────────────────────

class _YouCard extends StatelessWidget {
  const _YouCard({required this.state, required this.l10n});

  final StiState state;
  final AppLocalizations l10n;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
    decoration: BoxDecoration(
      color: SyColors.card,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [SyColors.cardShadow],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: SyColors.sage,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Symbols.person,
                size: 22,
                color: Colors.white,
                fill: 1,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    _youCardTitle,
                    style: TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: SyColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _youCardSub,
                    style: SyType.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: SyColors.sageTint2),
        const SizedBox(height: 12),
        ..._body(),
        const SizedBox(height: 12),
        _CelibacyLine(state: state),
        if (state.appointmentBooked) ...[
          const SizedBox(height: 12),
          _BookedNote(date: state.appointmentDate),
        ],
      ],
    ),
  );

  List<Widget> _body() => switch (state.shareLevelDisplay) {
    ShareLevel.full => _fullBody(),
    ShareLevel.date => [
      Text(
        _dateOnlyLine,
        style: SyType.body.copyWith(fontSize: 13, height: 1.5),
      ),
    ],
    ShareLevel.verbal || ShareLevel.none => [
      Text(_verbalLine, style: SyType.body.copyWith(fontSize: 13, height: 1.5)),
    ],
  };

  List<Widget> _fullBody() {
    final String? badge = _provenanceBadge(l10n, state.provenance);
    return [
      if (badge != null) ...[
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: SyColors.sageTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Symbols.verified_user,
                  size: 17,
                  color: SyColors.sageDeep,
                  fill: 1,
                ),
                const SizedBox(width: 8),
                Text(
                  badge,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: SyColors.sageDeep,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
      for (final row in state.panelRows) _PanelRow(row: row, l10n: l10n),
      if (state.panelHasMissing) ...[
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: SyColors.goldTint3,
            borderRadius: BorderRadius.circular(12),
          ),
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 12,
                height: 1.5,
                color: SyColors.goldText,
              ),
              children: [
                TextSpan(
                  text: state.panelMissingText,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: ' ${state.panelMissingAre}$_missingSuffix'),
              ],
            ),
          ),
        ),
      ],
    ];
  }
}

/// Sage provenance badge label for the full-results disclosure (spec 05
/// §9.3.5 / 07 §4.6); null when nothing is verified.
String? _provenanceBadge(
  final AppLocalizations l10n,
  final PanelProvenance provenance,
) => switch (provenance) {
  PanelProvenance.records => l10n.stiProvBadgeRecords,
  PanelProvenance.document => l10n.stiProvBadgeDocument,
  PanelProvenance.mixed => l10n.stiProvBadgeMixed,
  PanelProvenance.none => null,
};

class _PanelRow extends StatelessWidget {
  const _PanelRow({required this.row, required this.l10n});

  final PanelRow row;
  final AppLocalizations l10n;

  @override
  Widget build(final BuildContext context) {
    final PanelEntry? entry = row.entry;
    final String sourceLabel = entry == null
        ? l10n.stiPanelNoResult
        : entry.kind == PanelSourceKind.document
        ? l10n.stiPanelFromUpload
        : '${l10n.stiPanelFromRecordsPrefix}${entry.source}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(
            row.ok ? Symbols.check_circle : Symbols.do_not_disturb_on,
            size: 18,
            fill: 1,
            color: row.ok ? SyColors.sageDeep : SyColors.mutedLight,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.label,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  sourceLabel,
                  style: SyType.caption.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          Text(
            row.ok ? l10n.stiPanelNegative : l10n.stiPanelNotOnFile,
            style: TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: row.ok ? SyColors.sageDeep : SyColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _CelibacyLine extends StatelessWidget {
  const _CelibacyLine({required this.state});

  final StiState state;

  @override
  Widget build(final BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        state.celibacyWarn ? Symbols.error : Symbols.check_circle,
        size: 18,
        fill: 1,
        color: state.celibacyWarn ? SyColors.goldText3 : SyColors.sageDeep,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          state.celibacyLine,
          style: SyType.body.copyWith(fontSize: 12.5, height: 1.4),
        ),
      ),
    ],
  );
}

class _BookedNote extends StatelessWidget {
  const _BookedNote({required this.date});

  final String date;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: SyColors.infoBlueTint,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Symbols.event_available, size: 18, color: SyColors.infoBlue),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 12.5,
                height: 1.45,
                color: SyColors.infoBlueDark,
              ),
              children: [
                const TextSpan(text: _bookedPrefix),
                TextSpan(
                  text: date,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: _bookedSuffix),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _LegalBanner extends StatelessWidget {
  const _LegalBanner();

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    decoration: BoxDecoration(
      color: SyColors.goldTint,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Symbols.balance, size: 20, color: SyColors.goldText),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            _legalBanner,
            style: SyType.body.copyWith(
              fontSize: 12,
              height: 1.55,
              color: SyColors.goldTextMuted,
            ),
          ),
        ),
      ],
    ),
  );
}
