// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:share_plus/share_plus.dart';

/// Actually delivers a trusted-contact invite (vs. only flipping app state).
///
/// The default [NoopTrustedContactInviteService] does nothing (demo / tests);
/// `main` injects [SharePlusTrustedContactInviteService], which opens the OS
/// share sheet so the user sends the invite to their chosen person (SMS,
/// WhatsApp, etc.) — no contact permission needed.
abstract class TrustedContactInviteService {
  /// Sends [message]; returns whether it was dispatched (false = cancelled/
  /// unavailable).
  Future<bool> sendInvite(final String message);
}

class NoopTrustedContactInviteService implements TrustedContactInviteService {
  const NoopTrustedContactInviteService();

  @override
  Future<bool> sendInvite(final String message) async => false;
}

/// Shares the invite text via the OS share sheet.
class SharePlusTrustedContactInviteService
    implements TrustedContactInviteService {
  const SharePlusTrustedContactInviteService();

  @override
  Future<bool> sendInvite(final String message) async {
    try {
      final ShareResult result = await SharePlus.instance.share(
        ShareParams(text: message),
      );
      return result.status == ShareResultStatus.success;
    } on Object {
      return false;
    }
  }
}
