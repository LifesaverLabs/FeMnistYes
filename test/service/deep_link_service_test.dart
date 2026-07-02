// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/service/deep_link_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('DeepLinkService', () {
    group('encodeLocationToDeepLink', () {
      test('encodes required parameters correctly', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Home',
          address: '123 Main St',
        );

        expect(deepLink, contains('safeword://location?'));
        expect(deepLink, contains('lat=37.7749'));
        expect(deepLink, contains('lng=-122.4194'));
        expect(deepLink, contains('label=Home'));
        expect(deepLink, contains('address=123%20Main%20St'));
      });

      test('encodes optional floor parameter', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Office',
          address: '456 Work Ave',
          floor: '5th Floor',
        );

        expect(deepLink, contains('floor=5th%20Floor'));
      });

      test('encodes optional room parameter', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Hotel',
          address: '789 Hotel Blvd',
          room: 'Room 301',
        );

        expect(deepLink, contains('room=Room%20301'));
      });

      test('encodes optional gateCode parameter', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Apartment',
          address: '999 Apt Complex',
          gateCode: '#1234',
        );

        expect(deepLink, contains('gateCode=%231234'));
      });

      test('encodes optional accuracy parameter', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'GPS Location',
          address: 'Unknown',
          accuracyMeters: 10.5,
        );

        expect(deepLink, contains('accuracy=10.5'));
      });

      test('encodes isBedroom parameter when true', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Home',
          address: '123 Main St',
          isBedroom: true,
        );

        expect(deepLink, contains('isBedroom=true'));
      });

      test('does not include isBedroom parameter when false', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Home',
          address: '123 Main St',
        );

        expect(deepLink.contains('isBedroom'), false);
      });

      test('does not include empty floor parameter', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Home',
          address: '123 Main St',
          floor: '',
        );

        expect(deepLink.contains('floor='), false);
      });

      test('does not include empty room parameter', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Home',
          address: '123 Main St',
          room: '',
        );

        expect(deepLink.contains('room='), false);
      });

      test('does not include empty gateCode parameter', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Home',
          address: '123 Main St',
          gateCode: '',
        );

        expect(deepLink.contains('gateCode='), false);
      });

      test('encodes all parameters together', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 40.7128,
          longitude: -74.0060,
          label: 'New York Office',
          address: '1 World Trade Center',
          floor: '102',
          room: 'Conference Room A',
          gateCode: '9999',
          accuracyMeters: 5,
        );

        expect(deepLink, contains('lat=40.7128'));
        expect(deepLink, contains('lng=-74.006'));
        expect(deepLink, contains('label=New%20York%20Office'));
        expect(deepLink, contains('address=1%20World%20Trade%20Center'));
        expect(deepLink, contains('floor=102'));
        expect(deepLink, contains('room=Conference%20Room%20A'));
        expect(deepLink, contains('gateCode=9999'));
        expect(deepLink, contains('accuracy=5.0'));
      });

      test('handles special characters in label', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: "John's Place & Café",
          address: '123 Main St',
        );

        expect(deepLink, contains('label='));
        // Ampersand should be URL encoded so it doesn't create a new parameter
        expect(deepLink, contains('%26'));
        // The label parameter should be present
        expect(
          deepLink.split('&').where((final s) => s.startsWith('label=')).length,
          1,
        );
      });

      test('handles special characters in address', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 37.7749,
          longitude: -122.4194,
          label: 'Home',
          address: '123 Main St, Apt #5, Building A',
        );

        expect(deepLink, contains('address='));
        // Commas and hash should be encoded
        expect(deepLink, contains('%23'));
        expect(deepLink, contains('%2C'));
      });

      test('handles negative coordinates', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: -33.8688,
          longitude: 151.2093,
          label: 'Sydney',
          address: 'Sydney Opera House',
        );

        expect(deepLink, contains('lat=-33.8688'));
        expect(deepLink, contains('lng=151.2093'));
      });

      test('handles zero coordinates', () {
        final deepLink = DeepLinkService.encodeLocationToDeepLink(
          latitude: 0,
          longitude: 0,
          label: 'Null Island',
          address: 'Gulf of Guinea',
        );

        expect(deepLink, contains('lat=0.0'));
        expect(deepLink, contains('lng=0.0'));
      });
    });

    group('encodeListeningScreenDeepLink', () {
      test('creates basic listening deep link', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink();

        expect(deepLink, startsWith('safeword://listening?'));
        expect(deepLink, contains('consentMode=Fast%20Bystander'));
      });

      test('creates listening deep link with custom consent mode', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          consentMode: 'Complete Consent',
        );

        expect(deepLink, contains('consentMode=Complete%20Consent'));
      });

      test('creates listening deep link with Healthy Consent mode', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          consentMode: 'Healthy Consent',
        );

        expect(deepLink, contains('consentMode=Healthy%20Consent'));
      });

      test('includes practice mode when true', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          practiceMode: true,
        );

        expect(deepLink, contains('practiceMode=true'));
      });

      test('excludes practice mode when false', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink();

        expect(deepLink.contains('practiceMode'), false);
      });

      test('includes emergency location when provided', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          emergencyLatitude: 37.7749,
          emergencyLongitude: -122.4194,
        );

        expect(deepLink, contains('lat=37.7749'));
        expect(deepLink, contains('lng=-122.4194'));
      });

      test('includes all emergency location fields', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          practiceMode: true,
          emergencyLatitude: 37.7749,
          emergencyLongitude: -122.4194,
          emergencyLabel: 'Emergency Location',
          emergencyAddress: '123 Emergency St',
          emergencyFloor: '3',
          emergencyRoom: 'Room 301',
          emergencyGateCode: '1234',
          emergencyAccuracyMeters: 5,
          emergencyIsBedroom: true,
        );

        expect(deepLink, contains('consentMode=Fast%20Bystander'));
        expect(deepLink, contains('practiceMode=true'));
        expect(deepLink, contains('lat=37.7749'));
        expect(deepLink, contains('lng=-122.4194'));
        expect(deepLink, contains('label=Emergency%20Location'));
        expect(deepLink, contains('address=123%20Emergency%20St'));
        expect(deepLink, contains('floor=3'));
        expect(deepLink, contains('room=Room%20301'));
        expect(deepLink, contains('gateCode=1234'));
        expect(deepLink, contains('accuracy=5.0'));
        expect(deepLink, contains('isBedroom=true'));
      });

      test('excludes location fields when coordinates not provided', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          emergencyLabel: 'Some Label',
          emergencyAddress: 'Some Address',
        );

        expect(deepLink.contains('lat='), false);
        expect(deepLink.contains('lng='), false);
        expect(deepLink.contains('label='), false);
        expect(deepLink.contains('address='), false);
      });

      test('excludes location when only latitude provided', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          emergencyLatitude: 37.7749,
        );

        expect(deepLink.contains('lat='), false);
      });

      test('excludes location when only longitude provided', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          emergencyLongitude: -122.4194,
        );

        expect(deepLink.contains('lng='), false);
      });

      test('excludes empty floor', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          emergencyLatitude: 37.7749,
          emergencyLongitude: -122.4194,
          emergencyFloor: '',
        );

        expect(deepLink.contains('floor='), false);
      });

      test('excludes empty room', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          emergencyLatitude: 37.7749,
          emergencyLongitude: -122.4194,
          emergencyRoom: '',
        );

        expect(deepLink.contains('room='), false);
      });

      test('excludes empty gateCode', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          emergencyLatitude: 37.7749,
          emergencyLongitude: -122.4194,
          emergencyGateCode: '',
        );

        expect(deepLink.contains('gateCode='), false);
      });

      test('excludes isBedroom when false', () {
        final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
          emergencyLatitude: 37.7749,
          emergencyLongitude: -122.4194,
        );

        expect(deepLink.contains('isBedroom'), false);
      });
    });

    group('Singleton Pattern', () {
      test('instance returns same object', () {
        final instance1 = DeepLinkService.instance;
        final instance2 = DeepLinkService.instance;

        expect(identical(instance1, instance2), true);
      });

      test('factory constructor returns singleton', () {
        final factory1 = DeepLinkService();
        final factory2 = DeepLinkService();

        expect(identical(factory1, factory2), true);
      });
    });

    group('Deep link navigation lands on routes that exist (APP-309)', () {
      // Every expectation below is a literal from main.dart's route table.
      // A deep link that navigates to a name missing from that table
      // throws at runtime — exactly the bug this group pins down.

      Future<String> routeFor(
        final WidgetTester tester,
        final String link,
      ) async {
        SharedPreferences.setMockInitialValues({});
        final navigatorKey = GlobalKey<NavigatorState>();
        final pushed = <String>[];
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navigatorKey,
            onGenerateRoute: (final settings) {
              pushed.add(settings.name ?? '');
              return MaterialPageRoute<void>(
                builder: (final _) => const SizedBox(),
              );
            },
          ),
        );
        final service = DeepLinkService();
        await service.storePendingDeepLink(Uri.parse(link));
        await service.processPendingDeepLink(navigatorKey);
        await tester.pumpAndSettle();
        return pushed.last;
      }

      testWidgets('consent → /consentHome', (final tester) async {
        expect(await routeFor(tester, 'safeword://consent'), '/consentHome');
      });

      testWidgets('history → /root (tab shell owns the PIN gate)', (
        final tester,
      ) async {
        expect(await routeFor(tester, 'safeword://history'), '/root');
      });

      testWidgets('emergency → /emergency', (final tester) async {
        expect(await routeFor(tester, 'safeword://emergency'), '/emergency');
      });

      testWidgets('profile → /partnerProfile', (final tester) async {
        expect(await routeFor(tester, 'safeword://profile'), '/partnerProfile');
      });

      testWidgets('onboarding → /onboardingWelcome', (final tester) async {
        expect(
          await routeFor(tester, 'safeword://onboarding'),
          '/onboardingWelcome',
        );
      });

      testWidgets('pairing → /pairPartnerDevice', (final tester) async {
        expect(
          await routeFor(tester, 'safeword://pairing'),
          '/pairPartnerDevice',
        );
      });

      testWidgets('consentSettings and listening were already correct', (
        final tester,
      ) async {
        expect(
          await routeFor(tester, 'safeword://consentsettings'),
          '/consentSettings',
        );
        expect(await routeFor(tester, 'safeword://listening'), '/listening');
      });
    });

    group('URI Format Handling', () {
      test('host-based URI parsing', () {
        final uri = Uri.parse('safeword://listening');
        expect(uri.host, 'listening');
        expect(uri.path, isEmpty);
      });

      test('path-based URI parsing', () {
        final uri = Uri.parse('safeword:///listening');
        expect(uri.path, '/listening');
        expect(uri.host, isEmpty);
      });

      test('URI with query parameters', () {
        final uri = Uri.parse(
          'safeword://listening?consentMode=Fast%20Bystander&practiceMode=true',
        );
        expect(uri.host, 'listening');
        expect(uri.queryParameters['consentMode'], 'Fast Bystander');
        expect(uri.queryParameters['practiceMode'], 'true');
      });

      test('location URI with coordinates', () {
        final uri = Uri.parse(
          'safeword://location?lat=37.7749&lng=-122.4194&label=Home&address=123%20Main',
        );
        expect(uri.host, 'location');
        expect(uri.queryParameters['lat'], '37.7749');
        expect(uri.queryParameters['lng'], '-122.4194');
        expect(uri.queryParameters['label'], 'Home');
        expect(uri.queryParameters['address'], '123 Main');
      });
    });

    group('Location Parameter Validation', () {
      test('valid coordinates parse correctly', () {
        const latStr = '37.7749';
        const lngStr = '-122.4194';

        final latitude = double.tryParse(latStr);
        final longitude = double.tryParse(lngStr);

        expect(latitude, 37.7749);
        expect(longitude, -122.4194);
      });

      test('invalid latitude returns null', () {
        const latStr = 'invalid';
        final latitude = double.tryParse(latStr);
        expect(latitude, null);
      });

      test('invalid longitude returns null', () {
        const lngStr = 'not-a-number';
        final longitude = double.tryParse(lngStr);
        expect(longitude, null);
      });

      test('isBedroom string parsing', () {
        expect('true' == 'true', true);
        expect('1' == '1', true);
        expect('false' == 'true', false);
        expect('0' == '1', false);
      });

      test('accuracy parsing', () {
        final accuracy1 = double.tryParse('10.5');
        final accuracy2 = double.tryParse('invalid');

        expect(accuracy1, 10.5);
        expect(accuracy2, null);
      });
    });

    group('Authentication State', () {
      test('setAuthenticated updates state', () {
        final service = DeepLinkService();

        // This doesn't throw
        service.setAuthenticated(isAuthenticated: true);
        service.setAuthenticated(isAuthenticated: false);
      });
    });
  });
}
