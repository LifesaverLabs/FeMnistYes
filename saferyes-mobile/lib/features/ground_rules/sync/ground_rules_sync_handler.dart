// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/sync/state_sync_handler.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_state.dart';

/// Keeps the couple's ground-rules list in sync across the two phones.
///
/// The rule set is symmetric — the same agreed list on both devices — so it
/// syncs as a straight last-writer-wins snapshot: whenever this phone's rules
/// or confirm stamp change, they are broadcast; an inbound list replaces the
/// local one via [GroundRulesCubit.applyRemoteRules].
class GroundRulesSyncHandler extends StateSyncHandler<GroundRulesState> {
  GroundRulesSyncHandler(this._cubit)
    : super(_cubit.stream, () => _cubit.state);

  static const String kType = 'ground_rules';

  final GroundRulesCubit _cubit;

  @override
  String get type => kType;

  @override
  Map<String, Object?>? snapshot(final GroundRulesState state) => {
    'rules': state.rules,
    'stamp': state.confirmStamp,
  };

  @override
  void apply(final Map<String, Object?> payload) {
    final List<String>? rules = (payload['rules'] as List<Object?>?)
        ?.whereType<String>()
        .toList();
    if (rules == null) {
      return;
    }
    _cubit.applyRemoteRules(rules, stamp: payload['stamp'] as String?);
  }
}
