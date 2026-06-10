// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Dart imports:
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/service/pairing_protocol_service.dart';

void main() {
  PairingProtocolService advertiser({final DateTime Function()? clock}) =>
      PairingProtocolService.advertiser(
        clock: clock ?? DateTime.now,
        random: Random(42),
      );

  PairingProtocolService scanner({final DateTime Function()? clock}) =>
      PairingProtocolService.scanner(
        clock: clock ?? DateTime.now,
        random: Random(43),
      );

  /// Runs the QR step and message 1, returning both parties plus msg1 bytes.
  Future<(PairingProtocolService, PairingProtocolService, Uint8List)>
  setupThroughPairRequest() async {
    final adv = advertiser();
    final scan = scanner();
    final qr = await adv.createQrPayload();
    await scan.handleQrPayload(qr);
    final msg1 = await scan.createPairRequest();
    return (adv, scan, msg1);
  }

  group('happy path', () {
    test(
      'full handshake pairs both sides with identical session keys',
      () async {
        final (adv, scan, msg1) = await setupThroughPairRequest();

        final confirm = await adv.onMessageReceived(msg1);
        expect(confirm.reply, isNotNull);
        expect(adv.state, PairingProtocolState.awaitingComplete);

        final complete = await scan.onMessageReceived(confirm.reply!);
        expect(complete.reply, isNotNull);
        expect(scan.state, PairingProtocolState.paired);

        final done = await adv.onMessageReceived(complete.reply!);
        expect(done.reply, isNull);
        expect(adv.state, PairingProtocolState.paired);

        expect(adv.sessionKey, isNotNull);
        expect(adv.sessionKey, hasLength(32));
        expect(adv.sessionKey, scan.sessionKey);
      },
    );

    test('paired parties exchange encrypted data both ways', () async {
      final (adv, scan, msg1) = await setupThroughPairRequest();
      final confirm = await adv.onMessageReceived(msg1);
      final complete = await scan.onMessageReceived(confirm.reply!);
      await adv.onMessageReceived(complete.reply!);

      final fromScanner = await scan.sealData('hello from scanner');
      final receivedByAdv = await adv.onMessageReceived(fromScanner);
      expect(receivedByAdv.dataMessage, 'hello from scanner');
      expect(receivedByAdv.reply, isNull);

      final fromAdvertiser = await adv.sealData('hello from advertiser');
      final receivedByScan = await scan.onMessageReceived(fromAdvertiser);
      expect(receivedByScan.dataMessage, 'hello from advertiser');
    });
  });

  group('authentication failures', () {
    test('tampered pair_request MAC is rejected with bad_mac', () async {
      final (adv, _, msg1) = await setupThroughPairRequest();

      final parsed = jsonDecode(utf8.decode(msg1)) as Map<String, dynamic>;
      final macBytes = base64Decode(parsed['mac'] as String);
      macBytes[0] ^= 0xFF;
      parsed['mac'] = base64Encode(macBytes);
      final tampered = Uint8List.fromList(utf8.encode(jsonEncode(parsed)));

      final result = await adv.onMessageReceived(tampered);
      final reply =
          jsonDecode(utf8.decode(result.reply!)) as Map<String, dynamic>;
      expect(reply['type'], 'pair_error');
      expect(reply['code'], 'bad_mac');
      // Advertiser keeps advertising and can accept a valid retry.
      expect(adv.state, PairingProtocolState.awaitingRequest);
    });

    test('pair_request built from a different QR fails with bad_mac', () async {
      final advA = advertiser();
      final advB = PairingProtocolService.advertiser(
        clock: DateTime.now,
        random: Random(99),
      );
      final scan = scanner();

      await advA.createQrPayload();
      final qrB = await advB.createQrPayload();
      // Scanner scanned B's QR but is (wrongly) connected to A.
      await scan.handleQrPayload(qrB);
      final msg1 = await scan.createPairRequest();

      final result = await advA.onMessageReceived(msg1);
      final reply =
          jsonDecode(utf8.decode(result.reply!)) as Map<String, dynamic>;
      expect(reply['type'], 'pair_error');
      expect(reply['code'], 'bad_mac');
      expect(advA.state, PairingProtocolState.awaitingRequest);
    });

    test('tampered pair_confirm MAC fails the scanner with bad_mac', () async {
      final (adv, scan, msg1) = await setupThroughPairRequest();
      final confirm = await adv.onMessageReceived(msg1);

      final parsed =
          jsonDecode(utf8.decode(confirm.reply!)) as Map<String, dynamic>;
      final macBytes = base64Decode(parsed['mac'] as String);
      macBytes[0] ^= 0xFF;
      parsed['mac'] = base64Encode(macBytes);
      final tampered = Uint8List.fromList(utf8.encode(jsonEncode(parsed)));

      final result = await scan.onMessageReceived(tampered);
      expect(result.reply, isNull);
      expect(scan.state, PairingProtocolState.failed);
      expect(scan.failureCode, 'bad_mac');
    });
  });

  group('freshness and replay', () {
    test(
      'pair_request after the freshness window is rejected as stale',
      () async {
        var now = DateTime(2026, 6, 9, 12);
        final adv = advertiser(clock: () => now);
        final scan = scanner(clock: () => now);

        final qr = await adv.createQrPayload();
        await scan.handleQrPayload(qr);
        final msg1 = await scan.createPairRequest();

        now = now.add(const Duration(minutes: 3));
        final result = await adv.onMessageReceived(msg1);
        final reply =
            jsonDecode(utf8.decode(result.reply!)) as Map<String, dynamic>;
        expect(reply['type'], 'pair_error');
        expect(reply['code'], 'stale');
      },
    );

    test('scanner rejects a stale QR payload immediately', () async {
      var now = DateTime(2026, 6, 9, 12);
      final adv = advertiser(clock: () => now);
      final qr = await adv.createQrPayload();

      now = now.add(const Duration(minutes: 3));
      final scan = scanner(clock: () => now);
      await expectLater(
        scan.handleQrPayload(qr),
        throwsA(
          isA<PairingProtocolException>().having(
            (final e) => e.code,
            'code',
            'stale',
          ),
        ),
      );
    });

    test('a consumed token cannot be used to pair again', () async {
      final (adv, scan, msg1) = await setupThroughPairRequest();
      final confirm = await adv.onMessageReceived(msg1);
      final complete = await scan.onMessageReceived(confirm.reply!);
      await adv.onMessageReceived(complete.reply!);
      expect(adv.state, PairingProtocolState.paired);

      // A second scanner replays a valid-looking pair_request.
      final result = await adv.onMessageReceived(msg1);
      final reply =
          jsonDecode(utf8.decode(result.reply!)) as Map<String, dynamic>;
      expect(reply['type'], 'pair_error');
      expect(reply['code'], 'bad_token');
    });
  });

  group('robustness', () {
    test('an interrupted handshake can restart with the same QR', () async {
      // First attempt: the scanner's pair_request arrives, the advertiser
      // confirms (awaitingComplete) — and then the link drops before
      // pair_complete (slow GATT connect, per-candidate timeout). The
      // scanner retries with the SAME displayed QR; the advertiser must
      // accept the fresh pair_request, not dead-end the ceremony.
      final adv = advertiser();
      final firstScan = scanner();
      final qr = await adv.createQrPayload();
      await firstScan.handleQrPayload(qr);
      await adv.onMessageReceived(await firstScan.createPairRequest());
      expect(adv.state, PairingProtocolState.awaitingComplete);
      // pair_complete never arrives; the partner reconnects and retries.

      final retryScan = PairingProtocolService.scanner(random: Random(99));
      await retryScan.handleQrPayload(qr);
      final confirm = await adv.onMessageReceived(
        await retryScan.createPairRequest(),
      );
      expect(confirm.reply, isNotNull, reason: 'retry must get pair_confirm');

      final complete = await retryScan.onMessageReceived(confirm.reply!);
      await adv.onMessageReceived(complete.reply!);

      expect(adv.state, PairingProtocolState.paired);
      expect(retryScan.state, PairingProtocolState.paired);
      expect(adv.sessionKey, retryScan.sessionKey);
    });

    test('a restarted handshake still consumes the token only once', () async {
      final adv = advertiser();
      final scan = scanner();
      final qr = await adv.createQrPayload();
      await scan.handleQrPayload(qr);
      final confirm = await adv.onMessageReceived(
        await scan.createPairRequest(),
      );
      final complete = await scan.onMessageReceived(confirm.reply!);
      await adv.onMessageReceived(complete.reply!);
      expect(adv.state, PairingProtocolState.paired);

      // Paired: a brand-new pair_request against the same QR is rejected.
      final intruder = PairingProtocolService.scanner(random: Random(7));
      await intruder.handleQrPayload(qr);
      final rejected = await adv.onMessageReceived(
        await intruder.createPairRequest(),
      );
      expect(utf8.decode(rejected.reply!), contains('bad_token'));
    });

    test('duplicate pair_confirm after pairing is ignored', () async {
      final (adv, scan, msg1) = await setupThroughPairRequest();
      final confirm = await adv.onMessageReceived(msg1);
      await scan.onMessageReceived(confirm.reply!);
      expect(scan.state, PairingProtocolState.paired);

      final replayed = await scan.onMessageReceived(confirm.reply!);
      expect(replayed.reply, isNull);
      expect(replayed.dataMessage, isNull);
      expect(scan.state, PairingProtocolState.paired);
    });

    test('out-of-order pair_complete before pair_request is ignored', () async {
      final adv = advertiser();
      await adv.createQrPayload();
      final bogus = Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'v': 1,
            'type': 'pair_complete',
            'mac': base64Encode(List.filled(32, 0)),
          }),
        ),
      );
      final result = await adv.onMessageReceived(bogus);
      expect(result.reply, isNull);
      expect(adv.state, PairingProtocolState.awaitingRequest);
    });

    test('malformed JSON is ignored without state change', () async {
      final (adv, _, _) = await setupThroughPairRequest();
      final result = await adv.onMessageReceived(
        Uint8List.fromList(utf8.encode('{oops')),
      );
      expect(result.reply, isNull);
      expect(adv.state, PairingProtocolState.awaitingRequest);
    });

    test('unsupported protocol version in pair_request is rejected', () async {
      final (adv, _, msg1) = await setupThroughPairRequest();
      final parsed = jsonDecode(utf8.decode(msg1)) as Map<String, dynamic>;
      parsed['v'] = 2;
      final result = await adv.onMessageReceived(
        Uint8List.fromList(utf8.encode(jsonEncode(parsed))),
      );
      final reply =
          jsonDecode(utf8.decode(result.reply!)) as Map<String, dynamic>;
      expect(reply['type'], 'pair_error');
      expect(reply['code'], 'bad_version');
    });

    test('unsupported QR version is rejected by the scanner', () async {
      final scan = scanner();
      final qr = jsonEncode({
        'v': 2,
        't': base64UrlEncode(List.filled(16, 1)),
        'pk': base64Encode(List.filled(32, 2)),
        'ts': DateTime.now().millisecondsSinceEpoch,
      });
      await expectLater(
        scan.handleQrPayload(qr),
        throwsA(
          isA<PairingProtocolException>().having(
            (final e) => e.code,
            'code',
            'bad_version',
          ),
        ),
      );
    });

    test('sealData before pairing completes throws', () async {
      final adv = advertiser();
      await adv.createQrPayload();
      await expectLater(
        adv.sealData('too early'),
        throwsA(isA<PairingProtocolException>()),
      );
    });
  });

  group('session restore', () {
    test(
      'restoreSession enables the data channel without a handshake',
      () async {
        final (adv, scan, msg1) = await setupThroughPairRequest();
        final confirm = await adv.onMessageReceived(msg1);
        final complete = await scan.onMessageReceived(confirm.reply!);
        await adv.onMessageReceived(complete.reply!);
        final key = adv.sessionKey!;

        final restoredAdv = advertiser()..restoreSession(key);
        final restoredScan = scanner()..restoreSession(key);
        expect(restoredAdv.state, PairingProtocolState.paired);

        final sealed = await restoredScan.sealData('restored hello');
        final received = await restoredAdv.onMessageReceived(sealed);
        expect(received.dataMessage, 'restored hello');
      },
    );
  });
}
