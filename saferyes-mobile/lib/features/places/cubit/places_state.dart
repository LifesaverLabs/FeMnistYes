// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

part of 'places_cubit.dart';

class PlacesState extends Equatable {
  const PlacesState({
    this.places = defaultPlaces,
    this.activePlaceId = 'p1',
    this.placeEdit,
    this.draft,
    this.locationReduced = false,
  });

  final List<Place> places;

  /// Which place is "tonight's" active place (null = none).
  final String? activePlaceId;

  /// Place editor position: null (list), a place id, or `'new'`.
  final String? placeEdit;

  /// Draft copy of the place being edited.
  final Place? draft;

  /// The last on-site capture came back at reduced (approximate) precision —
  /// the OS is limited to coarse location. Transient; the UI shows a
  /// "turn on Precise location" hint instead of a falsely-sharpened pin.
  final bool locationReduced;

  static const Object _unset = Object();

  PlacesState copyWith({
    final List<Place>? places,
    final Object? activePlaceId = _unset,
    final Object? placeEdit = _unset,
    final Object? draft = _unset,
    final bool? locationReduced,
  }) => PlacesState(
    places: places ?? this.places,
    activePlaceId: identical(activePlaceId, _unset)
        ? this.activePlaceId
        : activePlaceId as String?,
    placeEdit: identical(placeEdit, _unset)
        ? this.placeEdit
        : placeEdit as String?,
    draft: identical(draft, _unset) ? this.draft : draft as Place?,
    locationReduced: locationReduced ?? this.locationReduced,
  );

  // ── Rows (spec 04 §2.1) ────────────────────────────────────────────────

  List<Place> get placesMine => [
    for (final p in places)
      if (p.mine) p,
  ];

  List<Place> get placesPartner => [
    for (final p in places)
      if (!p.mine) p,
  ];

  bool get hasPartnerPlaces => places.any((final p) => !p.mine);

  // ── Active place summary (spec 07 §4.23) ───────────────────────────────

  Place? get activePlace {
    for (final p in places) {
      if (p.id == activePlaceId) {
        return p;
      }
    }
    return null;
  }

  bool get hasActivePlace => activePlace != null;

  /// Fallback `'No place set'`.
  // activePlaceLabel moved to `place_label.dart` (localized fallback).

  /// Building · unit · floor; fallback `'Pick where tonight is happening'`.
  String get activePlaceSub {
    final p = activePlace;
    if (p == null) {
      return placesPickTonight;
    }
    final sub = formatPlace(p);
    return sub.isEmpty ? p.address : sub;
  }

  String get activePlaceDispatch {
    final p = activePlace;
    return p == null ? '' : dispatchLine(p);
  }

  String get activePlaceEntry => activePlace?.entry ?? '';
  String get activePlaceCross => activePlace?.cross ?? '';

  /// Fallback icon `location_off`.
  String get activePlaceIcon => activePlace?.icon ?? 'location_off';

  /// `'Your place'` / `'{owner}’s place'`.
  String get activePlaceOwnerLabel {
    final p = activePlace;
    if (p == null) {
      return '';
    }
    return p.mine ? placesYourPlace : placesOwnersPlace(p.owner ?? 'Partner');
  }

  /// `'On-site GPS fix · ±{accuracyMeters} m'` or the approximate fallback.
  String get activePlaceAccText {
    final p = activePlace;
    if (p == null) {
      return placesApproximate;
    }
    final status = captureStatus(p);
    return status.done
        ? placesOnSiteFix(status.accuracyMeters ?? 0)
        : placesApproximate;
  }

  // ── Editor deriveds (spec 04 §2.2) ─────────────────────────────────────

  bool get editing => draft != null;
  bool get isNew => placeEdit == 'new';
  bool get isPartnerPlace => draft != null && !draft!.mine;
  bool get isMinePlace => draft != null && draft!.mine;

  /// New → `'Add a safe place'`; partner's → `'{owner}’s place'`; else
  /// `'Edit safe place'`.
  String get editorTitle {
    if (isNew) {
      return placesAddTitle;
    }
    final d = draft;
    if (d != null && !d.mine) {
      return placesOwnersPlace(d.owner ?? 'Partner');
    }
    return placesEditTitle;
  }

  /// Delete shown only for own, existing places.
  bool get showDelete => draft != null && draft!.mine && !isNew;

  /// True when the draft has both a label and an address.
  bool get canSave =>
      draft != null && draft!.label.isNotEmpty && draft!.address.isNotEmpty;

  CaptureStatus? get draftCaptureStatus {
    final d = draft;
    return d == null ? null : captureStatus(d);
  }

  /// `'Capture again to sharpen it'` / `"I'm here now — capture location"`.
  String get captureButtonLabel {
    final status = draftCaptureStatus;
    return status != null && status.done
        ? placesCaptureAgain
        : placesCaptureFirst;
  }

  /// `formatPlace(draft)` or `'—'`.
  String get draftSub {
    final d = draft;
    if (d == null) {
      return '—';
    }
    final sub = formatPlace(d);
    return sub.isEmpty ? '—' : sub;
  }

  @override
  List<Object?> get props => [places, activePlaceId, placeEdit, draft, locationReduced,];
}
