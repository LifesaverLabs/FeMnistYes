// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/morning_after/cubit/morning_after_copy.dart';
import 'package:saferyes/features/morning_after/cubit/morning_after_cubit.dart';
import 'package:saferyes/features/morning_after/cubit/morning_after_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the morning-after check-in (spec 02 §6).
Future<void> showMorningAfter(final BuildContext context) {
  final MorningAfterCubit cubit = context.read<MorningAfterCubit>();
  cubit.open();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (final _) => const MorningAfterScreen()),
  );
}

/// Morning-after check-in: form → done, or → support hub when a boundary is
/// flagged (spec 02 §6, spec 07 §4.12).
class MorningAfterScreen extends StatelessWidget {
  const MorningAfterScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final MorningAfterCubit cubit = context.watch<MorningAfterCubit>();
    final MorningAfterState state = cubit.state;
    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: switch (state.view) {
            MorningAfterView.form => _Form(cubit: cubit, state: state),
            MorningAfterView.done => _Done(
              cubit: cubit,
              state: state,
              onClose: () => _close(context, cubit),
            ),
            MorningAfterView.support =>
              state.support != MorningAfterSupport.none
                  ? _SupportDetail(cubit: cubit, state: state)
                  : _Support(
                      cubit: cubit,
                      state: state,
                      onClose: () => _close(context, cubit),
                    ),
          },
        ),
      ),
    );
  }

  void _close(final BuildContext context, final MorningAfterCubit cubit) {
    cubit.done();
    Navigator.of(context).pop();
  }
}

// ── Form (spec 02 §6.1) ────────────────────────────────────────────────────

class _Form extends StatelessWidget {
  const _Form({required this.cubit, required this.state});

  final MorningAfterCubit cubit;
  final MorningAfterState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.formTitle, style: SyType.screenTitle.copyWith(fontSize: 26)),
        const SizedBox(height: 20),
        _Label(l10n.question1Label),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Chip(
              label: l10n.chipWonderful,
              selected: state.rate == MorningAfterRating.wonderful,
              onTap: () => cubit.rateTap(MorningAfterRating.wonderful),
            ),
            _Chip(
              label: l10n.chipGood,
              selected: state.rate == MorningAfterRating.good,
              onTap: () => cubit.rateTap(MorningAfterRating.good),
            ),
            _Chip(
              label: l10n.chipNotRight,
              selected: state.rate == MorningAfterRating.notRight,
              onTap: () => cubit.rateTap(MorningAfterRating.notRight),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _Label(l10n.question2Label),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Chip(
              label: l10n.chipNone,
              selected: state.pressure == MorningAfterPressure.none,
              onTap: () => cubit.pressureTap(MorningAfterPressure.none),
            ),
            _Chip(
              label: l10n.chipSome,
              selected: state.pressure == MorningAfterPressure.some,
              onTap: () => cubit.pressureTap(MorningAfterPressure.some),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          l10n.formNote,
          style: SyType.caption.copyWith(fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: state.submitEnabled ? cubit.submit : null,
          child: Text(l10n.formCta),
        ),
      ],
    );
  }
}

// ── Done (spec 07 §4.12) ───────────────────────────────────────────────────

class _Done extends StatelessWidget {
  const _Done({
    required this.cubit,
    required this.state,
    required this.onClose,
  });

  final MorningAfterCubit cubit;
  final MorningAfterState state;
  final VoidCallback onClose;

  Color get _gradeColor => switch (state.gradeTone) {
    MorningAfterGradeTone.best => SyColors.sageDeep,
    MorningAfterGradeTone.good => SyColors.sage,
    MorningAfterGradeTone.caution => SyColors.goldText3,
  };

  /// Done-screen title (was `state.doneTitle`); resolved here from the rating.
  String _doneTitle(final AppLocalizations l10n) =>
      state.rate == MorningAfterRating.notRight
      ? l10n.doneTitleHonest
      : l10n.doneTitleClear;

  /// Done-screen sub copy (was `state.doneSub`); resolved here from the rating.
  String _doneSub(final AppLocalizations l10n) => switch (state.rate) {
    MorningAfterRating.notRight => l10n.doneSubNotRight,
    MorningAfterRating.good => l10n.doneSubGood,
    MorningAfterRating.wonderful ||
    MorningAfterRating.unanswered => l10n.doneSubDefault,
  };

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: Text(
            state.grade,
            style: TextStyle(
              fontFamily: SyType.serif,
              fontSize: 52,
              color: _gradeColor,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _doneTitle(l10n),
          textAlign: TextAlign.center,
          style: SyType.screenTitle.copyWith(fontSize: 23),
        ),
        const SizedBox(height: 10),
        Text(
          _doneSub(l10n),
          textAlign: TextAlign.center,
          style: SyType.body.copyWith(height: 1.5),
        ),
        const SizedBox(height: 18),
        GestureDetector(
          onTap: cubit.toggleOverride,
          behavior: HitTestBehavior.opaque,
          child: Text(
            state.overrideLogged ? l10n.overrideLogged : l10n.overrideLink,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: SyColors.sage,
            ),
          ),
        ),
        if (state.overrideOpen) ...[
          const SizedBox(height: 12),
          _Label(l10n.overrideLabel),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final g in overrideGradeOptions)
                _Chip(
                  label: g,
                  selected: state.overrideGrade == g,
                  onTap: () => cubit.overrideSelect(g),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        FilledButton(onPressed: onClose, child: Text(l10n.doneCta)),
      ],
    );
  }
}

// ── Support hub (spec 02 §6.3) ─────────────────────────────────────────────

class _Support extends StatelessWidget {
  const _Support({
    required this.cubit,
    required this.state,
    required this.onClose,
  });

  final MorningAfterCubit cubit;
  final MorningAfterState state;
  final VoidCallback onClose;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Text(
          l10n.supportTitle,
          style: SyType.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 10),
        Text(l10n.supportBody, style: SyType.body.copyWith(height: 1.5)),
        const SizedBox(height: 18),
        _SupportRow(
          icon: Symbols.forum,
          title: l10n.supportCounselorTitle,
          sub: l10n.supportCounselorSub,
          onTap: () => cubit.supportGo(MorningAfterSupport.counselor),
        ),
        const SizedBox(height: 10),
        _SupportRow(
          icon: Symbols.local_police,
          title: l10n.supportPoliceTitle,
          sub: l10n.supportPoliceSub,
          onTap: () => cubit.supportGo(MorningAfterSupport.police),
        ),
        const SizedBox(height: 10),
        _SupportRow(
          icon: Symbols.groups,
          title: l10n.supportSurvivorTitle,
          sub: l10n.supportSurvivorSub,
          onTap: () => cubit.supportGo(MorningAfterSupport.survivor),
        ),
        const SizedBox(height: 14),
        _RecordCard(saved: state.recordSaved, onSeal: cubit.recordSave),
        const SizedBox(height: 20),
        TextButton(
          onPressed: onClose,
          child: Text(
            l10n.supportDoneCta,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: SyColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

class _SupportRow extends StatelessWidget {
  const _SupportRow({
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
        boxShadow: const [SyColors.cardShadow],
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
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: SyColors.ink,
                  ),
                ),
                Text(sub, style: SyType.caption.copyWith(height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.saved, required this.onSeal});

  final bool saved;
  final VoidCallback onSeal;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SyColors.sageTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            saved ? l10n.recordSavedTitle : l10n.recordUnsavedTitle,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: SyColors.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            saved ? l10n.recordSavedSub : l10n.recordUnsavedSub,
            style: SyType.caption.copyWith(height: 1.4),
          ),
          if (!saved) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: onSeal, child: Text(l10n.recordSealCta)),
          ],
        ],
      ),
    );
  }
}

// ── Support detail (spec 02 §6.5–§6.6) ─────────────────────────────────────

class _SupportDetail extends StatelessWidget {
  const _SupportDetail({required this.cubit, required this.state});

  final MorningAfterCubit cubit;
  final MorningAfterState state;

  String _title(final AppLocalizations l10n) => switch (state.support) {
    MorningAfterSupport.counselor => l10n.supportCounselorTitle,
    MorningAfterSupport.police => l10n.supportPoliceTitle,
    MorningAfterSupport.survivor => l10n.supportSurvivorTitle,
    MorningAfterSupport.record =>
      state.recordSaved ? l10n.recordSavedTitle : l10n.recordUnsavedTitle,
    MorningAfterSupport.none => '',
  };

  String _body(final AppLocalizations l10n) => switch (state.support) {
    MorningAfterSupport.counselor => l10n.supportCounselorSub,
    MorningAfterSupport.police => l10n.policeBody,
    MorningAfterSupport.survivor => l10n.survivorBody,
    MorningAfterSupport.record =>
      state.recordSaved ? l10n.recordSavedSub : l10n.recordUnsavedSub,
    MorningAfterSupport.none => '',
  };

  Future<void> _openCallisto() async {
    try {
      await launchUrl(
        Uri.parse(callistoUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // Opening the browser is best-effort; failure is non-critical.
    }
  }

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        _BackLink(onTap: cubit.supportBack),
        const SizedBox(height: 14),
        Text(_title(l10n), style: SyType.screenTitle.copyWith(fontSize: 24)),
        const SizedBox(height: 10),
        Text(_body(l10n), style: SyType.body.copyWith(height: 1.5)),
        ..._detail(l10n),
      ],
    );
  }

  List<Widget> _detail(final AppLocalizations l10n) => switch (state.support) {
    MorningAfterSupport.police => _police(l10n),
    MorningAfterSupport.survivor => _survivor(l10n),
    MorningAfterSupport.record => _record(l10n),
    MorningAfterSupport.counselor ||
    MorningAfterSupport.none => const <Widget>[],
  };

  List<Widget> _police(final AppLocalizations l10n) => [
    const SizedBox(height: 18),
    FilledButton(
      onPressed: cubit.policeRequest,
      child: Text(l10n.policePrecomposeCta),
    ),
    if (state.policeRequested) ...[
      const SizedBox(height: 16),
      _DraftCard(header: l10n.policeDraftHeader, body: l10n.policeDraftBody),
      const SizedBox(height: 14),
      FilledButton(onPressed: () {}, child: Text(l10n.policeSendCta)),
    ],
  ];

  List<Widget> _survivor(final AppLocalizations l10n) => [
    const SizedBox(height: 18),
    if (state.survivorRequested)
      _CalloutCard(
        icon: Symbols.verified_user,
        title: l10n.survivorAddedTitle,
        body: l10n.survivorAddedBody,
      )
    else
      FilledButton(
        onPressed: cubit.survivorOptIn,
        child: Text(l10n.survivorOptInCta),
      ),
    const SizedBox(height: 14),
    GestureDetector(
      onTap: _openCallisto,
      behavior: HitTestBehavior.opaque,
      child: const Text(
        'Learn more at Project Callisto',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: SyColors.sage,
        ),
      ),
    ),
  ];

  List<Widget> _record(final AppLocalizations l10n) => [
    const SizedBox(height: 18),
    if (!state.recordSaved)
      FilledButton(
        onPressed: cubit.recordSave,
        child: Text(l10n.recordSealCta),
      ),
  ];
}

class _BackLink extends StatelessWidget {
  const _BackLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Symbols.arrow_back, size: 18, color: SyColors.muted),
        SizedBox(width: 6),
        Text(
          'Back to support',
          style: TextStyle(
            fontFamily: SyType.sans,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: SyColors.muted,
          ),
        ),
      ],
    ),
  );
}

class _DraftCard extends StatelessWidget {
  const _DraftCard({required this.header, required this.body});

  final String header;
  final String body;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: SyColors.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: SyColors.redDisabled, width: 1.5),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Symbols.sms, size: 20, color: SyColors.red),
            const SizedBox(width: 8),
            Text(
              header,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: SyColors.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: SyColors.goldTint3,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(body, style: SyType.caption.copyWith(height: 1.55)),
        ),
      ],
    ),
  );
}

class _CalloutCard extends StatelessWidget {
  const _CalloutCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: SyColors.goldTint3,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21, color: SyColors.gold),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: SyColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(body, style: SyType.caption.copyWith(height: 1.5)),
            ],
          ),
        ),
      ],
    ),
  );
}

// ── Shared ─────────────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(final BuildContext context) =>
      Text(text, style: SyType.overline(size: 12.5));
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
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : SyColors.ink,
        ),
      ),
    ),
  );
}
