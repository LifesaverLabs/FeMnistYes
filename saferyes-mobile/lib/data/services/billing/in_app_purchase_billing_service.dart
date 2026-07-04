// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'package:saferyes/data/services/billing/billing_service.dart';
import 'package:saferyes/data/services/billing/stub_billing_service.dart'
    show StubBillingService;
import 'package:saferyes/domain/common.dart';

/// A real [BillingService] over StoreKit 2 (iOS) / Play Billing (Android) via
/// the `in_app_purchase` plugin. Drop-in for [StubBillingService]: inject it at
/// the composition root (`PartnershipCubit(billing: InAppPurchaseBillingService())`)
/// once the `saferyes_plus_annual` / `saferyes_plus_monthly` products exist in
/// App Store Connect / Google Play Console (MANDATORY_INTEGRATION_SETUP §5).
///
/// The plugin is stream-based (you kick off a purchase, then results arrive on
/// [InAppPurchase.purchaseStream]); this service bridges that to the awaitable
/// [BillingService] contract, keeps the couple's [BillingEntitlement] in sync,
/// and always finishes transactions with [InAppPurchase.completePurchase].
///
/// NOTE: for real money you should also verify [PurchaseDetails.verificationData]
/// server-side before trusting a `purchased`/`restored` event — wire that into
/// [_isEntitling] where indicated.
class InAppPurchaseBillingService implements BillingService {
  InAppPurchaseBillingService({
    final InAppPurchase? iap,
    final Duration restoreSettle = const Duration(milliseconds: 800),
  }) : _iap = iap ?? InAppPurchase.instance,
       _restoreSettle = restoreSettle {
    _subscription = _iap.purchaseStream.listen(
      _onPurchasesUpdated,
      onError: (final Object _) {
        // Stream errors surface per-purchase as PurchaseStatus.error; a stream
        // failure just leaves any pending purchase to time out on the caller.
      },
    );
  }

  final InAppPurchase _iap;
  final Duration _restoreSettle;
  late final StreamSubscription<List<PurchaseDetails>> _subscription;

  BillingEntitlement _entitlement = const BillingEntitlement.none();
  final Map<String, Completer<BillingPurchase>> _pending =
      <String, Completer<BillingPurchase>>{};

  /// Stops listening to the store. The service is an app-lifetime singleton, so
  /// this is only needed if it is ever replaced.
  Future<void> dispose() => _subscription.cancel();

  @override
  Future<BillingPurchase> purchase(final String productId) async {
    if (BillingProductIds.cycleOf(productId) == null) {
      return BillingPurchase.error('unknown product $productId');
    }
    if (!await _iap.isAvailable()) {
      return const BillingPurchase.error('store unavailable');
    }
    final ProductDetailsResponse response = await _iap.queryProductDetails(
      <String>{productId},
    );
    ProductDetails? product;
    for (final ProductDetails candidate in response.productDetails) {
      if (candidate.id == productId) {
        product = candidate;
        break;
      }
    }
    if (product == null) {
      return BillingPurchase.error(
        'product not configured in store: $productId',
      );
    }

    final Completer<BillingPurchase> completer = Completer<BillingPurchase>();
    _pending[productId] = completer;
    try {
      // Auto-renewing subscriptions are bought as non-consumables.
      await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } on Object catch (error) {
      _pending.remove(productId);
      return BillingPurchase.error('purchase failed: $error');
    }
    return completer.future;
  }

  @override
  Future<BillingPurchase?> restore() async {
    if (!await _iap.isAvailable()) {
      return null;
    }
    await _iap.restorePurchases();
    // Restored purchases arrive asynchronously on the stream; give them a beat
    // to land and update the entitlement.
    await Future<void>.delayed(_restoreSettle);
    if (_entitlement.active) {
      return BillingPurchase.success(_entitlement, 'store: restored');
    }
    return null;
  }

  @override
  Future<BillingEntitlement> currentEntitlement() async => _entitlement;

  @override
  Future<void> cancel() async {
    // Real stores manage cancellation out of band (iOS/Android Settings →
    // Subscriptions); this clears the app's view so the partner can take over.
    _entitlement = const BillingEntitlement.none();
  }

  // ── Store stream ─────────────────────────────────────────────────────────

  Future<void> _onPurchasesUpdated(
    final List<PurchaseDetails> purchases,
  ) async {
    for (final PurchaseDetails purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          continue; // still in flight — wait for a terminal update
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (_isEntitling(purchase)) {
            final BillCycle? cycle = BillingProductIds.cycleOf(
              purchase.productID,
            );
            if (cycle != null) {
              _entitlement = BillingEntitlement(
                active: true,
                productId: purchase.productID,
                cycle: cycle,
              );
            }
            _resolve(
              purchase.productID,
              BillingPurchase.success(
                _entitlement,
                'store: ${purchase.status.name}',
              ),
            );
          } else {
            _resolve(
              purchase.productID,
              const BillingPurchase.error('store: verification failed'),
            );
          }
        case PurchaseStatus.error:
          _resolve(
            purchase.productID,
            BillingPurchase.error(purchase.error?.message ?? 'store error'),
          );
        case PurchaseStatus.canceled:
          _resolve(
            purchase.productID,
            const BillingPurchase.cancelled('store: canceled'),
          );
      }
      // Always finish the transaction so the store stops re-delivering it.
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  /// Whether a purchased/restored event should grant entitlement. Today it
  /// trusts the store's status; a production build should additionally verify
  /// [PurchaseDetails.verificationData] with a server before returning true.
  bool _isEntitling(final PurchaseDetails purchase) =>
      BillingProductIds.cycleOf(purchase.productID) != null;

  void _resolve(final String productId, final BillingPurchase result) {
    final Completer<BillingPurchase>? completer = _pending.remove(productId);
    if (completer != null && !completer.isCompleted) {
      completer.complete(result);
    }
  }
}
