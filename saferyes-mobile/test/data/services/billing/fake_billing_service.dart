// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/billing/billing_service.dart';

/// A configurable [BillingService] fake for unit tests: it returns whatever
/// [next] outcome is set (default: a successful purchase for known products,
/// like the real stub) and records every call in [calls].
class FakeBillingService implements BillingService {
  FakeBillingService();

  /// Force the next (and subsequent) [purchase] outcome. When null, the fake
  /// behaves like the stub: a known product succeeds, an unknown one errors.
  BillingPurchase? next;

  /// Method names invoked, in order.
  final List<String> calls = <String>[];

  BillingEntitlement _entitlement = const BillingEntitlement.none();

  @override
  Future<BillingPurchase> purchase(final String productId) async {
    calls.add('purchase:$productId');
    final BillingPurchase? forced = next;
    if (forced != null) {
      if (forced.isSuccess) {
        _entitlement = forced.entitlement;
      }
      return forced;
    }
    final cycle = BillingProductIds.cycleOf(productId);
    if (cycle == null) {
      return BillingPurchase.error('unknown $productId');
    }
    _entitlement = BillingEntitlement(
      active: true,
      productId: productId,
      cycle: cycle,
    );
    return BillingPurchase.success(_entitlement);
  }

  @override
  Future<BillingPurchase?> restore() async {
    calls.add('restore');
    return _entitlement.active
        ? BillingPurchase.success(_entitlement)
        : null;
  }

  @override
  Future<BillingEntitlement> currentEntitlement() async {
    calls.add('currentEntitlement');
    return _entitlement;
  }

  @override
  Future<void> cancel() async {
    calls.add('cancel');
    _entitlement = const BillingEntitlement.none();
  }
}
