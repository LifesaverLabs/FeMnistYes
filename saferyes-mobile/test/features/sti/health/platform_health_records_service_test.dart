// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_models.dart';
import 'package:saferyes/features/sti/health/platform_health_records_service.dart';
import 'package:saferyes/features/sti/health/sti_test_result.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const MethodChannel channel = MethodChannel('app.saferyes/health_records');
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  String hiv(final String date) => jsonEncode(<String, Object?>{
        'resourceType': 'Observation',
        'code': <String, Object?>{
          'coding': <Object?>[
            <String, Object?>{'system': 'http://loinc.org', 'code': '56888-1'},
          ],
          'text': 'HIV 1+2 Ab+Ag',
        },
        'effectiveDateTime': date,
        'interpretation': <Object?>[
          <String, Object?>{
            'coding': <Object?>[
              <String, Object?>{'code': 'NEG'},
            ],
          },
        ],
      });

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('reads FHIR from the channel → latest-per-panel, tagged Apple Health',
      () async {
    messenger.setMockMethodCallHandler(channel, (final MethodCall call) async {
      if (call.method == 'readStiResults') {
        return <String>[hiv('2025-01-01'), hiv('2026-05-01')];
      }
      return null;
    });

    final PlatformHealthRecordsService service =
        PlatformHealthRecordsService(platform: TargetPlatform.iOS);
    final List<StiTestResult> results = await service.readStiResults();

    expect(results, hasLength(1)); // deduped to the latest
    expect(results.single.panel, StiPanel.hiv);
    expect(results.single.effectiveDate, DateTime.utc(2026, 5, 1));
    expect(results.single.source, 'Apple Health');
  });

  test('isAvailable / requestAuthorization pass through the channel', () async {
    messenger.setMockMethodCallHandler(channel, (final MethodCall _) async => true);
    final PlatformHealthRecordsService service =
        PlatformHealthRecordsService(platform: TargetPlatform.android);
    expect(await service.isAvailable(), isTrue);
    expect(await service.requestAuthorization(), isTrue);
  });

  test('fails soft when the platform channel throws', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (final MethodCall _) async =>
          throw PlatformException(code: 'denied'),
    );
    final PlatformHealthRecordsService service =
        PlatformHealthRecordsService(platform: TargetPlatform.iOS);
    expect(await service.isAvailable(), isFalse);
    expect(await service.readStiResults(), isEmpty);
  });

  test('no channel handler (unsupported platform) → empty, no throw', () async {
    final PlatformHealthRecordsService service =
        PlatformHealthRecordsService(platform: TargetPlatform.iOS);
    expect(await service.readStiResults(), isEmpty);
    expect(await service.isAvailable(), isFalse);
  });
}
