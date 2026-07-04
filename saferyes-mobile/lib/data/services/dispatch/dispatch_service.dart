// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:meta/meta.dart';
import 'package:saferyes/data/services/dispatch/stub_dispatch_service.dart'
    show StubDispatchService;
import 'package:saferyes/features/safety/cubit/safety_cubit.dart'
    show SafetyCubit;

/// Immutable location payload handed to a [DispatchService] so Neighbor 911
/// responders and the 911 dispatcher know where to go (spec 06 §2.1).
///
/// Fields mirror the SOS dispatch card: a human-readable [label], optional
/// street [address] / [entry] / [crossStreet] notes, and an optional GPS fix
/// ([latitude] / [longitude] / [accuracyMeters]) when one has been captured.
/// A real dispatch provider decides which fields it needs; the stub simply
/// records whatever the cubit supplies.
@immutable
class DispatchLocation {
  const DispatchLocation({
    required this.label,
    this.address,
    this.entry,
    this.crossStreet,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
  });

  /// Human-readable place name (e.g. the active safe place).
  final String label;

  /// Street address, entry instructions and nearest cross street, when known.
  final String? address;
  final String? entry;
  final String? crossStreet;

  /// On-site GPS fix, when captured (accuracy in metres).
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;

  /// Whether a GPS fix has been captured onto this location.
  bool get hasFix => latitude != null && longitude != null;

  /// A `maps.google.com` link to the captured fix, or null with no fix.
  String? get mapsUrl =>
      hasFix ? 'https://maps.google.com/?q=$latitude,$longitude' : null;

  /// Returns a copy with a captured GPS fix laid over the existing place
  /// details (label/address/entry/cross-street are preserved).
  DispatchLocation withFix({
    required final double latitude,
    required final double longitude,
    final double? accuracyMeters,
  }) => DispatchLocation(
    label: label,
    address: address,
    entry: entry,
    crossStreet: crossStreet,
    latitude: latitude,
    longitude: longitude,
    accuracyMeters: accuracyMeters,
  );

  /// The human-readable body handed to 911 / a trusted contact: the place,
  /// its indoor directions, and — when captured — the exact GPS fix and a map
  /// link. Safe to send over SMS or a share sheet.
  String toEmergencyText() {
    final StringBuffer b = StringBuffer('Emergency — I need help.')
      ..write('\n')
      ..write(label);
    if (address != null) {
      b.write('\n$address');
    }
    if (entry != null) {
      b.write('\nEntry: $entry');
    }
    if (crossStreet != null) {
      b.write('\nCross street: $crossStreet');
    }
    if (hasFix) {
      b.write(
        '\nGPS: ${latitude!.toStringAsFixed(5)}, '
        '${longitude!.toStringAsFixed(5)}',
      );
      if (accuracyMeters != null) {
        b.write(' (±${accuracyMeters!.round()} m)');
      }
      b.write('\n$mapsUrl');
    }
    return b.toString();
  }

  @override
  bool operator ==(final Object other) =>
      other is DispatchLocation &&
      other.label == label &&
      other.address == address &&
      other.entry == entry &&
      other.crossStreet == crossStreet &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.accuracyMeters == accuracyMeters;

  @override
  int get hashCode => Object.hash(
    label,
    address,
    entry,
    crossStreet,
    latitude,
    longitude,
    accuracyMeters,
  );

  @override
  String toString() => 'DispatchLocation($label)';
}

/// Outcome of a dispatch call. [ok] lets the cubit reflect success/failure
/// (e.g. record whether the provider actually accepted the request) without
/// coupling to any provider's error model; [detail] carries an optional
/// human-readable note for logs/ledger.
@immutable
class DispatchResult {
  const DispatchResult({required this.ok, this.detail});

  const DispatchResult.success([this.detail]) : ok = true;

  const DispatchResult.failure([this.detail]) : ok = false;

  final bool ok;
  final String? detail;

  @override
  String toString() => 'DispatchResult(ok: $ok, detail: $detail)';
}

/// The emergency-dispatch seam (Neighbor 911 / SOS — spec 06 §2).
///
/// [SafetyCubit] talks only to this interface, never to a concrete provider,
/// so the app runs against [StubDispatchService] with no contracted vendor and
/// a real provider (Noonlight, RapidSOS, …) can be dropped in later without
/// touching the cubit or the SOS UI. Every method is async and returns a
/// [DispatchResult] so the caller can log/ledger the outcome.
abstract class DispatchService {
  /// Raise the SOS alarm. [quiet] distinguishes the silent "Alert Neighbor 911
  /// quietly" path from an overt "Call 911" (spec 06 §2.1).
  Future<DispatchResult> raiseAlert({
    required final bool quiet,
    final DispatchLocation? location,
  });

  /// Deliver the precomposed text-to-911. The user has already tapped Send
  /// (spec 06 §2.2) — this hands the message + location to the provider.
  Future<DispatchResult> sendText911(final DispatchLocation? location);

  /// Tell responders (and the 911 dispatcher, if texted) it was a false alarm
  /// and the user is safe (spec 06 §2.5).
  Future<DispatchResult> standDown();

  /// Send a linked trusted contact a critical alert. [event] names the trigger
  /// (e.g. `alarm`) so the provider can tailor the message (spec 07 §4.22).
  Future<DispatchResult> notifyTrustedContact({
    required final String event,
    final DispatchLocation? location,
  });

  /// Send the trusted contact an all-clear after a stand-down (spec 06 §2.5).
  Future<DispatchResult> allClearTrustedContact();
}
