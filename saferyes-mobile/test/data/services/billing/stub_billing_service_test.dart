// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/billing/billing_service.dart';
import 'package:saferyes/data/services/billing/stub_billing_service.dart';
import 'package:saferyes/domain/common.dart';

void main() {
  group('BillingProductIds', () {
    test('maps product ids to cycles and back', () {
      expect(
        BillingProductIds.cycleOf(BillingProductIds.plusAnnual),
        BillCycle.annual,
      );
      expect(
        BillingProductIds.cycleOf(BillingProductIds.plusMonthly),
        BillCycle.monthly,
      );
      expect(BillingProductIds.cycleOf('nope'), isNull);
      expect(
        BillingProductIds.forCycle(BillCycle.annual),
        BillingProductIds.plusAnnual,
      );
      expect(
        BillingProductIds.forCycle(BillCycle.monthly),
        BillingProductIds.plusMonthly,
      );
    });
  });

  group('StubBillingService', () {
    test('purchase grants an active entitlement for a known product', () async {
      final StubBillingService svc = StubBillingService();
      final BillingPurchase p = await svc.purchase(
        BillingProductIds.plusAnnual,
      );
      expect(p.isSuccess, isTrue);
      expect(p.entitlement.active, isTrue);
      expect(p.entitlement.cycle, BillCycle.annual);
      expect(p.entitlement.productId, BillingProductIds.plusAnnual);
      expect((await svc.currentEntitlement()).active, isTrue);
    });

    test('purchase of an unknown product errors and grants nothing', () async {
      final StubBillingService svc = StubBillingService();
      final BillingPurchase p = await svc.purchase('bogus');
      expect(p.status, BillingPurchaseStatus.error);
      expect(p.isSuccess, isFalse);
      expect((await svc.currentEntitlement()).active, isFalse);
    });

    test(
      'restore replays the last purchase, null when nothing bought',
      () async {
        final StubBillingService svc = StubBillingService();
        expect(await svc.restore(), isNull);
        await svc.purchase(BillingProductIds.plusMonthly);
        final BillingPurchase? r = await svc.restore();
        expect(r, isNotNull);
        expect(r!.entitlement.cycle, BillCycle.monthly);
      },
    );

    test('cancel clears the entitlement', () async {
      final StubBillingService svc = StubBillingService();
      await svc.purchase(BillingProductIds.plusAnnual);
      await svc.cancel();
      expect((await svc.currentEntitlement()).active, isFalse);
      expect(await svc.restore(), isNull);
    });
  });
}
