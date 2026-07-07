// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/cubit/sti_state.dart';
import 'package:saferyes/features/sti/health/consumer_health_consent_terms.dart';
import 'package:saferyes/features/sti/screens/sti_appointment_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the guided STI conversation (spec 05 §9 / spec 07 §4.6). The verify /
/// panels / appointment sub-flow is a later slice.
Future<void> showSti(final BuildContext context) {
  final StiCubit cubit = context.read<StiCubit>();
  cubit.open();
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (final _) => const StiScreen()));
}

class StiScreen extends StatelessWidget {
  const StiScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final StiCubit cubit = context.watch<StiCubit>();
    final StiState state = cubit.state;

    void back() {
      switch (state.step) {
        case StiStep.mine:
          cubit.open();
        case StiStep.share:
          cubit.backToMine();
        case StiStep.talk:
          cubit.toShare();
        case StiStep.satisfy:
          cubit.toTalk();
        case StiStep.finish:
          cubit.toSatisfy();
        case StiStep.verify:
          cubit.backToMine();
        case StiStep.intro:
        case StiStep.none:
          cubit.dismiss();
          Navigator.of(context).pop();
      }
    }

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: back,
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
              switch (state.step) {
                StiStep.mine => _Mine(cubit: cubit, state: state),
                StiStep.share => _Share(cubit: cubit, state: state),
                StiStep.talk => _Talk(cubit: cubit),
                StiStep.satisfy => _Satisfy(cubit: cubit, state: state),
                StiStep.finish => _Finish(
                  onComplete: () {
                    cubit.complete();
                    Navigator.of(context).pop();
                  },
                ),
                StiStep.verify => _Verify(cubit: cubit, state: state),
                StiStep.intro || StiStep.none => _Intro(cubit: cubit),
              },
            ],
          ),
        ),
      ),
    );
  }
}

// ── Intro (spec 05 §9.1) ───────────────────────────────────────────────────

class _Intro extends StatelessWidget {
  const _Intro({required this.cubit});

  final StiCubit cubit;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.stiIntroTitle,
          style: SyType.screenTitle.copyWith(fontSize: 26),
        ),
        const SizedBox(height: 10),
        Text(l10n.stiIntroBody, style: SyType.body.copyWith(height: 1.5)),
        const SizedBox(height: 16),
        _Bullet(l10n.stiIntroStep1),
        _Bullet(l10n.stiIntroStep2),
        _Bullet(l10n.stiIntroStep3),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: SyColors.sageTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            l10n.stiIntroPrivacy,
            style: SyType.caption.copyWith(fontSize: 12, height: 1.5),
          ),
        ),
        const SizedBox(height: 22),
        FilledButton(onPressed: cubit.toMine, child: Text(l10n.stiIntroCta)),
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(
            Symbols.check_circle,
            size: 18,
            color: SyColors.sage,
            fill: 1,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: SyType.body.copyWith(fontSize: 13.5, height: 1.45),
          ),
        ),
      ],
    ),
  );
}

// ── Mine (spec 05 §9.2) ────────────────────────────────────────────────────

class _Mine extends StatelessWidget {
  const _Mine({required this.cubit, required this.state});

  final StiCubit cubit;
  final StiState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.stiMineTitle,
          style: SyType.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 16),
        _Label(l10n.stiMineLastPanelLabel),
        const SizedBox(height: 8),
        _ChipWrap(
          children: [
            _Chip(
              label: l10n.stiMineChipRecent,
              selected: state.lastTested == LastTested.recent,
              onTap: () => cubit.lastTestedTap(LastTested.recent),
            ),
            _Chip(
              label: l10n.stiMineChipYear,
              selected: state.lastTested == LastTested.year,
              onTap: () => cubit.lastTestedTap(LastTested.year),
            ),
            _Chip(
              label: l10n.stiMineChipLonger,
              selected: state.lastTested == LastTested.longer,
              onTap: () => cubit.lastTestedTap(LastTested.longer),
            ),
            _Chip(
              label: l10n.stiMineChipNever,
              selected: state.lastTested == LastTested.never,
              onTap: () => cubit.lastTestedTap(LastTested.never),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _Label(l10n.stiMineSinceLabel),
        const SizedBox(height: 8),
        _ChipWrap(
          children: [
            _Chip(
              label: l10n.stiMineChipCelibate,
              selected: state.celibacy == Celibacy.yes,
              onTap: () => cubit.celibacyTap(Celibacy.yes),
            ),
            _Chip(
              label: l10n.stiMineChipPartners,
              selected: state.celibacy == Celibacy.no,
              onTap: () => cubit.celibacyTap(Celibacy.no),
            ),
          ],
        ),
        if (state.celibacyWarn) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SyColors.goldTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              l10n.stiMineCelNoWarning,
              style: SyType.body.copyWith(
                fontSize: 13,
                color: SyColors.goldText,
                height: 1.5,
              ),
            ),
          ),
        ],
        const SizedBox(height: 18),
        GestureDetector(
          onTap: cubit.openVerify,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SyColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SyColors.divider, width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(
                  Symbols.clinical_notes,
                  size: 20,
                  color: SyColors.sage,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.stiMineVerifyTitle,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: SyColors.ink,
                    ),
                  ),
                ),
                const Icon(
                  Symbols.chevron_right,
                  size: 20,
                  color: SyColors.muted,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        _TestingHelp(state: state),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: state.mineReady ? cubit.mineNext : null,
          child: Text(l10n.stiMineContinue),
        ),
      ],
    );
  }
}

/// "Testing help" affordance on the private-status step (spec 05 §9.2): a
/// tappable row into the testing-appointment flow, or — once a test is booked —
/// a chip summarising it. Both open [showStiAppointment] (the spec's
/// `panelOpenFn`).
class _TestingHelp extends StatelessWidget {
  const _TestingHelp({required this.state});

  final StiState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.stiMineTestingNote,
          style: SyType.caption.copyWith(fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => showStiAppointment(context),
          behavior: HitTestBehavior.opaque,
          child: state.appointmentBooked
              ? _bookedChip(l10n)
              : _optionsRow(l10n),
        ),
        // Your partner told you they booked a test (received over couple-sync).
        if (state.partnerAppointment != null) ...[
          const SizedBox(height: 10),
          _partnerBookedChip(state.partnerAppointment!),
        ],
      ],
    );
  }

  Widget _partnerBookedChip(final Appointment appointment) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: SyColors.sageTint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(
          Symbols.favorite,
          size: 20,
          color: SyColors.sageDeep,
          fill: 1,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your partner booked a test · ${appointment.date}',
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: SyColors.ink,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                appointment.place,
                style: SyType.caption.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _optionsRow(final AppLocalizations l10n) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: SyColors.sageTint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(Symbols.travel_explore, size: 20, color: SyColors.sage),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            l10n.stiMineSeeTestingOptions,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SyColors.sage,
            ),
          ),
        ),
        const Icon(Symbols.chevron_right, size: 19, color: SyColors.sage),
      ],
    ),
  );

  Widget _bookedChip(final AppLocalizations l10n) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: SyColors.infoBlueTint,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        const Icon(
          Symbols.event_available,
          size: 20,
          color: SyColors.infoBlue,
          fill: 1,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.stiApptBookedTitle} · ${state.appointmentDate}',
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: SyColors.ink,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                state.appointmentStatusLine,
                style: SyType.caption.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ),
        const Icon(Symbols.chevron_right, size: 19, color: SyColors.infoBlue),
      ],
    ),
  );
}

// ── Verify (spec 05 §9.3) ──────────────────────────────────────────────────

class _Verify extends StatelessWidget {
  const _Verify({required this.cubit, required this.state});

  final StiCubit cubit;
  final StiState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.stiVerifyTitle,
          style: SyType.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 16),
        ...switch (state.homeVerifyStage) {
          HomeVerifyStage.idle => _idle(l10n),
          HomeVerifyStage.connect => _connect(l10n),
          HomeVerifyStage.upload => _upload(l10n),
          HomeVerifyStage.parsing => _parsing(l10n),
          HomeVerifyStage.panel => _panel(l10n),
        },
      ],
    );
  }

  List<Widget> _idle(final AppLocalizations l10n) => [
    FilledButton(
      onPressed: cubit.connectHealthRecords,
      child: Text('${l10n.stiVerifySearchCta}${cubit.healthAppName}'),
    ),
    const SizedBox(height: 14),
    GestureDetector(
      onTap: cubit.uploadOpen,
      behavior: HitTestBehavior.opaque,
      child: Text(
        l10n.stiVerifyUploadLink,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: SyColors.sage,
        ),
      ),
    ),
  ];

  List<Widget> _connect(final AppLocalizations l10n) {
    // MHMDA: reading records requires a separate, explicit opt-in consent step.
    if (cubit.state.needsHealthConsent) {
      return _healthConsent(l10n);
    }
    return [
      Text(
        defaultTargetPlatform == TargetPlatform.iOS
            ? l10n.stiConnectProviderIos
            : l10n.stiConnectProviderAndroid,
        style: SyType.body.copyWith(height: 1.5),
      ),
      const SizedBox(height: 18),
      FilledButton(
        onPressed: cubit.connectHealthRecords,
        child: Text(l10n.stiVerifyConnectCta),
      ),
    ];
  }

  // The consumer-health-data COLLECT consent step (Washington My Health My Data
  // Act — a separate, specific, informed, opt-in affirmative act, NOT bundled
  // into the Terms). See COMPLIANCE.md.
  // TODO(legal): this copy is a placeholder — counsel must provide/approve the
  // exact wording (naming the categories, purposes, sources, and recipients).
  List<Widget> _healthConsent(final AppLocalizations l10n) => [
    Text(
      'Read your STI test results from ${cubit.healthAppName}?',
      style: SyType.body.copyWith(height: 1.5, fontWeight: FontWeight.w600),
    ),
    const SizedBox(height: 10),
    // The exact categories + disclosure hashed into the consent version, so
    // what the consumer sees is what's recorded (ConsumerHealthConsentTerms).
    Text(
      ConsumerHealthConsentTerms.categories.join(' · '),
      style: SyType.caption.copyWith(fontWeight: FontWeight.w600),
    ),
    const SizedBox(height: 8),
    Text(
      ConsumerHealthConsentTerms.disclosure,
      style: SyType.body.copyWith(height: 1.5),
    ),
    const SizedBox(height: 18),
    FilledButton(
      onPressed: cubit.grantHealthCollectConsent,
      child: const Text('I consent — read my results'),
    ),
    const SizedBox(height: 12),
    GestureDetector(
      onTap: cubit.backToMine,
      behavior: HitTestBehavior.opaque,
      child: const Text(
        'Not now',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: SyColors.sage,
        ),
      ),
    ),
  ];

  List<Widget> _upload(final AppLocalizations l10n) => [
    _PickCard(
      icon: Symbols.picture_as_pdf,
      title: l10n.stiVerifyPickPdfTitle,
      sub: l10n.stiVerifyPickPdfSub,
      onTap: () => cubit.chooseUpload(UploadSource.files),
    ),
    const SizedBox(height: 10),
    _PickCard(
      icon: Symbols.photo_camera,
      title: l10n.stiVerifyPickPhotoTitle,
      sub: l10n.stiVerifyPickPhotoSub,
      onTap: () => cubit.chooseUpload(UploadSource.photos),
    ),
  ];

  List<Widget> _parsing(final AppLocalizations l10n) => [
    const SizedBox(height: 24),
    const Center(child: CircularProgressIndicator(color: SyColors.sage)),
    const SizedBox(height: 18),
    Text(
      l10n.stiVerifyParsingTitle,
      textAlign: TextAlign.center,
      style: SyType.heading.copyWith(fontSize: 17),
    ),
  ];

  List<Widget> _panel(final AppLocalizations l10n) {
    final String? badge = _provenanceBadge(l10n, state.provenance);
    return [
      Text(
        state.panelHasMissing ? l10n.stiVerTitleGaps : l10n.stiVerTitleClean,
        style: SyType.heading.copyWith(fontSize: 18),
      ),
      const SizedBox(height: 6),
      Text(
        state.verifiedSummary,
        style: SyType.caption.copyWith(fontSize: 12.5),
      ),
      if (badge != null) ...[
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: SyColors.sageTint,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: SyColors.sageDeep,
              ),
            ),
          ),
        ),
      ],
      const SizedBox(height: 14),
      for (final row in state.panelRows) _PanelRowTile(row: row),
      const SizedBox(height: 18),
      FilledButton(
        onPressed: cubit.backToMine,
        child: Text(l10n.stiVerifyUsePanelCta),
      ),
    ];
  }
}

/// Sage provenance badge shown above a verified panel; null when nothing is
/// verified (spec 05 §9.3.5 / 07 §4.6).
String? _provenanceBadge(
  final AppLocalizations l10n,
  final PanelProvenance provenance,
) => switch (provenance) {
  PanelProvenance.records => l10n.stiProvBadgeRecords,
  PanelProvenance.document => l10n.stiProvBadgeDocument,
  PanelProvenance.mixed => l10n.stiProvBadgeMixed,
  PanelProvenance.none => null,
};

class _PickCard extends StatelessWidget {
  const _PickCard({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SyColors.divider, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22, color: SyColors.sage),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: SyColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(sub, style: SyType.caption.copyWith(height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _PanelRowTile extends StatelessWidget {
  const _PanelRowTile({required this.row});

  final PanelRow row;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String statusShort = row.ok
        ? l10n.stiPanelNegative
        : l10n.stiPanelNotOnFile;
    final PanelEntry? entry = row.entry;
    final String sourceLabel = entry == null
        ? l10n.stiPanelNoResult
        : entry.kind == PanelSourceKind.document
        ? l10n.stiPanelFromUpload
        : '${l10n.stiPanelFromRecordsPrefix}${entry.source}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: SyColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: SyColors.divider),
        ),
        child: Row(
          children: [
            Icon(
              row.ok ? Symbols.check_circle : Symbols.do_not_disturb_on,
              size: 20,
              fill: 1,
              color: row.ok ? SyColors.sage : SyColors.mutedLight,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.label,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: SyColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sourceLabel,
                    style: SyType.caption.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
            Text(
              statusShort,
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: row.ok ? SyColors.sageDeep : SyColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Share (spec 05 §9.4) ───────────────────────────────────────────────────

class _Share extends StatelessWidget {
  const _Share({required this.cubit, required this.state});

  final StiCubit cubit;
  final StiState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.stiShareTitle,
          style: SyType.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 8),
        Text(l10n.stiShareSub, style: SyType.body.copyWith(height: 1.5)),
        const SizedBox(height: 16),
        _ShareOption(
          title: l10n.stiShareFullTitle,
          sub: l10n.stiShareFullSub,
          selected: state.shareLevel == ShareLevel.full,
          onTap: () => cubit.shareLevelTap(ShareLevel.full),
        ),
        const SizedBox(height: 10),
        _ShareOption(
          title: l10n.stiShareDateTitle,
          sub: l10n.stiShareDateSub,
          selected: state.shareLevel == ShareLevel.date,
          onTap: () => cubit.shareLevelTap(ShareLevel.date),
        ),
        const SizedBox(height: 10),
        _ShareOption(
          title: l10n.stiShareVerbalTitle,
          sub: l10n.stiShareVerbalSub,
          selected: state.shareLevel == ShareLevel.verbal,
          onTap: () => cubit.shareLevelTap(ShareLevel.verbal),
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: state.shareReady ? cubit.shareNext : null,
          child: Text(l10n.stiMineContinue),
        ),
      ],
    );
  }
}

class _ShareOption extends StatelessWidget {
  const _ShareOption({
    required this.title,
    required this.sub,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? SyColors.sage : SyColors.divider,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: SyColors.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(sub, style: SyType.caption.copyWith(height: 1.4)),
        ],
      ),
    ),
  );
}

// ── Talk (spec 05 §9.5) ────────────────────────────────────────────────────

class _Talk extends StatelessWidget {
  const _Talk({required this.cubit});

  final StiCubit cubit;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.stiTalkTitle,
          style: SyType.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 8),
        Text(l10n.stiTalkSub, style: SyType.body.copyWith(height: 1.5)),
        const SizedBox(height: 16),
        for (final prompt in [
          l10n.stiTalkPrompt1,
          l10n.stiTalkPrompt2,
          l10n.stiTalkPrompt3,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: SyColors.card,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [SyColors.cardShadow],
              ),
              child: Text(
                prompt,
                style: const TextStyle(
                  fontFamily: SyType.serif,
                  fontSize: 16,
                  color: SyColors.ink,
                  height: 1.4,
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        FilledButton(onPressed: cubit.toSatisfy, child: Text(l10n.stiTalkCta)),
      ],
    );
  }
}

// ── Satisfy (spec 05 §9.6) ─────────────────────────────────────────────────

class _Satisfy extends StatelessWidget {
  const _Satisfy({required this.cubit, required this.state});

  final StiCubit cubit;
  final StiState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.stiSatisfyTitle,
          style: SyType.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 8),
        Text(l10n.stiSatisfySub, style: SyType.body.copyWith(height: 1.5)),
        const SizedBox(height: 16),
        const _Label('You'),
        const SizedBox(height: 8),
        _ChipWrap(
          children: [
            _Chip(
              label: l10n.stiSatisfyYouChipYes,
              selected: state.satYou == SatAnswer.yes,
              onTap: () => cubit.satYouTap(SatAnswer.yes),
            ),
            _Chip(
              label: l10n.stiSatisfyYouChipMore,
              selected: state.satYou == SatAnswer.more,
              onTap: () => cubit.satYouTap(SatAnswer.more),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _Label(partnerDisplayNameOf(context)),
        const SizedBox(height: 8),
        _ChipWrap(
          children: [
            _Chip(
              label: l10n.stiSatisfyPartnerChipYes,
              selected: state.satPartner == SatAnswer.yes,
              onTap: () => cubit.satPartnerTap(SatAnswer.yes),
            ),
            _Chip(
              label: l10n.stiSatisfyPartnerChipMore,
              selected: state.satPartner == SatAnswer.more,
              onTap: () => cubit.satPartnerTap(SatAnswer.more),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (state.satNeedsMore)
          Text(
            _satMoreSentence(l10n, state),
            style: SyType.body.copyWith(color: SyColors.goldText, height: 1.4),
          )
        else if (!state.satBothYes)
          Text(
            l10n.stiSatisfyWaiting,
            style: SyType.caption.copyWith(fontSize: 12.5),
          ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: state.satBothYes ? cubit.satSeal : null,
          child: Text(l10n.stiSatisfyCta),
        ),
      ],
    );
  }
}

/// "You/You both/Your partner want(s) more testing first." (spec 05 §9.6).
String _satMoreSentence(final AppLocalizations l10n, final StiState state) {
  final String who = state.satMoreBoth
      ? l10n.stiSatMoreWhoBoth
      : state.satMoreIncludesYou
      ? l10n.stiSatMoreWhoYou
      : l10n.stiSatMoreWhoPartner;
  final String verb = state.satMoreIncludesYou
      ? l10n.stiSatMoreVerbWant
      : l10n.stiSatMoreVerbWants;
  return '$who $verb more testing first.';
}

// ── Finish (spec 05 §9.7) ──────────────────────────────────────────────────

class _Finish extends StatelessWidget {
  const _Finish({required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: SyColors.sageTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Symbols.verified_user,
              size: 36,
              color: SyColors.sageDeep,
              fill: 1,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.stiFinishTitle,
          textAlign: TextAlign.center,
          style: SyType.screenTitle.copyWith(fontSize: 23),
        ),
        const SizedBox(height: 10),
        Text(l10n.stiFinishBody, style: SyType.body.copyWith(height: 1.5)),
        const SizedBox(height: 12),
        Text(
          l10n.stiFinishDisclaimer,
          style: SyType.caption.copyWith(fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 22),
        FilledButton(onPressed: onComplete, child: Text(l10n.stiFinishCta)),
      ],
    );
  }
}

// ── Shared ─────────────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(final BuildContext context) =>
      Text(text, style: SyType.overline(size: 12.5));
}

class _ChipWrap extends StatelessWidget {
  const _ChipWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(final BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 8, children: children);
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: selected ? SyColors.sage : SyColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? SyColors.sage : SyColors.divider,
          width: 1.5,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : SyColors.ink,
        ),
      ),
    ),
  );
}
