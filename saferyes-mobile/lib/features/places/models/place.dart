// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:equatable/equatable.dart';

/// A dispatchable safe place (spec 07 §§1.1/4.23, spec 04 §2).
class Place extends Equatable {
  const Place({
    required this.id,
    required this.mine,
    required this.label,
    required this.icon,
    required this.address,
    this.owner,
    this.unit = '',
    this.floor = '',
    this.building = '',
    this.entry = '',
    this.cross = '',
    this.lat,
    this.lng,
    this.gpsSamples = 0,
    this.gpsAcc,
    this.floorFp = false,
  });

  final String id;
  final bool mine;
  final String label;

  /// Material symbol name (`bed`, `cabin`, `apartment`, fallback `place`).
  final String icon;
  final String address;

  /// Partner owner name for shared places (e.g. `'Sam'`); null when mine.
  final String? owner;
  final String unit;
  final String floor;
  final String building;
  final String entry;
  final String cross;
  final double? lat;
  final double? lng;

  /// On-site GPS captures taken so far.
  final int gpsSamples;

  /// Accuracy in meters of the last capture; null before the first.
  final int? gpsAcc;

  /// Floor fingerprint confirmed from nearby Wi-Fi.
  final bool floorFp;

  Place copyWith({
    final String? label,
    final String? address,
    final String? unit,
    final String? floor,
    final String? building,
    final String? entry,
    final String? cross,
    final int? gpsSamples,
    final int? gpsAcc,
    final bool? floorFp,
  }) => Place(
    id: id,
    mine: mine,
    label: label ?? this.label,
    icon: icon,
    address: address ?? this.address,
    owner: owner,
    unit: unit ?? this.unit,
    floor: floor ?? this.floor,
    building: building ?? this.building,
    entry: entry ?? this.entry,
    cross: cross ?? this.cross,
    lat: lat,
    lng: lng,
    gpsSamples: gpsSamples ?? this.gpsSamples,
    gpsAcc: gpsAcc ?? this.gpsAcc,
    floorFp: floorFp ?? this.floorFp,
  );

  @override
  List<Object?> get props => [
    id,
    mine,
    label,
    icon,
    address,
    owner,
    unit,
    floor,
    building,
    entry,
    cross,
    lat,
    lng,
    gpsSamples,
    gpsAcc,
    floorFp,
  ];
}

/// The 3 seeded places (spec 07 §1.1, all fields verbatim).
const List<Place> defaultPlaces = [
  Place(
    id: 'p1',
    mine: true,
    label: 'My bedroom',
    icon: 'bed',
    address: '1490 Oak Ridge Dr',
    unit: 'Apt 4B',
    floor: '3',
    building: 'Oakridge Court',
    entry:
        'Building door code #2140 · buzzer 4B · elevator to 3, '
        'left to end of hall',
    cross: 'Between Elm St & 15th Ave',
    lat: 37.7649,
    lng: -122.4194,
    gpsSamples: 4,
    gpsAcc: 5,
    floorFp: true,
  ),
  Place(
    id: 'p2',
    mine: true,
    label: 'The lake cabin',
    icon: 'cabin',
    address: '88 Pinecrest Rd',
    floor: '1',
    entry: 'Gate code 0714 · long gravel driveway, house at the far end',
    cross: 'Off Route 9, past the red barn',
    lat: 38.9391,
    lng: -120.0426,
  ),
  Place(
    id: 'ps1',
    mine: false,
    label: "Sam's place",
    icon: 'apartment',
    address: '220 Marina Blvd',
    owner: 'Sam',
    unit: 'Unit 12',
    floor: '2',
    building: 'Marina Flats',
    entry: 'Callbox 12 · side entrance on Beach St · unit at top of the stairs',
    cross: 'Corner of Marina & Beach',
    lat: 37.8058,
    lng: -122.4229,
    gpsSamples: 3,
    gpsAcc: 6,
    floorFp: true,
  ),
];
