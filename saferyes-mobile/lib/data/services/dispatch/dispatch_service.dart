// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:meta/meta.dart';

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

  const DispatchResult.success([final String? detail])
    : ok = true,
      detail = detail;

  const DispatchResult.failure([final String? detail])
    : ok = false,
      detail = detail;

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
