// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/billing/billing_service.dart';
import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart'
    show PartnershipCubit;

/// Local, no-store [BillingService]. It grants entitlement in-memory the
/// instant [purchase] is called, so the full plan/trial/billing flow stays
/// exercisable (and testable) without a store account or platform channels.
///
/// It deliberately performs **no** platform I/O: this stub is the default
/// service injected into every [PartnershipCubit], including the ones built in
/// widget/unit tests, so touching StoreKit / Play Billing here would break
/// headless tests. A real integration swaps this for an `in_app_purchase`-backed
/// service (see MANDATORY_INTEGRATION_SETUP §5).
///
/// Behaviour: a [purchase] of a known product id succeeds and records the
/// granted entitlement; an unknown id yields a [BillingPurchase.error].
/// [restore] replays the recorded entitlement (null when nothing was bought),
/// [currentEntitlement] reports it, and [cancel] clears it.
class StubBillingService implements BillingService {
  StubBillingService({this.onCall});

  /// Optional side-channel invoked with each method name (e.g. to log).
  final void Function(String method)? onCall;

  BillingEntitlement _entitlement = const BillingEntitlement.none();

  /// The entitlement the stub currently holds (handy for tests/debugging).
  BillingEntitlement get entitlement => _entitlement;

  @override
  Future<BillingPurchase> purchase(final String productId) async {
    onCall?.call('purchase');
    final BillCycle? cycle = BillingProductIds.cycleOf(productId);
    if (cycle == null) {
      return BillingPurchase.error('stub: unknown product $productId');
    }
    _entitlement = BillingEntitlement(
      active: true,
      productId: productId,
      cycle: cycle,
    );
    return BillingPurchase.success(_entitlement, 'stub: purchased $productId');
  }

  @override
  Future<BillingPurchase?> restore() async {
    onCall?.call('restore');
    if (!_entitlement.active) {
      return null;
    }
    return BillingPurchase.success(_entitlement, 'stub: restored');
  }

  @override
  Future<BillingEntitlement> currentEntitlement() async {
    onCall?.call('currentEntitlement');
    return _entitlement;
  }

  @override
  Future<void> cancel() async {
    onCall?.call('cancel');
    _entitlement = const BillingEntitlement.none();
  }
}
