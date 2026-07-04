// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_state.dart';
import 'package:saferyes/l10n/app_localizations.dart';

// Field chrome that has no AppLocalizations entry yet (the ARB is out of scope
// for this slice); these transitional literals get swept into the ARB later,
// like the retired feature `*_copy.dart` files.
const String _clinicFieldLabel = 'CLINIC OR PROVIDER';
const String _clinicHint = 'e.g. City Health Clinic';
const String _dateFieldLabel = 'DATE';
const String _datePlaceholder = 'Choose a date';
const String _cancelLabel = 'Cancel';
const String _screenTitle = 'Log a testing appointment';
const String _screenSub =
    "Book a panel, then let your partner know it's on the way — the STI "
    'topic stays open until your results are in.';

/// Opens the testing-appointment / reminder flow (spec 05 §4.3). Reads the
/// ambient [StiCubit] and renders one of three mutually-exclusive states:
/// entry card → form → booked confirmation.
Future<void> showStiAppointment(final BuildContext context) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (final _) => const StiAppointmentScreen(),
      ),
    );

class StiAppointmentScreen extends StatelessWidget {
  const StiAppointmentScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final StiCubit cubit = context.watch<StiCubit>();
    final StiState state = cubit.state;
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
                style: SyType.screenTitle.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 8),
              Text(_screenSub, style: SyType.body.copyWith(height: 1.5)),
              const SizedBox(height: 18),
              if (state.appointmentBooked)
                _Booked(cubit: cubit, state: state, l10n: l10n)
              else if (state.appointmentEditing)
                _Form(cubit: cubit, l10n: l10n)
              else
                _Entry(cubit: cubit, l10n: l10n),
            ],
          ),
        ),
      ),
    );
  }
}

// ── State A — entry card (spec 05 §4.3 A) ──────────────────────────────────

class _Entry extends StatelessWidget {
  const _Entry({required this.cubit, required this.l10n});

  final StiCubit cubit;
  final AppLocalizations l10n;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: cubit.appointmentStartEdit,
    behavior: HitTestBehavior.opaque,
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SyColors.divider, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(Symbols.edit_calendar, size: 22, color: SyColors.sage),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.stiApptEntryTitle,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: SyColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.stiApptEntrySub,
                  style: SyType.caption.copyWith(fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Symbols.chevron_right,
            size: 20,
            color: SyColors.mutedLight,
          ),
        ],
      ),
    ),
  );
}

// ── State B — form card (spec 05 §4.3 B) ───────────────────────────────────

class _Form extends StatefulWidget {
  const _Form({required this.cubit, required this.l10n});

  final StiCubit cubit;
  final AppLocalizations l10n;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final TextEditingController _place = TextEditingController();
  DateTime? _date;

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = widget.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
      decoration: BoxDecoration(
        color: SyColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SyColors.divider, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.stiApptFormTitle,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: SyColors.ink,
            ),
          ),
          const SizedBox(height: 13),
          Text(_clinicFieldLabel, style: SyType.overline(size: 11)),
          const SizedBox(height: 5),
          TextField(
            controller: _place,
            decoration: InputDecoration(
              hintText: _clinicHint,
              filled: true,
              fillColor: SyColors.card,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: SyColors.divider,
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: SyColors.divider,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(color: SyColors.sage, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 13),
          Text(_dateFieldLabel, style: SyType.overline(size: 11)),
          const SizedBox(height: 5),
          GestureDetector(
            onTap: _pickDate,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: SyColors.divider, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(
                    Symbols.calendar_today,
                    size: 18,
                    color: SyColors.sage,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _date == null
                        ? _datePlaceholder
                        : StiCubit.formatAppointmentDate(_date!),
                    style: TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 14,
                      color: _date == null ? SyColors.muted : SyColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: widget.cubit.appointmentCancelEdit,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: SyColors.sageTint2,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      _cancelLabel,
                      style: TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: SyColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () => widget.cubit.appointmentSave(
                    place: _place.text,
                    date: _date,
                  ),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: SyColors.sage,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l10n.stiApptSaveCta,
                      style: const TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── State C — booked confirmation (spec 05 §4.3 C) ─────────────────────────

class _Booked extends StatelessWidget {
  const _Booked({required this.cubit, required this.state, required this.l10n});

  final StiCubit cubit;
  final StiState state;
  final AppLocalizations l10n;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    decoration: BoxDecoration(
      color: SyColors.infoBlueTint,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Symbols.event_available,
              size: 24,
              color: SyColors.infoBlue,
              fill: 1,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.stiApptBookedTitle,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: SyColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${state.appointmentPlace} · ${state.appointmentDate}',
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 12.5,
                      color: Color(0xFF5A6B80),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.appointmentNotTold)
          GestureDetector(
            onTap: cubit.appointmentTellPartner,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: SyColors.infoBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                l10n.stiApptTellCta,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: SyType.sans,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Symbols.check_circle,
                size: 18,
                color: SyColors.infoBlue,
                fill: 1,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.stiApptToldLine,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SyColors.infoBlueDark,
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: cubit.appointmentClearBook,
          behavior: HitTestBehavior.opaque,
          child: Text(
            l10n.stiApptChangeCancel,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8393A6),
            ),
          ),
        ),
      ],
    ),
  );
}
