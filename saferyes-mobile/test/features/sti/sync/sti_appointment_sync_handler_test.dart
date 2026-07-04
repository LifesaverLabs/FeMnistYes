// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/cubit/sti_state.dart';
import 'package:saferyes/features/sti/sync/sti_appointment_sync_handler.dart';

void main() {
  group('StiAppointmentSyncHandler', () {
    late StiCubit cubit;
    late StiAppointmentSyncHandler handler;

    setUp(() {
      cubit = StiCubit();
      handler = StiAppointmentSyncHandler(cubit);
    });

    tearDown(() => cubit.close());

    test('snapshot: nothing until the test is booked AND told', () {
      expect(handler.snapshot(const StiState()), isNull);
      expect(
        handler.snapshot(
          const StiState(
            appointment: Appointment(
              booked: true,
              place: 'Clinic',
              date: 'Apr 18',
              told: false,
            ),
          ),
        ),
        isNull,
        reason: 'booked but not told → not shared yet',
      );
      expect(
        handler.snapshot(
          const StiState(
            appointment: Appointment(
              booked: true,
              place: 'Clinic',
              date: 'Apr 18',
              told: true,
            ),
          ),
        ),
        <String, Object?>{'place': 'Clinic', 'date': 'Apr 18'},
      );
    });

    test('apply records the partner appointment (booked + told)', () {
      handler.apply(<String, Object?>{'place': 'Downtown Lab', 'date': 'May 2'});
      final Appointment? partner = cubit.state.partnerAppointment;
      expect(partner, isNotNull);
      expect(partner!.date, 'May 2');
      expect(partner.place, 'Downtown Lab');
      expect(partner.booked, isTrue);
      // Your own appointment is untouched — you each track your own test.
      expect(cubit.state.appointment, isNull);
    });

    test('a malformed payload is ignored', () {
      handler.apply(<String, Object?>{'place': 123, 'date': 'May 2'});
      expect(cubit.state.partnerAppointment, isNull);
    });
  });
}
