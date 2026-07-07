// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:app_links/app_links.dart';

/// Parses inbound invite links (the receive side of the invite system): when
/// Safer Yes is already installed, tapping or scanning a `/j/<CODE>` link
/// opens the app (verified App Link / Universal Link) instead of the hosted
/// store-redirect page, and the code lands in onboarding's pair step.
// Intentionally a static-only namespace (same pattern as InviteCodes).
// ignore: avoid_classes_with_only_static_members
abstract final class InviteLinks {
  static final RegExp _code = RegExp(r'^[A-Z0-9-]{3,24}$', caseSensitive: false);

  /// The invite code carried by [uri], or null when it isn't an invite link.
  /// Host-agnostic on purpose: the default hosting domain and a future
  /// custom domain (get.saferyes.app) both use the `/j/<CODE>` shape.
  static String? codeFromUri(final Uri uri) {
    final segments = uri.pathSegments.where((final s) => s.isNotEmpty).toList();
    if (segments.length != 2 || segments.first != 'j') {
      return null;
    }
    final code = segments[1].toUpperCase();
    return _code.hasMatch(code) ? code : null;
  }
}

/// Seam over the platform deep-link stream so the composition root can wire
/// invite receipt while demo/tests inject a plain stream (or nothing).
abstract interface class InviteLinkSource {
  /// Inbound app links, INCLUDING the one that launched the app.
  Stream<Uri> get uris;
}

/// Production [InviteLinkSource] over `app_links` (verified App Links on
/// Android, Universal Links on iOS).
class AppLinksInviteLinkSource implements InviteLinkSource {
  AppLinksInviteLinkSource() : _appLinks = AppLinks();

  final AppLinks _appLinks;

  @override
  Stream<Uri> get uris => _appLinks.uriLinkStream;
}
