// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/theme/sy_colors.dart';
import 'package:saferyes/core/theme/sy_typography.dart';
import 'package:saferyes/features/places/cubit/places_copy.dart' as copy;
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/features/places/models/place.dart';
import 'package:saferyes/features/places/models/place_logic.dart';
import 'package:saferyes/l10n/app_localizations.dart';

// ── Chrome copy (spec 04 §2, verbatim) ─────────────────────────────────────
//
// These are the static screen labels and placeholders from the design spec
// that are not yet in `app_en.arb` / `places_copy.dart`. They are transitional
// (like the `*_copy.dart` files) and get swept into the ARB later; keeping them
// local avoids touching the shared ARB from this screen-only change.
const String _backSafety = 'Safety';
const String _backPlaces = 'Safe places';
const String _listTitle = 'Safe places';
const String _listIntro =
    'If a safeword triggers 911, GPS alone gives a dot on a map. A safe place '
    'adds the floor, unit and entry codes so responders reach the actual room. '
    'Capture each place once on-site — standing in the spot — and the app '
    'learns exactly where it is.';
const String _yourPlaces = 'Your places';
const String _sharedWithYou = 'Shared with you';
const String _preciseLocation = 'Precise location';
const String _fieldAddress = 'Address';
const String _fieldBuildingUnitFloor = 'Building · unit · floor';
const String _fieldEntryAccess = 'Entry & access';
const String _fieldCrossStreet = 'Nearest cross-street';
const String _done = 'Done';
const String _labelLabel = 'Label';
const String _labelStreetAddress = 'Street address';
const String _labelBuilding = 'Building';
const String _optionalSuffix = '· optional';
const String _labelUnitRoom = 'Unit / room';
const String _labelFloor = 'Floor';
const String _labelEntryNotes = 'Entry & access notes';
const String _placeholderLabel = 'My bedroom';
const String _placeholderAddress = '1490 Oak Ridge Dr';
const String _placeholderBuilding = 'Oakridge Court';
const String _placeholderUnit = 'Apt 4B';
const String _placeholderFloor = '3';
const String _placeholderEntry = 'Door code, buzzer, which stairwell, gate…';
const String _placeholderCross = 'Between Elm St & 15th Ave';
const String _emptyValue = '—';

// Local hex tokens from the spec that are not in [SyColors].
const Color _mutedHeader = SyColors.muted; // #848A7E
const Color _ownerText = Color(0xFF9AA093);
const Color _activeRowBg = Color(0xFFEEF3EA);
const Color _dotBorder = Color(0xFFCBD2C2);
const Color _dashedBorder = Color(0xFFC4CBBD);
const Color _capAmberBg = Color(0xFFFCF6E8);
const Color _capAmberBorder = Color(0xFFEAD9AE);
const Color _capNeutralBg = Color(0xFFF4F7F1);
const Color _capNeutralBorder = Color(0xFFE3E9DD);
const Color _inputBorder = Color(0xFFE3E7DD);
const Color _floorFpGreen = Color(0xFF4C6650);
const Color _entryText = SyColors.ink2; // #3E4A3F

/// Opens the safe-places list + editor (spec 04 §2 / spec 07 §4.23). Entry
/// from the Safety tab (`placesManage`): starts on the list, editor closed.
Future<void> showPlaces(final BuildContext context) {
  context.read<PlacesCubit>().backToList();
  return Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (final _) => const PlacesScreen()));
}

class PlacesScreen extends StatelessWidget {
  const PlacesScreen({super.key});

  @override
  Widget build(final BuildContext context) {
    final PlacesCubit cubit = context.watch<PlacesCubit>();
    final PlacesState state = cubit.state;

    return Scaffold(
      backgroundColor: SyColors.canvas,
      body: SafeArea(
        child: state.editing
            ? _Editor(
                key: ValueKey<String?>(state.placeEdit),
                cubit: cubit,
                state: state,
              )
            : _ListView(cubit: cubit, state: state),
      ),
    );
  }
}

// ── Back link ──────────────────────────────────────────────────────────────

class _BackLink extends StatelessWidget {
  const _BackLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Symbols.chevron_left, size: 20, color: SyColors.sage),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: SyType.sans,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: SyColors.sage,
          ),
        ),
      ],
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(final BuildContext context) => Text(
    text.toUpperCase(),
    style: const TextStyle(
      fontFamily: SyType.sans,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
      color: _mutedHeader,
    ),
  );
}

class _CaptureChip extends StatelessWidget {
  const _CaptureChip(this.status);

  final CaptureStatus status;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: Color(status.chipBackground),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      status.chip.toUpperCase(),
      style: TextStyle(
        fontFamily: SyType.sans,
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
        color: Color(status.chipColor),
      ),
    ),
  );
}

// ── List view (spec 04 §2.1) ───────────────────────────────────────────────

class _ListView extends StatelessWidget {
  const _ListView({required this.cubit, required this.state});

  final PlacesCubit cubit;
  final PlacesState state;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BackLink(
            label: _backSafety,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 12),
          Text(_listTitle, style: SyType.screenTitle.copyWith(fontSize: 26)),
          const SizedBox(height: 6),
          Text(
            _listIntro,
            style: SyType.caption.copyWith(fontSize: 12.5, height: 1.5),
          ),
          const SizedBox(height: 18),
          const _SectionHeader(_yourPlaces),
          const SizedBox(height: 10),
          for (final p in state.placesMine)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _PlaceRow(
                place: p,
                active: p.id == state.activePlaceId,
                onOpen: () => cubit.openPlace(p.id),
                onSetActive: () => cubit.setActive(p.id),
              ),
            ),
          _AddButton(label: l10n.placesAddTitle, onTap: cubit.addNew),
          if (state.hasPartnerPlaces) ...[
            const SizedBox(height: 12),
            const _SectionHeader(_sharedWithYou),
            const SizedBox(height: 10),
            for (final p in state.placesPartner)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _PlaceRow(
                  place: p,
                  active: p.id == state.activePlaceId,
                  partner: true,
                  onOpen: () => cubit.openPlace(p.id),
                  onSetActive: () => cubit.setActive(p.id),
                ),
              ),
          ],
          const SizedBox(height: 10),
          _PrivacyNote(text: l10n.placesPrivacyNote),
        ],
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
    required this.place,
    required this.active,
    required this.onOpen,
    required this.onSetActive,
    this.partner = false,
  });

  final Place place;
  final bool active;
  final bool partner;
  final VoidCallback onOpen;
  final VoidCallback onSetActive;

  @override
  Widget build(final BuildContext context) {
    final CaptureStatus status = captureStatus(place);
    final String sub = () {
      final s = formatPlace(place);
      return s.isEmpty ? place.address : s;
    }();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: active ? _activeRowBg : SyColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [SyColors.cardShadow],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onSetActive,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? SyColors.sage : Colors.transparent,
                border: Border.all(
                  color: active ? SyColors.sage : _dotBorder,
                  width: 2,
                ),
              ),
              child: active
                  ? const Icon(
                      Symbols.check,
                      size: 14,
                      color: Colors.white,
                      fill: 1,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: onOpen,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.label,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: SyColors.ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    sub,
                    style: const TextStyle(
                      fontFamily: SyType.sans,
                      fontSize: 12,
                      color: _mutedHeader,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _CaptureChip(status),
                      if (partner)
                        Text(
                          copy.placesOwnerSavedPlace(place.owner ?? 'Partner'),
                          style: const TextStyle(
                            fontFamily: SyType.sans,
                            fontSize: 11,
                            color: _ownerText,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onOpen,
            behavior: HitTestBehavior.opaque,
            child: Icon(
              partner ? Symbols.visibility : Symbols.edit,
              size: 20,
              color: SyColors.mutedLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(final BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Container(
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _dashedBorder, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Symbols.add_location_alt, size: 19, color: SyColors.sage),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: SyColors.sage,
            ),
          ),
        ],
      ),
    ),
  );
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote({required this.text});

  final String text;

  @override
  Widget build(final BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: SyColors.sageTint2,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(Symbols.lock, size: 18, color: SyColors.sage),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 11.5,
              height: 1.45,
              color: Color(0xFF6C7264),
            ),
          ),
        ),
      ],
    ),
  );
}

// ── Editor (spec 04 §2.2) ──────────────────────────────────────────────────

class _Editor extends StatefulWidget {
  const _Editor({required this.cubit, required this.state, super.key});

  final PlacesCubit cubit;
  final PlacesState state;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final TextEditingController _label;
  late final TextEditingController _address;
  late final TextEditingController _building;
  late final TextEditingController _unit;
  late final TextEditingController _floor;
  late final TextEditingController _entry;
  late final TextEditingController _cross;

  @override
  void initState() {
    super.initState();
    final Place d = widget.state.draft!;
    _label = TextEditingController(text: d.label);
    _address = TextEditingController(text: d.address);
    _building = TextEditingController(text: d.building);
    _unit = TextEditingController(text: d.unit);
    _floor = TextEditingController(text: d.floor);
    _entry = TextEditingController(text: d.entry);
    _cross = TextEditingController(text: d.cross);
  }

  @override
  void dispose() {
    _label.dispose();
    _address.dispose();
    _building.dispose();
    _unit.dispose();
    _floor.dispose();
    _entry.dispose();
    _cross.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final PlacesCubit cubit = widget.cubit;
    final PlacesState state = widget.state;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BackLink(label: _backPlaces, onTap: cubit.backToList),
          const SizedBox(height: 12),
          Text(
            state.editorTitle,
            style: SyType.screenTitle.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 16),
          if (state.isPartnerPlace)
            _PartnerView(state: state, onDone: cubit.backToList)
          else
            _OwnEditor(
              cubit: cubit,
              state: state,
              label: _label,
              address: _address,
              building: _building,
              unit: _unit,
              floor: _floor,
              entry: _entry,
              cross: _cross,
            ),
        ],
      ),
    );
  }
}

// ── Partner (read-only) variant (spec 04 §2.2.a) ───────────────────────────

class _PartnerView extends StatelessWidget {
  const _PartnerView({required this.state, required this.onDone});

  final PlacesState state;
  final VoidCallback onDone;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Place d = state.draft!;
    final CaptureStatus status = captureStatus(d);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            color: SyColors.sageTint2,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            l10n.placesPartnerViewOnly,
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 11.5,
              height: 1.4,
              color: Color(0xFF6C7264),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SyColors.card,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [SyColors.cardShadow],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    status.done
                        ? Symbols.my_location
                        : Symbols.location_searching,
                    size: 19,
                    color: SyColors.sage,
                    fill: 1,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _MiniHeader(_preciseLocation),
                        const SizedBox(height: 2),
                        Text(
                          status.label,
                          style: const TextStyle(
                            fontFamily: SyType.sans,
                            fontSize: 13.5,
                            color: SyColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CaptureChip(status),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: SyColors.divider),
              const SizedBox(height: 12),
              _ReadField(label: _fieldAddress, value: d.address),
              const SizedBox(height: 12),
              _ReadField(label: _fieldBuildingUnitFloor, value: state.draftSub),
              const SizedBox(height: 12),
              _ReadField(
                label: _fieldEntryAccess,
                value: d.entry.isEmpty ? _emptyValue : d.entry,
                multiline: true,
              ),
              const SizedBox(height: 12),
              _ReadField(
                label: _fieldCrossStreet,
                value: d.cross.isEmpty ? _emptyValue : d.cross,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onDone,
          behavior: HitTestBehavior.opaque,
          child: Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SyColors.sageTint,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: const Text(
              _done,
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: SyColors.sage,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniHeader extends StatelessWidget {
  const _MiniHeader(this.text);

  final String text;

  @override
  Widget build(final BuildContext context) => Text(
    text.toUpperCase(),
    style: const TextStyle(
      fontFamily: SyType.sans,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.44,
      color: _mutedHeader,
    ),
  );
}

class _ReadField extends StatelessWidget {
  const _ReadField({
    required this.label,
    required this.value,
    this.multiline = false,
  });

  final String label;
  final String value;
  final bool multiline;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _MiniHeader(label),
      const SizedBox(height: 3),
      Text(
        value,
        style: TextStyle(
          fontFamily: SyType.sans,
          fontSize: multiline ? 13.5 : 14,
          height: multiline ? 1.45 : null,
          color: multiline ? _entryText : SyColors.ink,
        ),
      ),
    ],
  );
}

// ── Own place (editable) variant (spec 04 §2.2.b) ──────────────────────────

class _OwnEditor extends StatelessWidget {
  const _OwnEditor({
    required this.cubit,
    required this.state,
    required this.label,
    required this.address,
    required this.building,
    required this.unit,
    required this.floor,
    required this.entry,
    required this.cross,
  });

  final PlacesCubit cubit;
  final PlacesState state;
  final TextEditingController label;
  final TextEditingController address;
  final TextEditingController building;
  final TextEditingController unit;
  final TextEditingController floor;
  final TextEditingController entry;
  final TextEditingController cross;

  @override
  Widget build(final BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Place d = state.draft!;
    final CaptureStatus status = state.draftCaptureStatus!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Capture card ──
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            color: status.done ? _capNeutralBg : _capAmberBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: status.done ? _capNeutralBorder : _capAmberBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    status.done
                        ? Symbols.my_location
                        : Symbols.location_searching,
                    size: 21,
                    color: SyColors.sage,
                    fill: 1,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          _preciseLocation,
                          style: TextStyle(
                            fontFamily: SyType.sans,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: SyColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          status.label,
                          style: const TextStyle(
                            fontFamily: SyType.sans,
                            fontSize: 11.5,
                            color: Color(0xFF6C7264),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CaptureChip(status),
                ],
              ),
              if (cubit.state.locationReduced) ...[
                const SizedBox(height: 11),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4EAD4),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Symbols.location_searching,
                          size: 16,
                          color: Color(0xFF8A6A2C),
                        ),
                      ),
                      SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'Your phone is only sharing an approximate location '
                          '— that pins to a whole neighborhood, not your door. '
                          'Turn on Precise location for Safer Yes in Settings, '
                          'then capture again.',
                          style: TextStyle(
                            fontFamily: SyType.sans,
                            fontSize: 12.5,
                            height: 1.5,
                            color: Color(0xFF8A6A2C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 11),
              GestureDetector(
                onTap: cubit.captureHere,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SyColors.sage,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Symbols.gps_fixed,
                        size: 18,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        status.done
                            ? l10n.placesCaptureAgain
                            : l10n.placesCaptureFirst,
                        style: const TextStyle(
                          fontFamily: SyType.sans,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 11),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Symbols.info, size: 14, color: _ownerText),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: l10n.placesCaptureInfo),
                          if (d.floorFingerprintConfirmed)
                            TextSpan(
                              text: ' ${copy.placesFloorConfirmed(d.floor)}',
                              style: const TextStyle(
                                color: _floorFpGreen,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                      style: const TextStyle(
                        fontFamily: SyType.sans,
                        fontSize: 11,
                        height: 1.45,
                        color: Color(0xFF7C836F),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // ── Form card ──
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: SyColors.card,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [SyColors.cardShadow],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FormField(
                label: _labelLabel,
                controller: label,
                hint: _placeholderLabel,
                onChanged: cubit.editLabel,
              ),
              const SizedBox(height: 11),
              _FormField(
                label: _labelStreetAddress,
                controller: address,
                hint: _placeholderAddress,
                onChanged: cubit.editAddress,
              ),
              const SizedBox(height: 11),
              _FormField(
                label: _labelBuilding,
                optional: true,
                controller: building,
                hint: _placeholderBuilding,
                onChanged: cubit.editBuilding,
              ),
              const SizedBox(height: 11),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _FormField(
                      label: _labelUnitRoom,
                      controller: unit,
                      hint: _placeholderUnit,
                      onChanged: cubit.editUnit,
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 92,
                    child: _FormField(
                      label: _labelFloor,
                      controller: floor,
                      hint: _placeholderFloor,
                      onChanged: cubit.editFloor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              _FormField(
                label: _labelEntryNotes,
                controller: entry,
                hint: _placeholderEntry,
                onChanged: cubit.editEntry,
                maxLines: 2,
              ),
              const SizedBox(height: 11),
              _FormField(
                label: _fieldCrossStreet,
                controller: cross,
                hint: _placeholderCross,
                onChanged: cubit.editCross,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // ── Floor note ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Symbols.height, size: 15, color: _ownerText),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.placesFloorNote,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 11,
                    height: 1.4,
                    color: _ownerText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // ── Save ──
        GestureDetector(
          onTap: state.canSave ? cubit.save : null,
          behavior: HitTestBehavior.opaque,
          child: Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: state.canSave ? SyColors.sage : SyColors.mutedLight,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              l10n.placesSavePlace,
              style: const TextStyle(
                fontFamily: SyType.sans,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        if (state.showDelete)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: GestureDetector(
              onTap: cubit.delete,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.all(6),
                alignment: Alignment.center,
                child: Text(
                  l10n.placesDeleteThisPlace,
                  style: const TextStyle(
                    fontFamily: SyType.sans,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: SyColors.red,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.label,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.optional = false,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool optional;
  final int maxLines;

  @override
  Widget build(final BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontFamily: SyType.sans,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.44,
              color: _mutedHeader,
            ),
          ),
          if (optional) ...[
            const SizedBox(width: 5),
            const Text(
              _optionalSuffix,
              style: TextStyle(
                fontFamily: SyType.sans,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: SyColors.mutedLight,
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 5),
      TextField(
        controller: controller,
        onChanged: onChanged,
        maxLines: maxLines,
        style: const TextStyle(
          fontFamily: SyType.sans,
          fontSize: 14,
          color: SyColors.ink,
        ),
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          filled: true,
          fillColor: SyColors.card,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 11,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _inputBorder, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _inputBorder, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SyColors.sage, width: 1.5),
          ),
        ),
      ),
    ],
  );
}
