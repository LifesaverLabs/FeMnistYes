// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/sync/state_sync_handler.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_state.dart';

/// Keeps the couple's two-signature ground-rules document in sync across the
/// two phones (spec 07 §4.19 — a change only takes effect once the PARTNER
/// confirms on THEIR phone).
///
/// Payload: `{rules, stamp, awaiting}`.
///
/// Outbound: mid-edit drafts (unsent changes, not yet awaiting) never leave
/// the phone. Once the user taps send, the snapshot goes out with
/// `awaiting: true`; a confirmed steady state goes out with
/// `awaiting: false`.
///
/// Inbound: `awaiting: true` is a PROPOSAL — it is only surfaced via
/// [GroundRulesCubit.applyRemoteProposal] for this user to confirm or
/// decline; it never touches the agreed rules by itself. `awaiting: false`
/// is the confirmed document and is adopted via
/// [GroundRulesCubit.applyRemoteRules] — which is also how the original
/// sender's awaiting flag clears when the partner confirms.
///
/// The transient proposal fields are deliberately EXCLUDED from
/// [snapshot], so surfacing a proposal re-emits an unchanged snapshot and
/// nothing echoes back.
class GroundRulesSyncHandler extends StateSyncHandler<GroundRulesState> {
  GroundRulesSyncHandler(this._cubit)
    : super(_cubit.stream, () => _cubit.state);

  static const String kType = 'ground_rules';

  final GroundRulesCubit _cubit;

  @override
  String get type => kType;

  @override
  Map<String, Object?>? snapshot(final GroundRulesState state) {
    if (state.hasUnsentChanges && !state.awaitingPartner) {
      // A mid-edit draft: it must not leave this phone until the user
      // explicitly sends it to their partner.
      return null;
    }
    return <String, Object?>{
      'rules': state.rules,
      'stamp': state.confirmStamp,
      'awaiting': state.awaitingPartner,
    };
  }

  @override
  void apply(final Map<String, Object?> payload) {
    final Object? rawRules = payload['rules'];
    if (rawRules is! List<Object?>) {
      return; // Malformed payloads are ignored, never thrown on.
    }
    final List<String> rules = rawRules.whereType<String>().toList();
    if (payload['awaiting'] == true) {
      _cubit.applyRemoteProposal(rules);
      return;
    }
    _cubit.applyRemoteRules(rules, stamp: payload['stamp'] as String?);
  }
}
