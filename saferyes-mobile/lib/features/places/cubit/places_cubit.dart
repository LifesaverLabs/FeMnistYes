// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/dispatch/location_provider.dart';
import 'package:saferyes/features/places/cubit/places_copy.dart';
import 'package:saferyes/features/places/models/place.dart';
import 'package:saferyes/features/places/models/place_logic.dart';

part 'places_state.dart';

/// Safe places — dispatchable locations, tonight's active place and the
/// place editor with on-site GPS capture (spec 07 §4.23 / spec 04 §2).
class PlacesCubit extends Cubit<PlacesState> {
  PlacesCubit({
    required final Clock clock,
    final List<Place>? places,
    final LocationProvider? location,
  }) : _clock = clock,
       _location = location,
       super(PlacesState(places: places ?? defaultPlaces));

  final Clock _clock;

  /// Real device GPS for on-site capture; `null` keeps the prototype's
  /// simulated accuracy schedule (demo / tests).
  final LocationProvider? _location;

  /// `setActive` → `{activePlaceId: id}`.
  void setActive(final String id) => emit(state.copyWith(activePlaceId: id));

  /// A row's `open` → editor with a draft copy of the place.
  void openPlace(final String id) {
    for (final p in state.places) {
      if (p.id == id) {
        emit(state.copyWith(placeEdit: id, draft: p));
        return;
      }
    }
  }

  /// `placeAddNew` — fresh draft with id `'p' + epochMs` (spec 04 §2).
  void addNew() {
    final draft = Place(
      id: 'p${_clock.now().millisecondsSinceEpoch}',
      mine: true,
      label: '',
      icon: 'place',
      address: '',
    );
    emit(state.copyWith(placeEdit: 'new', draft: draft));
  }

  /// `placeBackToList` / `placesManage` → `{placeEdit: null, draft: null}`.
  void backToList() => emit(state.copyWith(placeEdit: null, draft: null));

  // ── Draft field setters ────────────────────────────────────────────────

  void editLabel(final String v) =>
      _editDraft((final d) => d.copyWith(label: v));
  void editAddress(final String v) =>
      _editDraft((final d) => d.copyWith(address: v));
  void editBuilding(final String v) =>
      _editDraft((final d) => d.copyWith(building: v));
  void editUnit(final String v) => _editDraft((final d) => d.copyWith(unit: v));
  void editFloor(final String v) =>
      _editDraft((final d) => d.copyWith(floor: v));
  void editEntry(final String v) =>
      _editDraft((final d) => d.copyWith(entry: v));
  void editCross(final String v) =>
      _editDraft((final d) => d.copyWith(cross: v));

  void _editDraft(final Place Function(Place) change) {
    final d = state.draft;
    if (d == null) {
      return;
    }
    emit(state.copyWith(draft: change(d)));
  }

  /// `captureHere` — on-site GPS capture. With a real [LocationProvider]
  /// this takes an ACTUAL device fix: coordinates land on the place (kept
  /// only when the new fix is at least as accurate as the best so far) and
  /// the accuracy shown is the platform's reported value — this is what 911
  /// responders get. A failed fix changes nothing. Without a provider
  /// (demo / tests) the prototype's simulated accuracy schedule applies.
  Future<void> captureHere() async {
    final d = state.draft;
    if (d == null) {
      return;
    }
    final LocationProvider? location = _location;
    if (location != null) {
      final GpsFix? fix = await location.currentFix();
      if (isClosed || state.draft?.id != d.id) {
        return;
      }
      if (fix == null) {
        return; // No fix — never fabricate progress.
      }
      // A reduced (approximate) fix is a ~2 km circle, not a building-level
      // pin — surface the precise-location hint and do NOT overwrite a good
      // stored fix with it or count it as a sample.
      if (fix.reduced) {
        emit(state.copyWith(locationReduced: true));
        return;
      }
      final int accuracy = (fix.accuracyMeters ?? 50).round();
      final bool better =
          d.gpsAccuracyMeters == null || accuracy <= d.gpsAccuracyMeters!;
      final Place real = d.copyWith(
        gpsSamples: d.gpsSamples + 1,
        lat: better ? fix.latitude : d.lat,
        lng: better ? fix.longitude : d.lng,
        gpsAccuracyMeters: better ? accuracy : d.gpsAccuracyMeters,
        floorFingerprintConfirmed:
            d.floorFingerprintConfirmed || d.floor.isNotEmpty,
      );
      emit(state.copyWith(locationReduced: false));
      _applyDraftToList(real);
      return;
    }
    final sampleCount = d.gpsSamples + 1;
    final accuracy = nextGpsAccuracy(
      sampleCount: sampleCount,
      previous: d.gpsAccuracyMeters,
    );
    final newDraft = d.copyWith(
      gpsSamples: sampleCount,
      gpsAccuracyMeters: accuracy,
      floorFingerprintConfirmed:
          d.floorFingerprintConfirmed || d.floor.isNotEmpty,
    );
    _applyDraftToList(newDraft);
  }

  void _applyDraftToList(final Place newDraft) {
    final exists = state.places.any((final p) => p.id == newDraft.id);
    final list = exists
        ? [
            for (final p in state.places)
              if (p.id == newDraft.id) newDraft else p,
          ]
        : state.places;
    emit(state.copyWith(draft: newDraft, places: list));
  }

  /// `placeSave` — guarded by label + address; inserts or replaces by id;
  /// closes the editor.
  void save() {
    final d = state.draft;
    if (d == null || d.label.isEmpty || d.address.isEmpty) {
      return;
    }
    final exists = state.places.any((final p) => p.id == d.id);
    final list = exists
        ? [
            for (final p in state.places)
              if (p.id == d.id) d else p,
          ]
        : [...state.places, d];
    emit(state.copyWith(places: list, placeEdit: null, draft: null));
  }

  /// `placeDelete` — removes by id; clears `activePlaceId` if it pointed at
  /// the deleted place; closes the editor.
  void delete() {
    final d = state.draft;
    if (d == null) {
      return;
    }
    emit(
      state.copyWith(
        places: [
          for (final p in state.places)
            if (p.id != d.id) p,
        ],
        activePlaceId: state.activePlaceId == d.id ? null : state.activePlaceId,
        placeEdit: null,
        draft: null,
      ),
    );
  }
}
