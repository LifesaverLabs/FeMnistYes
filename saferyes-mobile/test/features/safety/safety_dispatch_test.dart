// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/services/dispatch/dispatch_service.dart';
import 'package:saferyes/data/services/dispatch/location_provider.dart';
import 'package:saferyes/data/services/dispatch/stub_dispatch_service.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';

/// A [LocationProvider] that always returns the same (possibly null) fix.
class _FixedLocationProvider implements LocationProvider {
  const _FixedLocationProvider(this.fix);

  final GpsFix? fix;

  @override
  Future<GpsFix?> currentFix() async => fix;
}

/// A [DispatchService] whose every call fails — for asserting the cubit records
/// `dispatched: false` in the ledger.
class _FailingDispatchService implements DispatchService {
  @override
  Future<DispatchResult> raiseAlert({
    required final bool quiet,
    final DispatchLocation? location,
  }) async => const DispatchResult.failure();

  @override
  Future<DispatchResult> sendText911(final DispatchLocation? location) async =>
      const DispatchResult.failure();

  @override
  Future<DispatchResult> standDown() async => const DispatchResult.failure();

  @override
  Future<DispatchResult> notifyTrustedContact({
    required final String event,
    final DispatchLocation? location,
  }) async => const DispatchResult.failure();

  @override
  Future<DispatchResult> allClearTrustedContact() async =>
      const DispatchResult.failure();
}

void main() {
  late StubDispatchService dispatch;
  late AuditLedger ledger;
  late InMemoryLedgerStore ledgerStore;

  SafetyCubit build() => SafetyCubit(dispatch: dispatch, ledger: ledger);

  setUp(() {
    dispatch = StubDispatchService();
    ledgerStore = InMemoryLedgerStore();
    ledger = AuditLedger(store: ledgerStore);
  });

  group('SOS actions route through the DispatchService (spec 06 §2)', () {
    test(
      'sosQuiet raises a quiet alarm and appends a sosRaised entry',
      () async {
        final cubit = build();
        await cubit.sosQuiet();

        expect(cubit.state.sos, 2);
        expect(dispatch.calls.single.method, 'raiseAlert');
        expect(dispatch.calls.single.quiet, isTrue);

        final records = await ledgerStore.all();
        expect(records.single.type, AuditEventType.sosRaised);
        expect(records.single.payload['quiet'], isTrue);
        expect(records.single.payload['dispatched'], isTrue);
        expect(records.single.payload['trustedContactNotified'], isFalse);
      },
    );

    test('sosCall911 raises an overt (non-quiet) alarm', () async {
      final cubit = build();
      await cubit.sosCall911();

      expect(cubit.state.sos, 2);
      expect(dispatch.calls.single.method, 'raiseAlert');
      expect(dispatch.calls.single.quiet, isFalse);

      final records = await ledgerStore.all();
      expect(records.single.type, AuditEventType.sosRaised);
      expect(records.single.payload['quiet'], isFalse);
    });

    test(
      'sosSend delivers the 911 text and appends a text-sent entry',
      () async {
        final cubit = build();
        await cubit.sosSend(location: const DispatchLocation(label: 'Home'));

        expect(cubit.state.sos, 3);
        expect(dispatch.calls.single.method, 'sendText911');
        expect(
          dispatch.calls.single.location,
          const DispatchLocation(label: 'Home'),
        );

        final records = await ledgerStore.all();
        expect(records.single.type, AuditEventType.sosRaised);
        expect(records.single.payload['step'], 'text911Sent');
        expect(records.single.payload['dispatched'], isTrue);
      },
    );

    test(
      'standConfirm stands down dispatch and appends a sosStoodDown entry',
      () async {
        final cubit = build();
        await cubit.standConfirm();

        expect(cubit.state.sos, 5);
        expect(dispatch.calls.single.method, 'standDown');

        final records = await ledgerStore.all();
        expect(records.single.type, AuditEventType.sosStoodDown);
        expect(records.single.payload['dispatched'], isTrue);
        expect(records.single.payload['trustedContactAllClear'], isFalse);
      },
    );
  });

  group('GPS location enrichment (spec 06 §2.1)', () {
    test('a captured fix is laid onto the dispatched place label', () async {
      final cubit = SafetyCubit(
        dispatch: dispatch,
        location: const _FixedLocationProvider(
          GpsFix(latitude: 37.42199, longitude: -122.08405, accuracyMeters: 8),
        ),
      );
      await cubit.sosSend(location: const DispatchLocation(label: 'Home'));

      final DispatchLocation sent = dispatch.calls.single.location!;
      expect(sent.label, 'Home');
      expect(sent.hasFix, isTrue);
      expect(sent.latitude, 37.42199);
      expect(sent.longitude, -122.08405);
      expect(sent.toEmergencyText(), contains('GPS: 37.42199, -122.08405'));
    });

    test('with no fix the place label is dispatched unchanged', () async {
      final cubit = SafetyCubit(
        dispatch: dispatch,
        location: const _FixedLocationProvider(null),
      );
      await cubit.sosQuiet(location: const DispatchLocation(label: 'Home'));

      expect(
        dispatch.calls.single.location,
        const DispatchLocation(label: 'Home'),
      );
    });

    test('the default provider (no injection) captures no fix', () async {
      final cubit = SafetyCubit(dispatch: dispatch);
      await cubit.sosCall911(location: const DispatchLocation(label: 'Home'));

      expect(dispatch.calls.single.location?.hasFix, isFalse);
    });
  });

  group('trusted-contact fan-out (spec 07 §4.22)', () {
    test(
      'a linked contact is critically alerted on raise and all-cleared on stand-down',
      () async {
        final cubit = build()..trustedContactLinkAccepted();
        expect(cubit.state.trustedContactSosShow, isTrue);

        await cubit.sosQuiet();
        expect(dispatch.calls.map((final c) => c.method), [
          'raiseAlert',
          'notifyTrustedContact',
        ]);
        expect(dispatch.calls.last.event, 'alarm');

        final raiseRecord = (await ledgerStore.all()).last;
        expect(raiseRecord.payload['trustedContactNotified'], isTrue);

        await cubit.standConfirm();
        expect(dispatch.calls.map((final c) => c.method).toList(), [
          'raiseAlert',
          'notifyTrustedContact',
          'standDown',
          'allClearTrustedContact',
        ]);

        final standRecord = (await ledgerStore.all()).last;
        expect(standRecord.type, AuditEventType.sosStoodDown);
        expect(standRecord.payload['trustedContactAllClear'], isTrue);
      },
    );

    test(
      'an unconfigured contact is neither alerted nor all-cleared',
      () async {
        final cubit = build();
        await cubit.sosQuiet();
        await cubit.standConfirm();

        expect(
          dispatch.calls.any(
            (final c) =>
                c.method == 'notifyTrustedContact' ||
                c.method == 'allClearTrustedContact',
          ),
          isFalse,
        );
      },
    );
  });

  group('failure is reflected in the ledger', () {
    test(
      'a failing provider records dispatched: false but still advances stage',
      () async {
        final cubit = SafetyCubit(
          dispatch: _FailingDispatchService(),
          ledger: ledger,
        );
        await cubit.sosQuiet();

        expect(cubit.state.sos, 2);
        final records = await ledgerStore.all();
        expect(records.single.type, AuditEventType.sosRaised);
        expect(records.single.payload['dispatched'], isFalse);
      },
    );
  });

  test(
    'with no ledger injected the SOS actions still dispatch (app.dart default)',
    () async {
      final cubit = SafetyCubit(dispatch: dispatch);
      await cubit.sosQuiet();
      expect(dispatch.calls.single.method, 'raiseAlert');
    },
  );

  test('the default dispatch is an inert StubDispatchService', () async {
    // No dispatch injected → construction must still succeed and run in-memory.
    final cubit = SafetyCubit();
    await cubit.sosQuiet();
    expect(cubit.state.sos, 2);
  });
}
