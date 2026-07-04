// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:meta/meta.dart';

import 'package:saferyes/data/services/dispatch/dispatch_service.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart'
    show SafetyCubit;

/// A single recorded dispatch call — the stub's in-memory audit trail, handy
/// for tests and debugging.
@immutable
class DispatchCall {
  const DispatchCall(this.method, {this.quiet, this.event, this.location});

  /// The [DispatchService] method name (`raiseAlert`, `sendText911`,
  /// `standDown`, `notifyTrustedContact`, `allClearTrustedContact`).
  final String method;

  /// Set for `raiseAlert` — whether the raise was the quiet path.
  final bool? quiet;

  /// Set for `notifyTrustedContact` — the trigger name.
  final String? event;

  /// The location handed in, if any.
  final DispatchLocation? location;

  @override
  String toString() =>
      'DispatchCall($method, quiet: $quiet, event: $event, location: $location)';
}

/// Local, no-vendor [DispatchService]. It records every call in [calls] so the
/// full SOS flow stays exercisable (and testable) without a contracted
/// provider, and returns success by default.
///
/// It deliberately performs **no** platform I/O: this stub is the default
/// service injected into every [SafetyCubit], including the ones built in
/// widget/unit tests, so touching platform channels here (SMS, dialer, share
/// sheet) would break headless tests. A real integration composes those OS
/// actions — the app already depends on `url_launcher` and `share_plus`, so a
/// developer swap can precompose the text-to-911 via the share sheet or launch
/// `tel:`/`sms:` without adding a package (see MANDATORY_INTEGRATION_SETUP §4).
class StubDispatchService implements DispatchService {
  StubDispatchService({this.onCall});

  /// Recorded call log, in order.
  final List<DispatchCall> calls = <DispatchCall>[];

  /// Optional side-channel invoked for each recorded call (e.g. to log).
  final void Function(DispatchCall call)? onCall;

  void _record(final DispatchCall call) {
    calls.add(call);
    onCall?.call(call);
  }

  @override
  Future<DispatchResult> raiseAlert({
    required final bool quiet,
    final DispatchLocation? location,
  }) async {
    _record(DispatchCall('raiseAlert', quiet: quiet, location: location));
    return const DispatchResult.success('stub: alarm raised');
  }

  @override
  Future<DispatchResult> sendText911(final DispatchLocation? location) async {
    _record(DispatchCall('sendText911', location: location));
    return const DispatchResult.success('stub: 911 text sent');
  }

  @override
  Future<DispatchResult> standDown() async {
    _record(const DispatchCall('standDown'));
    return const DispatchResult.success('stub: stood down');
  }

  @override
  Future<DispatchResult> notifyTrustedContact({
    required final String event,
    final DispatchLocation? location,
  }) async {
    _record(
      DispatchCall('notifyTrustedContact', event: event, location: location),
    );
    return const DispatchResult.success('stub: trusted contact notified');
  }

  @override
  Future<DispatchResult> allClearTrustedContact() async {
    _record(const DispatchCall('allClearTrustedContact'));
    return const DispatchResult.success('stub: trusted contact all-clear');
  }
}
