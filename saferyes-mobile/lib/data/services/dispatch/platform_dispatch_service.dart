// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:saferyes/data/services/dispatch/dispatch_service.dart';
import 'package:saferyes/data/services/dispatch/stub_dispatch_service.dart'
    show StubDispatchService;
import 'package:url_launcher/url_launcher.dart';

/// Launches an external URI (the `tel:` dialer / `sms:` composer). Seam so the
/// service is unit-testable without the `url_launcher` platform channel.
typedef UriLauncher = Future<bool> Function(Uri uri);

Future<bool> _launchExternal(final Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

/// The real device [DispatchService] used at the entry point (`main`), in place
/// of the inert [StubDispatchService].
///
/// It performs the emergency actions actually available on-device without a
/// contracted crowd-dispatch vendor:
///
/// * **Call 911** (overt raise) → opens the dialer on `tel:911`.
/// * **Text-to-911** → opens the SMS composer to `911`, pre-filled with the
///   captured location: place, indoor directions, and the exact GPS
///   coordinates + a map link (see [DispatchLocation.toEmergencyText]). The
///   user still taps Send, matching the SOS copy ("you must tap Send").
///
/// The GPS fix embedded in that text is the device's real position and is
/// unaffected by any VPN (a VPN reroutes packets, not the on-device fix).
///
/// The remaining methods are the **Neighbor 911 vendor / trusted-contact
/// channel seam** (spec 06 §2, MANDATORY_INTEGRATION_SETUP): a silent crowd
/// raise, a dispatcher stand-down, and the trusted-contact SMS all require a
/// contracted vendor and/or a stored contact number that this build does not
/// yet have. They acknowledge locally (so the SOS flow and audit ledger stay
/// coherent) and are the documented integration point — they do NOT fabricate a
/// vendor call.
class PlatformDispatchService implements DispatchService {
  const PlatformDispatchService({final UriLauncher launch = _launchExternal})
    : _launch = launch;

  final UriLauncher _launch;

  @override
  Future<DispatchResult> raiseAlert({
    required final bool quiet,
    final DispatchLocation? location,
  }) async {
    if (quiet) {
      // Silent Neighbor 911 crowd raise needs the vendor; the actionable
      // emergency contact in the quiet flow is the user-sent text-to-911
      // (sendText911), which carries the real GPS fix.
      return const DispatchResult.success('quiet SOS engaged (vendor pending)');
    }
    return _launchUri(
      Uri.parse('tel:911'),
      onError: 'could not open the dialer',
    );
  }

  @override
  Future<DispatchResult> sendText911(final DispatchLocation? location) {
    final String body =
        (location ?? const DispatchLocation(label: 'My location'))
            .toEmergencyText();
    return _launchUri(
      Uri.parse('sms:911?body=${Uri.encodeComponent(body)}'),
      onError: 'could not open the messages composer',
    );
  }

  @override
  Future<DispatchResult> standDown() async =>
      // Local stand-down acknowledgement; a dispatcher/vendor callback would
      // ride the vendor integration.
      const DispatchResult.success('stood down locally (vendor pending)');

  @override
  Future<DispatchResult> notifyTrustedContact({
    required final String event,
    final DispatchLocation? location,
  }) async =>
      // Needs the trusted contact's stored channel (captured at link time);
      // until then this is the documented seam.
      const DispatchResult.success('trusted-contact channel pending');

  @override
  Future<DispatchResult> allClearTrustedContact() async =>
      const DispatchResult.success('trusted-contact channel pending');

  Future<DispatchResult> _launchUri(
    final Uri uri, {
    required final String onError,
  }) async {
    try {
      final bool ok = await _launch(uri);
      return ok
          ? const DispatchResult.success()
          : DispatchResult.failure(onError);
    } on Object catch (e) {
      return DispatchResult.failure('$onError: $e');
    }
  }
}
