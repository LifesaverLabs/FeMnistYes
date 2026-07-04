// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/sync/state_sync_handler.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/cubit/sti_state.dart';

/// Delivers the "your partner booked an STI test" heads-up (APP-316).
///
/// You each track your OWN test. When your appointment is booked AND you tap
/// "tell partner" (`told` flips on), your date + place are broadcast over
/// couple-sync (BLE when near, the encrypted cloud relay when apart); the
/// partner records it as their [StiState.partnerAppointment]. Because the
/// snapshot reads your own `appointment` while [apply] sets the *partner's*
/// field, an inbound update never echoes back.
class StiAppointmentSyncHandler extends StateSyncHandler<StiState> {
  StiAppointmentSyncHandler(this._cubit)
    : super(_cubit.stream, () => _cubit.state);

  static const String kType = 'sti_appointment';

  final StiCubit _cubit;

  @override
  String get type => kType;

  @override
  Map<String, Object?>? snapshot(final StiState state) {
    final Appointment? appointment = state.appointment;
    if (appointment == null || !appointment.booked || !appointment.told) {
      return null; // Nothing to share until it's booked AND you tell them.
    }
    return <String, Object?>{
      'place': appointment.place,
      'date': appointment.date,
    };
  }

  @override
  void apply(final Map<String, Object?> payload) {
    final Object? place = payload['place'];
    final Object? date = payload['date'];
    if (place is! String || date is! String) {
      return;
    }
    _cubit.applyRemotePartnerAppointment(
      Appointment(booked: true, place: place, date: date, told: true),
    );
  }
}
