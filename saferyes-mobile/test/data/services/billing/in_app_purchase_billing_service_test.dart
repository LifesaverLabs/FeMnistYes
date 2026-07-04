// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'package:saferyes/data/services/billing/billing_service.dart';
import 'package:saferyes/data/services/billing/in_app_purchase_billing_service.dart';
import 'package:saferyes/domain/common.dart';

void main() {
  late _FakeIapPlatform fake;
  late InAppPurchaseBillingService service;

  setUp(() {
    // A non-store target platform so InAppPurchase.instance keeps our fake
    // instead of auto-registering the real Android/iOS platform.
    debugDefaultTargetPlatformOverride = TargetPlatform.fuchsia;
    fake = _FakeIapPlatform();
    InAppPurchasePlatform.instance = fake;
    service = InAppPurchaseBillingService(
      iap: InAppPurchase.instance,
      restoreSettle: const Duration(milliseconds: 20),
    );
  });

  tearDown(() async {
    await service.dispose();
    debugDefaultTargetPlatformOverride = null;
  });

  test(
    'a granted purchase flips the entitlement and finishes the txn',
    () async {
      fake.buyOutcome = PurchaseStatus.purchased;
      final BillingPurchase result = await service.purchase(
        BillingProductIds.plusAnnual,
      );

      expect(result.isSuccess, isTrue);
      expect(result.entitlement.active, isTrue);
      expect(result.entitlement.cycle, BillCycle.annual);
      expect(result.entitlement.productId, BillingProductIds.plusAnnual);
      expect(
        fake.completed,
        isNotEmpty,
        reason: 'transaction must be completed',
      );
      expect((await service.currentEntitlement()).active, isTrue);
    },
  );

  test('a cancelled purchase does NOT grant entitlement', () async {
    fake.buyOutcome = PurchaseStatus.canceled;
    final BillingPurchase result = await service.purchase(
      BillingProductIds.plusMonthly,
    );

    expect(result.status, BillingPurchaseStatus.cancelled);
    expect(result.isSuccess, isFalse);
    expect((await service.currentEntitlement()).active, isFalse);
  });

  test('a store error does NOT grant entitlement', () async {
    fake.buyOutcome = PurchaseStatus.error;
    final BillingPurchase result = await service.purchase(
      BillingProductIds.plusAnnual,
    );

    expect(result.status, BillingPurchaseStatus.error);
    expect(result.isSuccess, isFalse);
    expect((await service.currentEntitlement()).active, isFalse);
  });

  test('an unknown product id errors without touching the store', () async {
    final BillingPurchase result = await service.purchase('not_a_product');
    expect(result.status, BillingPurchaseStatus.error);
    expect(fake.queried, isFalse);
  });

  test('an unavailable store errors', () async {
    fake.available = false;
    final BillingPurchase result = await service.purchase(
      BillingProductIds.plusAnnual,
    );
    expect(result.status, BillingPurchaseStatus.error);
  });

  test('a product missing from the store errors', () async {
    fake.known = const <String>{}; // store has no configured products
    final BillingPurchase result = await service.purchase(
      BillingProductIds.plusAnnual,
    );
    expect(result.status, BillingPurchaseStatus.error);
  });

  test('restore returns the restored subscription', () async {
    fake.restoreItems = <PurchaseDetails>[
      _details(BillingProductIds.plusMonthly, PurchaseStatus.restored),
    ];
    final BillingPurchase? result = await service.restore();

    expect(result, isNotNull);
    expect(result!.isSuccess, isTrue);
    expect(result.entitlement.cycle, BillCycle.monthly);
    expect((await service.currentEntitlement()).active, isTrue);
  });

  test('restore with nothing to restore returns null', () async {
    final BillingPurchase? result = await service.restore();
    expect(result, isNull);
  });

  test('cancel clears the entitlement', () async {
    fake.buyOutcome = PurchaseStatus.purchased;
    await service.purchase(BillingProductIds.plusAnnual);
    expect((await service.currentEntitlement()).active, isTrue);

    await service.cancel();
    expect((await service.currentEntitlement()).active, isFalse);
  });
}

PurchaseDetails _details(final String id, final PurchaseStatus status) =>
    PurchaseDetails(
      productID: id,
      status: status,
      transactionDate: null,
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: '',
        source: 'test',
      ),
    )..pendingCompletePurchase = true;

class _FakeIapPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements InAppPurchasePlatform {
  final StreamController<List<PurchaseDetails>> _controller =
      StreamController<List<PurchaseDetails>>.broadcast();

  bool available = true;
  Set<String> known = BillingProductIds.all;
  PurchaseStatus? buyOutcome;
  List<PurchaseDetails> restoreItems = <PurchaseDetails>[];
  final List<PurchaseDetails> completed = <PurchaseDetails>[];
  bool queried = false;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _controller.stream;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    final Set<String> identifiers,
  ) async {
    queried = true;
    return ProductDetailsResponse(
      productDetails: <ProductDetails>[
        for (final String id in identifiers)
          if (known.contains(id))
            ProductDetails(
              id: id,
              title: id,
              description: id,
              price: r'$1',
              rawPrice: 1,
              currencyCode: 'USD',
            ),
      ],
      notFoundIDs: <String>[
        for (final String id in identifiers)
          if (!known.contains(id)) id,
      ],
    );
  }

  @override
  Future<bool> buyNonConsumable({
    required final PurchaseParam purchaseParam,
  }) async {
    final PurchaseStatus? outcome = buyOutcome;
    if (outcome != null) {
      scheduleMicrotask(
        () => _controller.add(<PurchaseDetails>[
          _details(purchaseParam.productDetails.id, outcome),
        ]),
      );
    }
    return true;
  }

  @override
  Future<void> restorePurchases({final String? applicationUserName}) async {
    if (restoreItems.isNotEmpty) {
      scheduleMicrotask(() => _controller.add(restoreItems));
    }
  }

  @override
  Future<void> completePurchase(final PurchaseDetails purchase) async =>
      completed.add(purchase);
}
