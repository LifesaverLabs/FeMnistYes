// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/features/places/models/place.dart';
import 'package:saferyes/features/places/models/place_logic.dart';
import 'package:saferyes/features/places/place_label.dart';
import 'package:saferyes/l10n/app_localizations.dart';

void main() {
  late FixedClock clock;
  late AppLocalizations l10n;
  setUpAll(() async {
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  setUp(() {
    clock = FixedClock(DateTime(2026, 7, 3, 12));
  });

  PlacesCubit build() => PlacesCubit(clock: clock);

  group('seed data (spec 07 §1.1, verbatim)', () {
    test('three places with all fields', () {
      final places = build().state.places;
      expect(places, hasLength(3));

      final p1 = places[0];
      expect(p1.id, 'p1');
      expect(p1.mine, isTrue);
      expect(p1.label, 'My bedroom');
      expect(p1.icon, 'bed');
      expect(p1.address, '1490 Oak Ridge Dr');
      expect(p1.unit, 'Apt 4B');
      expect(p1.floor, '3');
      expect(p1.building, 'Oakridge Court');
      expect(
        p1.entry,
        'Building door code #2140 · buzzer 4B · elevator to 3, '
        'left to end of hall',
      );
      expect(p1.cross, 'Between Elm St & 15th Ave');
      expect(p1.lat, 37.7649);
      expect(p1.lng, -122.4194);
      expect(p1.gpsSamples, 4);
      expect(p1.gpsAccuracyMeters, 5);
      expect(p1.floorFingerprintConfirmed, isTrue);

      final p2 = places[1];
      expect(p2.id, 'p2');
      expect(p2.mine, isTrue);
      expect(p2.label, 'The lake cabin');
      expect(p2.icon, 'cabin');
      expect(p2.address, '88 Pinecrest Rd');
      expect(p2.unit, '');
      expect(p2.floor, '1');
      expect(p2.building, '');
      expect(
        p2.entry,
        'Gate code 0714 · long gravel driveway, house at the far end',
      );
      expect(p2.cross, 'Off Route 9, past the red barn');
      expect(p2.lat, 38.9391);
      expect(p2.lng, -120.0426);
      expect(p2.gpsSamples, 0);
      expect(p2.gpsAccuracyMeters, isNull);
      expect(p2.floorFingerprintConfirmed, isFalse);

      final ps1 = places[2];
      expect(ps1.id, 'ps1');
      expect(ps1.mine, isFalse);
      expect(ps1.owner, 'Partner');
      expect(ps1.label, "Partner's place");
      expect(ps1.icon, 'apartment');
      expect(ps1.address, '220 Marina Blvd');
      expect(ps1.unit, 'Unit 12');
      expect(ps1.floor, '2');
      expect(ps1.building, 'Marina Flats');
      expect(
        ps1.entry,
        'Callbox 12 · side entrance on Beach St · unit at top of the stairs',
      );
      expect(ps1.cross, 'Corner of Marina & Beach');
      expect(ps1.lat, 37.8058);
      expect(ps1.lng, -122.4229);
      expect(ps1.gpsSamples, 3);
      expect(ps1.gpsAccuracyMeters, 6);
      expect(ps1.floorFingerprintConfirmed, isTrue);
    });

    test('p1 is active; mine/partner splits', () {
      final s = build().state;
      expect(s.activePlaceId, 'p1');
      expect(s.placesMine.map((final p) => p.id).toList(), ['p1', 'p2']);
      expect(s.placesPartner.map((final p) => p.id).toList(), ['ps1']);
      expect(s.hasPartnerPlaces, isTrue);
    });
  });

  group('derived strings (spec 07 §4.23, verbatim)', () {
    test('formatPlace joins present parts with middots', () {
      final s = build().state;
      expect(formatPlace(s.places[0]), 'Oakridge Court · Apt 4B · Floor 3');
      expect(formatPlace(s.places[1]), 'Floor 1');
      expect(formatPlace(s.places[2]), 'Marina Flats · Unit 12 · Floor 2');
    });

    test('dispatchLine appends the formatted place when non-empty', () {
      final s = build().state;
      expect(
        dispatchLine(s.places[0]),
        '1490 Oak Ridge Dr — Oakridge Court · Apt 4B · Floor 3',
      );
      const bare = Place(
        id: 'x',
        mine: true,
        label: 'X',
        icon: 'place',
        address: '12 Bare Rd',
      );
      expect(dispatchLine(bare), '12 Bare Rd');
    });

    test('captureStatus: capture needed / captured / precise', () {
      final s = build().state;
      final none = captureStatus(s.places[1]); // p2, 0 samples
      expect(none.done, isFalse);
      expect(none.label, 'Location not captured yet');
      expect(none.chip, 'Capture needed');

      final precise = captureStatus(s.places[0]); // p1: 4 samples, ±5 m
      expect(precise.done, isTrue);
      expect(precise.confirmed, isTrue);
      expect(precise.label, 'Pinned to ±5 m · 4 captures');
      expect(precise.chip, 'Precise');

      const single = Place(
        id: 'x',
        mine: true,
        label: 'X',
        icon: 'place',
        address: 'a',
        gpsSamples: 1,
        gpsAccuracyMeters: 11,
      );
      final captured = captureStatus(single); // <3 samples → not confirmed
      expect(captured.confirmed, isFalse);
      expect(captured.chip, 'Captured');
      expect(captured.label, 'Pinned to ±11 m · 1 capture'); // singular
    });

    test('active place summary', () {
      final s = build().state;
      expect(s.hasActivePlace, isTrue);
      expect(activePlaceLabel(s, l10n), 'My bedroom');
      expect(s.activePlaceSub, 'Oakridge Court · Apt 4B · Floor 3');
      expect(
        s.activePlaceDispatch,
        '1490 Oak Ridge Dr — Oakridge Court · Apt 4B · Floor 3',
      );
      expect(s.activePlaceIcon, 'bed');
      expect(s.activePlaceOwnerLabel, 'Your place');
      expect(s.activePlaceAccText, 'On-site GPS fix · ±5 m');
    });

    blocTest<PlacesCubit, PlacesState>(
      'partner place as active shows the owner label',
      build: build,
      act: (final c) => c.setActive('ps1'),
      verify: (final c) {
        expect(activePlaceLabel(c.state, l10n), "Partner's place");
        expect(c.state.activePlaceOwnerLabel, 'Partner’s place');
        expect(c.state.activePlaceAccText, 'On-site GPS fix · ±6 m');
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      'uncaptured active place reads approximate',
      build: build,
      act: (final c) => c.setActive('p2'),
      verify: (final c) => expect(
        c.state.activePlaceAccText,
        'Approximate — no on-site capture yet',
      ),
    );
  });

  group('editor draft (spec 04 §2.2)', () {
    blocTest<PlacesCubit, PlacesState>(
      'openPlace copies the place into the draft',
      build: build,
      act: (final c) => c.openPlace('p1'),
      verify: (final c) {
        expect(c.state.placeEdit, 'p1');
        expect(c.state.draft, c.state.places[0]);
        expect(c.state.editorTitle, 'Edit safe place');
        expect(c.state.showDelete, isTrue);
        expect(c.state.canSave, isTrue);
        expect(c.state.captureButtonLabel, 'Capture again to sharpen it');
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      "a partner's place is view-only titled with the owner",
      build: build,
      act: (final c) => c.openPlace('ps1'),
      verify: (final c) {
        expect(c.state.isPartnerPlace, isTrue);
        expect(c.state.editorTitle, 'Partner’s place');
        expect(c.state.showDelete, isFalse);
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      "addNew builds a fresh draft with id 'p' + epochMs",
      build: build,
      act: (final c) => c.addNew(),
      verify: (final c) {
        final epoch = DateTime(2026, 7, 3, 12).millisecondsSinceEpoch;
        expect(c.state.placeEdit, 'new');
        expect(c.state.isNew, isTrue);
        final d = c.state.draft!;
        expect(d.id, 'p$epoch');
        expect(d.mine, isTrue);
        expect(d.icon, 'place');
        expect(d.label, '');
        expect(d.address, '');
        expect(d.gpsSamples, 0);
        expect(d.gpsAccuracyMeters, isNull);
        expect(d.floorFingerprintConfirmed, isFalse);
        expect(c.state.editorTitle, 'Add a safe place');
        expect(c.state.showDelete, isFalse);
        expect(c.state.canSave, isFalse);
        expect(c.state.captureButtonLabel, "I'm here now — capture location");
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      'field setters write into the draft',
      build: build,
      act: (final c) => c
        ..addNew()
        ..editLabel('Rooftop nook')
        ..editAddress('9 Vine St')
        ..editBuilding('The Roasters')
        ..editUnit('PH2')
        ..editFloor('6')
        ..editEntry('Freight elevator, code 88')
        ..editCross('Vine & 3rd'),
      verify: (final c) {
        final d = c.state.draft!;
        expect(d.label, 'Rooftop nook');
        expect(d.address, '9 Vine St');
        expect(d.building, 'The Roasters');
        expect(d.unit, 'PH2');
        expect(d.floor, '6');
        expect(d.entry, 'Freight elevator, code 88');
        expect(d.cross, 'Vine & 3rd');
        expect(c.state.canSave, isTrue);
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      'backToList clears the editor',
      build: build,
      act: (final c) => c
        ..openPlace('p1')
        ..backToList(),
      verify: (final c) {
        expect(c.state.placeEdit, isNull);
        expect(c.state.draft, isNull);
      },
    );
  });

  group('captureHere accuracy schedule (spec 07 §4.23)', () {
    test('11 → 7 → 5 → 4 → 3 → 3 (floored at ±3 m)', () {
      final cubit = build()..addNew();
      final seen = <int>[];
      for (var i = 0; i < 6; i++) {
        cubit.captureHere();
        seen.add(cubit.state.draft!.gpsAccuracyMeters!);
      }
      expect(seen, [11, 7, 5, 4, 3, 3]);
      expect(cubit.state.draft!.gpsSamples, 6);
    });

    test('p1 (4 samples, ±5 m) sharpens to ±4 m on the next capture', () {
      final cubit = build()..openPlace('p1');
      cubit.captureHere();
      expect(cubit.state.draft!.gpsSamples, 5);
      expect(cubit.state.draft!.gpsAccuracyMeters, 4);
    });

    test('floorFingerprintConfirmed turns on once a floor is set and ≥1 '
        'sample exists', () {
      final cubit = build()..addNew();
      cubit.captureHere();
      expect(
        cubit.state.draft!.floorFingerprintConfirmed,
        isFalse,
      ); // no floor yet
      cubit
        ..editFloor('2')
        ..captureHere();
      expect(cubit.state.draft!.floorFingerprintConfirmed, isTrue);
    });

    test('an existing place in the list is updated live', () {
      final cubit = build()..openPlace('p2');
      cubit.captureHere();
      final listCopy = cubit.state.places.firstWhere((final p) => p.id == 'p2');
      expect(listCopy.gpsSamples, 1);
      expect(listCopy.gpsAccuracyMeters, 11);
    });

    test('a new draft does not touch the list until saved', () {
      final cubit = build()..addNew();
      cubit.captureHere();
      expect(cubit.state.places, hasLength(3));
    });
  });

  group('save & delete guards (spec 07 §4.23)', () {
    blocTest<PlacesCubit, PlacesState>(
      'save without a label is a no-op',
      build: build,
      act: (final c) => c
        ..addNew()
        ..editAddress('9 Vine St')
        ..save(),
      verify: (final c) {
        expect(c.state.places, hasLength(3));
        expect(c.state.placeEdit, 'new'); // still editing
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      'save without an address is a no-op',
      build: build,
      act: (final c) => c
        ..addNew()
        ..editLabel('Rooftop nook')
        ..save(),
      verify: (final c) => expect(c.state.places, hasLength(3)),
    );

    blocTest<PlacesCubit, PlacesState>(
      'valid save appends the new place and closes the editor',
      build: build,
      act: (final c) => c
        ..addNew()
        ..editLabel('Rooftop nook')
        ..editAddress('9 Vine St')
        ..save(),
      verify: (final c) {
        expect(c.state.places, hasLength(4));
        expect(c.state.places.last.label, 'Rooftop nook');
        expect(c.state.placeEdit, isNull);
        expect(c.state.draft, isNull);
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      'saving an existing place replaces it by id',
      build: build,
      act: (final c) => c
        ..openPlace('p2')
        ..editLabel('The lake house')
        ..save(),
      verify: (final c) {
        expect(c.state.places, hasLength(3));
        expect(c.state.places[1].label, 'The lake house');
        expect(c.state.places[1].id, 'p2');
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      'deleting the active place clears activePlaceId',
      build: build,
      act: (final c) => c
        ..openPlace('p1')
        ..delete(),
      verify: (final c) {
        expect(c.state.places.map((final p) => p.id).toList(), ['p2', 'ps1']);
        expect(c.state.activePlaceId, isNull);
        expect(c.state.placeEdit, isNull);
        expect(activePlaceLabel(c.state, l10n), 'No place set');
        expect(c.state.activePlaceSub, 'Pick where tonight is happening');
        expect(c.state.activePlaceIcon, 'location_off');
        expect(
          c.state.activePlaceAccText,
          'Approximate — no on-site capture yet',
        );
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      'deleting a non-active place keeps the active pointer',
      build: build,
      act: (final c) => c
        ..openPlace('p2')
        ..delete(),
      verify: (final c) {
        expect(c.state.places.map((final p) => p.id).toList(), ['p1', 'ps1']);
        expect(c.state.activePlaceId, 'p1');
      },
    );

    blocTest<PlacesCubit, PlacesState>(
      'delete with no draft is a no-op',
      build: build,
      act: (final c) => c.delete(),
      verify: (final c) => expect(c.state.places, hasLength(3)),
    );
  });
}
