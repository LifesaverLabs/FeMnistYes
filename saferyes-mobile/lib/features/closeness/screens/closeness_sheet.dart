// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/closeness/cubit/closeness_copy.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Opens the closeness-dial sheet (spec 02 §5 / spec 07 §4.16).
Future<void> showClosenessSheet(final BuildContext context) {
  final ClosenessCubit cubit = context.read<ClosenessCubit>();
  cubit.open();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: SyColors.sheetCanvas,
    builder: (final _) =>
        BlocProvider.value(value: cubit, child: const _ClosenessSheet()),
  ).whenComplete(cubit.dismiss);
}

class _ClosenessSheet extends StatefulWidget {
  const _ClosenessSheet();

  @override
  State<_ClosenessSheet> createState() => _ClosenessSheetState();
}

class _ClosenessSheetState extends State<_ClosenessSheet> {
  late final TextEditingController _note = TextEditingController(
    text: context.read<ClosenessCubit>().state.note,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final ClosenessCubit cubit = context.watch<ClosenessCubit>();
    final ClosenessState state = cubit.state;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(ClosenessWant, String)> wants = [
      (ClosenessWant.more, l10n.closenessChipMore),
      (ClosenessWant.same, l10n.closenessChipSame),
      (ClosenessWant.less, l10n.closenessChipLess),
    ];
    final List<String> cues = [
      l10n.closenessCue1,
      l10n.closenessCue2,
      l10n.closenessCue3,
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          22,
          12,
          22,
          24 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD4D9CE),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (state.hasPartnerSignal) ...[
              _PartnerSignalCard(state: state, cueLabels: cues),
              const SizedBox(height: 16),
            ],
            Text(
              l10n.closenessSheetTitle,
              style: SyType.screenTitle.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (want, label) in wants)
                  _Chip(
                    label: label,
                    selected: state.want == want,
                    onTap: () => cubit.wantTap(want),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            _Label(l10n.closenessCuesLabel),
            const SizedBox(height: 8),
            for (int i = 0; i < cues.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _CueRow(
                  label: cues[i],
                  selected: state.cues.contains(i + 1),
                  onTap: () => cubit.toggleCue(i + 1),
                ),
              ),
            const SizedBox(height: 12),
            _Label(l10n.closenessZonesLabel),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final day in closenessDayKeys)
                  _Chip(
                    label: day,
                    selected: state.zones.contains(day),
                    onTap: () => cubit.toggleDay(day),
                    compact: true,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.closenessZonesFootnote,
              style: SyType.caption.copyWith(fontSize: 11, height: 1.4),
            ),
            const SizedBox(height: 14),
            _Label(l10n.closenessNoteLabel),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              onChanged: cubit.noteChanged,
              decoration: InputDecoration(
                hintText: l10n.closenessNotePlaceholder,
                filled: true,
                fillColor: SyColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: SyColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: SyColors.divider),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _TalkToggle(on: state.talk, onTap: cubit.talkToggle),
            const SizedBox(height: 12),
            Text(
              l10n.closenessFooterNote,
              style: SyType.caption.copyWith(fontSize: 11.5, height: 1.45),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: state.sendEnabled
                  ? () {
                      cubit.send();
                      Navigator.of(context).pop();
                    }
                  : null,
              child: Text(l10n.closenessSendCta),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.closenessCancel,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: SyColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small warm card showing the PARTNER's shared closeness signal — their
/// want and any cues (plus green days) — delivered over couple-sync. A signal,
/// never a demand; it's simply here, warmly, when one has arrived.
class _PartnerSignalCard extends StatelessWidget {
  const _PartnerSignalCard({required this.state, required this.cueLabels});

  final ClosenessState state;

  /// The localized 1–3 cue vocabulary (shared with the pick list below).
  final List<String> cueLabels;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = switch (state.partnerWant) {
      ClosenessWant.more => l10n.closenessPartnerTitleMore,
      ClosenessWant.less => l10n.closenessPartnerTitleLess,
      _ => l10n.closenessPartnerTitleSame,
    };
    final List<String> partnerCues = [
      for (final index in state.partnerCues ?? const <int>[])
        if (index >= 1 && index <= cueLabels.length) cueLabels[index - 1],
    ];
    final List<String> partnerDays = state.orderedPartnerDays;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: SyColors.sageTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SyColors.sage, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.closenessPartnerCardLabel, style: SyType.overline()),
          const SizedBox(height: 6),
          Text(
            title,
            style: SyType.body.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          for (final cue in partnerCues) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.favorite, size: 14, color: SyColors.sage),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    cue,
                    style: SyType.body.copyWith(fontSize: 12.5, height: 1.35),
                  ),
                ),
              ],
            ),
          ],
          if (partnerDays.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l10n.closenessPartnerDays(partnerDays.join(' · ')),
              style: SyType.caption.copyWith(fontSize: 11.5, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(final BuildContext context) =>
      Text(text, style: SyType.overline());
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 8 : 11,
      ),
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

class _CueRow extends StatelessWidget {
  const _CueRow({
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: selected ? SyColors.sageTint : SyColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? SyColors.sage : SyColors.divider,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            selected ? Icons.check_box : Icons.check_box_outline_blank,
            size: 20,
            color: selected ? SyColors.sage : SyColors.mutedLight2,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: SyType.body.copyWith(fontSize: 13)),
          ),
        ],
      ),
    ),
  );
}

class _TalkToggle extends StatelessWidget {
  const _TalkToggle({required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Row(
      children: [
        Icon(
          on ? Icons.check_box : Icons.check_box_outline_blank,
          size: 22,
          color: on ? SyColors.sage : SyColors.mutedLight2,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            AppLocalizations.of(context).closenessTalkToggle,
            style: SyType.body.copyWith(fontSize: 13),
          ),
        ),
      ],
    ),
  );
}
