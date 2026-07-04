// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:meta/meta.dart';
import 'package:saferyes/data/services/billing/stub_billing_service.dart'
    show StubBillingService;

import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart'
    show PartnershipCubit;

/// The App Store / Play subscription product ids for Safer Yes Plus (spec 07
/// §4.21, MANDATORY_INTEGRATION_SETUP §5). A couple needs exactly one active
/// subscription (either cadence) to cover both partners.
///
/// These string ids are the contract with the store: they must match the
/// product ids configured in App Store Connect / Google Play Console. A real
/// [BillingService] resolves them to `ProductDetails` and derives the displayed
/// price from the store's product metadata (never hard-codes it).
// A deliberate namespace for the product-id constants + their lookup helpers
// (same idiom as SyColors).
// ignore: avoid_classes_with_only_static_members
abstract final class BillingProductIds {
  /// Annual Safer Yes Plus subscription ($18 / year today).
  static const String plusAnnual = 'saferyes_plus_annual';

  /// Monthly Safer Yes Plus subscription ($3 / month today).
  static const String plusMonthly = 'saferyes_plus_monthly';

  /// Both purchasable product ids.
  static const Set<String> all = <String>{plusAnnual, plusMonthly};

  /// The [BillCycle] a product id represents, or null if unrecognised.
  static BillCycle? cycleOf(final String productId) => switch (productId) {
    plusAnnual => BillCycle.annual,
    plusMonthly => BillCycle.monthly,
    _ => null,
  };

  /// The product id for a billing cadence.
  static String forCycle(final BillCycle cycle) => switch (cycle) {
    BillCycle.annual => plusAnnual,
    BillCycle.monthly => plusMonthly,
  };
}

/// The couple's current subscription entitlement — the source of truth the
/// [BillingService] reports and the app reflects into plan state.
///
/// [active] is the only gate that matters for access; [productId] / [cycle]
/// describe which subscription is granting it (null when [active] is false).
@immutable
class BillingEntitlement {
  const BillingEntitlement({required this.active, this.productId, this.cycle});

  /// No entitlement — the default before any purchase / after a cancel.
  const BillingEntitlement.none()
    : active = false,
      productId = null,
      cycle = null;

  /// Whether a Safer Yes Plus subscription is currently active.
  final bool active;

  /// The granting product id, when [active].
  final String? productId;

  /// The granting billing cadence, when [active].
  final BillCycle? cycle;

  @override
  bool operator ==(final Object other) =>
      other is BillingEntitlement &&
      other.active == active &&
      other.productId == productId &&
      other.cycle == cycle;

  @override
  int get hashCode => Object.hash(active, productId, cycle);

  @override
  String toString() =>
      'BillingEntitlement(active: $active, productId: $productId, cycle: $cycle)';
}

/// How a purchase / restore attempt resolved.
enum BillingPurchaseStatus {
  /// The store granted (or restored) the entitlement.
  success,

  /// The user backed out of the store sheet — no charge, no change.
  cancelled,

  /// The store reported a failure (network, declined, unknown product, …).
  error,
}

/// The outcome of a [BillingService.purchase] / [BillingService.restore] call.
///
/// The caller must only apply plan changes when [isSuccess] — a
/// [BillingPurchase.cancelled] or [BillingPurchase.error] result carries a
/// [BillingEntitlement.none] so a dropped/failed
/// purchase never flips the plan.
@immutable
class BillingPurchase {
  const BillingPurchase({
    required this.status,
    required this.entitlement,
    this.detail,
  });

  /// A granted purchase carrying the resulting [entitlement].
  const BillingPurchase.success(this.entitlement, [this.detail])
    : status = BillingPurchaseStatus.success;

  /// The user cancelled the store sheet.
  const BillingPurchase.cancelled([this.detail])
    : status = BillingPurchaseStatus.cancelled,
      entitlement = const BillingEntitlement.none();

  /// The store reported an error.
  const BillingPurchase.error([this.detail])
    : status = BillingPurchaseStatus.error,
      entitlement = const BillingEntitlement.none();

  final BillingPurchaseStatus status;

  /// The entitlement granted by a [BillingPurchase.success];
  /// [BillingEntitlement.none] otherwise.
  final BillingEntitlement entitlement;

  /// Optional human-readable note for logs/ledger.
  final String? detail;

  /// True only when the store granted an active entitlement.
  bool get isSuccess =>
      status == BillingPurchaseStatus.success && entitlement.active;

  @override
  String toString() =>
      'BillingPurchase(status: $status, entitlement: $entitlement, '
      'detail: $detail)';
}

/// The subscription-billing seam (App Store / Play — spec 07 §4.21).
///
/// [PartnershipCubit] talks only to this interface, never to a store SDK, so
/// the app runs against [StubBillingService] with no store account and a real
/// StoreKit 2 / Play Billing integration (`in_app_purchase`) can be dropped in
/// later without touching the cubit or the plan/billing UI. Every method is
/// async and reports a [BillingPurchase] / [BillingEntitlement] so the caller
/// can gate plan state on the store's answer.
abstract class BillingService {
  /// Present the store purchase sheet for [productId] (one of
  /// [BillingProductIds]). A [BillingPurchase.success] grants the couple
  /// entitlement; a cancel/error leaves the plan untouched.
  Future<BillingPurchase> purchase(final String productId);

  /// Restore a previously-purchased subscription (e.g. a reinstall or new
  /// device). Returns the restored [BillingPurchase], or null when the store
  /// has nothing to restore for this account.
  Future<BillingPurchase?> restore();

  /// The couple's current entitlement as the store sees it right now.
  Future<BillingEntitlement> currentEntitlement();

  /// Relinquish the local entitlement (the partner is now covering the couple,
  /// or the user is stepping down). Real stores manage cancellation out of band
  /// (Settings → Subscriptions); this clears the app's view of it.
  Future<void> cancel();
}
