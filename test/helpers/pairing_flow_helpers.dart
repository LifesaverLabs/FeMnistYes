// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/pairing_protocol_service.dart';
import 'pairing_test_fakes.dart';

/// Completes the advertiser-side handshake by playing a real scanner
/// protocol against [peripheral], returning the scanner for later
/// encrypted-data exchange.
Future<PairingProtocolService> completeHandshake(
  final WidgetTester tester,
  final NoopPeripheralTransport peripheral,
  final String qrPayload,
) async {
  final scanner = PairingProtocolService.scanner();
  peripheral.onSend = (final message) async {
    final result = await scanner.onMessageReceived(message);
    return result.reply;
  };

  await tester.runAsync(() async {
    await scanner.handleQrPayload(qrPayload);
    peripheral.incoming.add(await scanner.createPairRequest());
    // Let the multi-message handshake run on the real event loop.
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  // Render the post-handshake state without waiting out the confetti.
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
  return scanner;
}
