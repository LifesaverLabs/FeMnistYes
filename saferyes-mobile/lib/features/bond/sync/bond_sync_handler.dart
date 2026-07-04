// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/sync/state_sync_handler.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/bond/cubit/bond_state.dart';

/// Keeps the couple's consecutive-green streak in sync across the two phones.
///
/// The green count is symmetric — the same streak on both devices — so it
/// syncs as a straight last-writer-wins snapshot: whenever this phone's
/// `greens` changes it is broadcast; an inbound count replaces the local one
/// via [BondCubit.applyRemoteGreens].
class BondSyncHandler extends StateSyncHandler<BondState> {
  BondSyncHandler(this._cubit) : super(_cubit.stream, () => _cubit.state);

  static const String kType = 'bond_greens';

  final BondCubit _cubit;

  @override
  String get type => kType;

  @override
  Map<String, Object?>? snapshot(final BondState state) => {
    'greens': state.greens,
  };

  @override
  void apply(final Map<String, Object?> payload) {
    final int? greens = payload['greens'] as int?;
    if (greens == null) {
      return;
    }
    _cubit.applyRemoteGreens(greens);
  }
}
