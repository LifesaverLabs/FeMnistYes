// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/service/deep_link_service.dart';

void main() {
  group('DeepLinkService.encodeListeningScreenDeepLink with location', () {
    test('should encode listening screen with all location parameters', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Fast Bystander',
        practiceMode: false,
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyLabel: 'Home',
        emergencyAddress: '123 Main St, SF, CA 94102',
        emergencyFloor: '2',
        emergencyRoom: 'Bedroom',
        emergencyGateCode: '5678',
        emergencyAccuracyMeters: 10.5,
        emergencyIsBedroom: true,
      );

      expect(deepLink, contains('safeword://listening?'));
      expect(deepLink, contains('consentMode=Fast%20Bystander'));
      expect(deepLink, contains('lat=37.7749'));
      expect(deepLink, contains('lng=-122.4194'));
      expect(deepLink, contains('label=Home'));
      expect(deepLink, contains('address=123%20Main%20St'));
      expect(deepLink, contains('floor=2'));
      expect(deepLink, contains('room=Bedroom'));
      expect(deepLink, contains('gateCode=5678'));
      expect(deepLink, contains('accuracy=10.5'));
      expect(deepLink, contains('isBedroom=true'));
    });

    test('should encode listening screen with minimal location (coords only)', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Healthy Consent',
        emergencyLatitude: 37.8697,
        emergencyLongitude: -122.2585,
      );

      expect(deepLink, contains('safeword://listening?'));
      expect(deepLink, contains('consentMode=Healthy%20Consent'));
      expect(deepLink, contains('lat=37.8697'));
      expect(deepLink, contains('lng=-122.2585'));
      expect(deepLink, isNot(contains('label=')));
      expect(deepLink, isNot(contains('address=')));
      expect(deepLink, isNot(contains('floor=')));
    });

    test('should omit location parameters when not provided', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Fast Bystander',
        practiceMode: false,
      );

      expect(deepLink, contains('safeword://listening?'));
      expect(deepLink, contains('consentMode=Fast%20Bystander'));
      expect(deepLink, isNot(contains('lat=')));
      expect(deepLink, isNot(contains('lng=')));
      expect(deepLink, isNot(contains('label=')));
      expect(deepLink, isNot(contains('address=')));
    });

    test('should properly URL encode special characters in location fields', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyLabel: "Mom's House",
        emergencyAddress: '123 Main St, Apt #2B, San Francisco, CA',
        emergencyGateCode: '#1234',
      );

      expect(deepLink, contains('label=Mom\'s%20House'));
      expect(deepLink, contains('address=123%20Main%20St'));
      expect(deepLink, contains('%2C')); // Comma encoding
      expect(deepLink, contains('gateCode=%231234')); // # encoding
    });

    test('should handle practice mode with emergency location', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Fast Bystander',
        practiceMode: true,
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyLabel: 'Practice Location',
      );

      expect(deepLink, contains('practiceMode=true'));
      expect(deepLink, contains('lat=37.7749'));
      expect(deepLink, contains('lng=-122.4194'));
      expect(deepLink, contains('label=Practice%20Location'));
    });

    test('should handle bedroom locations correctly', () {
      final bedroomLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyLabel: 'Dorm Room 315',
        emergencyIsBedroom: true,
      );

      final nonBedroomLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyLabel: 'Common Room',
        emergencyIsBedroom: false,
      );

      expect(bedroomLink, contains('isBedroom=true'));
      expect(nonBedroomLink, isNot(contains('isBedroom=true')));
      expect(nonBedroomLink, isNot(contains('isBedroom=false')));
    });

    test('should handle negative coordinates', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: -33.8688,
        emergencyLongitude: 151.2093,
        emergencyLabel: 'Sydney',
      );

      expect(deepLink, contains('lat=-33.8688'));
      expect(deepLink, contains('lng=151.2093'));
    });

    test('should handle high precision coordinates', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 37.774929812,
        emergencyLongitude: -122.419415882,
        emergencyAccuracyMeters: 5.123456,
      );

      expect(deepLink, contains('lat=37.774929812'));
      expect(deepLink, contains('lng=-122.419415882'));
      expect(deepLink, contains('accuracy=5.123456'));
    });

    test('should create valid URI that can be parsed', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Healthy Consent',
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyLabel: 'Test Location',
        emergencyAddress: '123 Main St, SF, CA',
      );

      final uri = Uri.parse(deepLink);
      expect(uri.scheme, equals('safeword'));
      expect(uri.host, equals('listening'));
      expect(uri.queryParameters['consentMode'], equals('Healthy Consent'));
      expect(uri.queryParameters['lat'], equals('37.7749'));
      expect(uri.queryParameters['lng'], equals('-122.4194'));
      expect(uri.queryParameters['label'], equals('Test Location'));
    });
  });

  group('DeepLinkService listening screen location use cases', () {
    test('should create emergency button deep link', () {
      // Simulating emergency button with current GPS location
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Fast Bystander',
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyLabel: 'Current Location',
        emergencyAccuracyMeters: 15.0,
      );

      expect(deepLink, contains('lat=37.7749'));
      expect(deepLink, contains('lng=-122.4194'));
      expect(deepLink, contains('accuracy=15.0'));
    });

    test('should create NFC tag deep link for dorm room', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Healthy Consent',
        emergencyLatitude: 37.8716,
        emergencyLongitude: -122.2727,
        emergencyLabel: 'Dorm Room 315',
        emergencyAddress: 'Smith Hall, Room 315, UC Berkeley, Berkeley, CA 94720',
        emergencyFloor: '3',
        emergencyRoom: '315',
        emergencyGateCode: '1234',
        emergencyIsBedroom: true,
      );

      final uri = Uri.parse(deepLink);
      expect(uri.queryParameters['label'], equals('Dorm Room 315'));
      expect(uri.queryParameters['floor'], equals('3'));
      expect(uri.queryParameters['room'], equals('315'));
      expect(uri.queryParameters['gateCode'], equals('1234'));
      expect(uri.queryParameters['isBedroom'], equals('true'));
    });

    test('should create smart home deep link', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Healthy Consent',
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyLabel: 'Home',
        emergencyAddress: '456 Oak Ave, Apt 3B, San Francisco, CA 94102',
        emergencyFloor: '3',
        emergencyRoom: 'Master Bedroom',
        emergencyGateCode: '#5678',
        emergencyIsBedroom: true,
      );

      expect(deepLink, contains('label=Home'));
      expect(deepLink, contains('room=Master%20Bedroom'));
      expect(deepLink, contains('isBedroom=true'));
    });

    test('should create calendar event deep link', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Healthy Consent',
        emergencyLatitude: 37.7894,
        emergencyLongitude: -122.3942,
        emergencyLabel: 'Date Night Venue',
        emergencyAddress: '789 Valencia St, San Francisco, CA 94110',
        emergencyIsBedroom: false,
      );

      final uri = Uri.parse(deepLink);
      expect(uri.queryParameters['label'], equals('Date Night Venue'));
      expect(uri.queryParameters['isBedroom'], isNull); // false not encoded
    });

    test('should create partner sharing deep link', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        consentMode: 'Fast Bystander',
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyLabel: "Partner's Place",
        emergencyAddress: '321 Market St, Apt 5A, SF, CA 94102',
        emergencyFloor: '5',
        emergencyRoom: 'Bedroom',
        emergencyIsBedroom: true,
      );

      expect(deepLink, contains('Partner\'s%20Place'));
      expect(deepLink, contains('floor=5'));
      expect(deepLink, contains('isBedroom=true'));
    });
  });

  group('DeepLinkService listening screen edge cases', () {
    test('should handle Unicode characters in location fields', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 35.6762,
        emergencyLongitude: 139.6503,
        emergencyLabel: '東京タワー',
        emergencyAddress: '〒105-0011 東京都港区芝公園４丁目２−８',
      );

      final uri = Uri.parse(deepLink);
      expect(uri.queryParameters['label'], equals('東京タワー'));
      expect(uri.queryParameters['address'], contains('東京'));
    });

    test('should handle very long addresses', () {
      final longAddress =
          '123 Very Long Street Name That Goes On And On, Apartment 42B, Building Complex Tower 3, San Francisco, California, United States of America, 94102-1234';

      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyAddress: longAddress,
      );

      final uri = Uri.parse(deepLink);
      expect(uri.queryParameters['address'], equals(longAddress));
    });

    test('should handle coordinates at poles', () {
      final northPole = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 90.0,
        emergencyLongitude: 0.0,
        emergencyLabel: 'North Pole',
      );

      final southPole = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: -90.0,
        emergencyLongitude: 0.0,
        emergencyLabel: 'South Pole',
      );

      expect(northPole, contains('lat=90.0'));
      expect(southPole, contains('lat=-90.0'));
    });

    test('should handle coordinates at date line', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 0.0,
        emergencyLongitude: 180.0,
        emergencyLabel: 'Date Line',
      );

      expect(deepLink, contains('lng=180.0'));
    });

    test('should handle zero accuracy', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyAccuracyMeters: 0.0,
      );

      expect(deepLink, contains('accuracy=0.0'));
    });

    test('should handle very high accuracy values', () {
      final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
        emergencyLatitude: 37.7749,
        emergencyLongitude: -122.4194,
        emergencyAccuracyMeters: 999999.99,
      );

      expect(deepLink, contains('accuracy=999999.99'));
    });
  });
}
