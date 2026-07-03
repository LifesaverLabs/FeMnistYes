// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/places/cubit/places_copy.dart';
import 'package:saferyes/features/places/models/place.dart';
import 'package:saferyes/features/places/models/place_logic.dart';

part 'places_state.dart';

/// Safe places — dispatchable locations, tonight's active place and the
/// place editor with on-site GPS capture (spec 07 §4.23 / spec 04 §2).
class PlacesCubit extends Cubit<PlacesState> {
  PlacesCubit({required final Clock clock, final List<Place>? places})
    : _clock = clock,
      super(PlacesState(places: places ?? defaultPlaces));

  final Clock _clock;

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

  /// `placeBackToList` / `placesManage` → `{placeEdit: null, pd: null}`.
  void backToList() => emit(state.copyWith(placeEdit: null, draft: null));

  // ── Draft field setters (`pdSet…`) ─────────────────────────────────────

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

  /// `captureHere` — on-site GPS capture: increments `gpsSamples`, applies
  /// the accuracy schedule `11 / 7 / 5 / max(3, prev−1)`, turns `floorFp`
  /// on once a floor is set and ≥1 sample exists; if the place already
  /// exists in the list, the list copy is updated live.
  void captureHere() {
    final d = state.draft;
    if (d == null) {
      return;
    }
    final n = d.gpsSamples + 1;
    final acc = nextGpsAccuracy(sampleCount: n, previous: d.gpsAcc);
    final nd = d.copyWith(
      gpsSamples: n,
      gpsAcc: acc,
      floorFp: d.floorFp || d.floor.isNotEmpty,
    );
    final exists = state.places.any((final p) => p.id == nd.id);
    final list = exists
        ? [
            for (final p in state.places)
              if (p.id == nd.id) nd else p,
          ]
        : state.places;
    emit(state.copyWith(draft: nd, places: list));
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
