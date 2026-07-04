// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/data/services/dispatch/dispatch_service.dart';
import 'package:saferyes/data/services/dispatch/platform_dispatch_service.dart';

/// Records the URIs the service asks to launch, and reports success/failure.
class _RecordingLauncher {
  _RecordingLauncher({this.result = true});

  final List<Uri> launched = <Uri>[];
  bool result;

  Future<bool> call(final Uri uri) async {
    launched.add(uri);
    return result;
  }
}

void main() {
  group('DispatchLocation GPS helpers', () {
    const DispatchLocation place = DispatchLocation(
      label: 'My bedroom',
      address: 'Oakridge Court · Apt 4B · Floor 3',
      entry: 'Gate code 4471',
    );

    test('withFix lays coordinates over the place details', () {
      final DispatchLocation fixed = place.withFix(
        latitude: 37.42199,
        longitude: -122.08405,
        accuracyMeters: 8,
      );
      expect(fixed.hasFix, isTrue);
      expect(fixed.label, place.label);
      expect(fixed.address, place.address);
      expect(fixed.entry, place.entry);
      expect(fixed.latitude, 37.42199);
      expect(fixed.mapsUrl, 'https://maps.google.com/?q=37.42199,-122.08405');
    });

    test('a place with no fix has no coordinates or map link', () {
      expect(place.hasFix, isFalse);
      expect(place.mapsUrl, isNull);
      expect(place.toEmergencyText(), isNot(contains('GPS:')));
      expect(place.toEmergencyText(), contains('My bedroom'));
      expect(place.toEmergencyText(), contains('Entry: Gate code 4471'));
    });

    test('toEmergencyText includes the exact fix + map link when present', () {
      final String text = place
          .withFix(latitude: 37.42199, longitude: -122.08405, accuracyMeters: 8)
          .toEmergencyText();
      expect(text, contains('GPS: 37.42199, -122.08405'));
      expect(text, contains('(±8 m)'));
      expect(text, contains('https://maps.google.com/?q=37.42199,-122.08405'));
    });
  });

  group('PlatformDispatchService performs real OS emergency actions', () {
    test('an overt raise dials 911', () async {
      final launcher = _RecordingLauncher();
      final service = PlatformDispatchService(launch: launcher.call);

      final DispatchResult res = await service.raiseAlert(quiet: false);

      expect(res.ok, isTrue);
      expect(launcher.launched.single, Uri.parse('tel:911'));
    });

    test(
      'a quiet raise does not dial (vendor seam) but stays engaged',
      () async {
        final launcher = _RecordingLauncher();
        final service = PlatformDispatchService(launch: launcher.call);

        final DispatchResult res = await service.raiseAlert(quiet: true);

        expect(res.ok, isTrue);
        expect(launcher.launched, isEmpty);
      },
    );

    test(
      'sendText911 opens an SMS to 911 prefilled with the located text',
      () async {
        final launcher = _RecordingLauncher();
        final service = PlatformDispatchService(launch: launcher.call);

        await service.sendText911(
          const DispatchLocation(
            label: 'My bedroom',
          ).withFix(latitude: 37.42199, longitude: -122.08405),
        );

        final Uri sms = launcher.launched.single;
        expect(sms.scheme, 'sms');
        expect(sms.path, '911');
        // The body carries the coordinates + map link, percent-encoded.
        final String body = Uri.decodeComponent(
          sms.query.substring('body='.length),
        );
        expect(body, contains('GPS: 37.42199, -122.08405'));
        expect(
          body,
          contains('https://maps.google.com/?q=37.42199,-122.08405'),
        );
      },
    );

    test('a failed launch is reported as a failure result', () async {
      final launcher = _RecordingLauncher(result: false);
      final service = PlatformDispatchService(launch: launcher.call);

      final DispatchResult res = await service.raiseAlert(quiet: false);

      expect(res.ok, isFalse);
    });
  });
}
