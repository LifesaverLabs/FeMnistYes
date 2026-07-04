// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/services/billing/billing_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';

import '../../../data/services/billing/fake_billing_service.dart';

void main() {
  final DateTime now = DateTime(2026, 7, 3);

  PartnershipCubit build(
    final FakeBillingService billing, {
    final Scenario scenario = Scenario.newUser,
  }) => PartnershipCubit(
    scenario: scenario,
    clock: FixedClock(now),
    billing: billing,
  );

  group('purchase gates the plan', () {
    test(
      'startTrialAsPrimary: a successful purchase flips to primary + trial',
      () async {
        final FakeBillingService billing = FakeBillingService();
        final PartnershipCubit c = build(billing);
        expect(c.state.plan, PlanRole.none);

        await c.startTrialAsPrimary();

        expect(c.state.plan, PlanRole.primary);
        expect(c.state.trialActive, isTrue);
        // Bought the annual product (default cadence).
        expect(
          billing.calls,
          contains('purchase:${BillingProductIds.plusAnnual}'),
        );
      },
    );

    test(
      'startTrialAsPrimary: a cancelled purchase does NOT flip the plan',
      () async {
        final FakeBillingService billing = FakeBillingService()
          ..next = const BillingPurchase.cancelled();
        final PartnershipCubit c = build(billing);

        await c.startTrialAsPrimary();

        expect(
          c.state.plan,
          PlanRole.none,
          reason: 'no charge ⇒ no plan change',
        );
        expect(c.state.trialActive, isFalse);
      },
    );

    test(
      'startTrialAsPrimary: a failed purchase does NOT flip the plan',
      () async {
        final FakeBillingService billing = FakeBillingService()
          ..next = const BillingPurchase.error('declined');
        final PartnershipCubit c = build(billing);

        await c.startTrialAsPrimary();

        expect(c.state.plan, PlanRole.none);
        expect(c.state.trialActive, isFalse);
      },
    );

    test(
      'planStartOwn: success flips a lapsed plan to primary (no trial)',
      () async {
        final FakeBillingService billing = FakeBillingService();
        final PartnershipCubit c = build(billing, scenario: Scenario.covered)
          ..unlink(); // secondary → lapsed
        expect(c.state.plan, PlanRole.lapsed);

        await c.planStartOwn();

        expect(c.state.plan, PlanRole.primary);
        expect(c.state.trialActive, isFalse);
      },
    );

    test('planStartOwn: a cancelled purchase leaves the plan lapsed', () async {
      final FakeBillingService billing = FakeBillingService()
        ..next = const BillingPurchase.cancelled();
      final PartnershipCubit c = build(billing, scenario: Scenario.covered)
        ..unlink();
      expect(c.state.plan, PlanRole.lapsed);

      await c.planStartOwn();

      expect(c.state.plan, PlanRole.lapsed);
    });
  });

  group('cadence switch is a gated purchase', () {
    test(
      'a successful switch changes the cadence from the entitlement',
      () async {
        final FakeBillingService billing = FakeBillingService();
        final PartnershipCubit c = build(
          billing,
          scenario: Scenario.subscriber,
        );
        expect(c.state.billCycle, BillCycle.annual);

        await c.billSetMonthly();
        expect(c.state.billCycle, BillCycle.monthly);
        expect(
          billing.calls,
          contains('purchase:${BillingProductIds.plusMonthly}'),
        );
      },
    );

    test('a cancelled switch keeps the current cadence AND trial', () async {
      final FakeBillingService billing = FakeBillingService();
      final PartnershipCubit c = build(billing);
      await c.startTrialAsPrimary(); // primary, trial, annual
      expect(c.state.trialActive, isTrue);
      expect(c.state.billCycle, BillCycle.annual);

      billing.next = const BillingPurchase.cancelled();
      await c.billSetMonthly();

      expect(
        c.state.billCycle,
        BillCycle.annual,
        reason: 'switch was cancelled',
      );
      expect(c.state.trialActive, isTrue, reason: 'switch never ends a trial');
      expect(c.state.plan, PlanRole.primary);
    });
  });

  group('becomeSecondary', () {
    test('relinquishes billing and becomes covered (no purchase)', () async {
      final FakeBillingService billing = FakeBillingService();
      final PartnershipCubit c = build(billing);

      await c.becomeSecondary();

      expect(c.state.plan, PlanRole.secondary);
      expect(billing.calls, contains('cancel'));
      expect(
        billing.calls.where((final s) => s.startsWith('purchase')),
        isEmpty,
        reason: 'the partner pays — this device buys nothing',
      );
    });
  });

  group('default billing (no injection)', () {
    test('the default StubBillingService grants immediately', () async {
      final PartnershipCubit c = PartnershipCubit(
        scenario: Scenario.newUser,
        clock: FixedClock(now),
      );
      await c.startTrialAsPrimary();
      expect(c.state.plan, PlanRole.primary);
      expect(c.state.trialActive, isTrue);
    });
  });
}
