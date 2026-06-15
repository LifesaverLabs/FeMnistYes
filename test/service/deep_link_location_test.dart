import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/service/deep_link_service.dart';

void main() {
  group('DeepLinkService Location Encoding', () {
    test('should encode basic location with required parameters only', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'My Home',
        address: '123 Main Street, San Francisco, CA 94102',
      );

      expect(deepLink, contains('safeword://location?'));
      expect(deepLink, contains('lat=37.7749'));
      expect(deepLink, contains('lng=-122.4194'));
      expect(deepLink, contains('label=My%20Home'));
      expect(
        deepLink,
        contains(
          'address=123%20Main%20Street%2C%20San%20Francisco%2C%20CA%2094102',
        ),
      );
    });

    test('should encode location with all optional parameters', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'My Apartment',
        address: '456 Oak Ave, San Francisco, CA 94102',
        floor: '3',
        room: 'Bedroom',
        gateCode: '1234',
        accuracyMeters: 10.5,
        isBedroom: true,
      );

      expect(deepLink, contains('safeword://location?'));
      expect(deepLink, contains('lat=37.7749'));
      expect(deepLink, contains('lng=-122.4194'));
      expect(deepLink, contains('label=My%20Apartment'));
      expect(deepLink, contains('floor=3'));
      expect(deepLink, contains('room=Bedroom'));
      expect(deepLink, contains('gateCode=1234'));
      expect(deepLink, contains('accuracy=10.5'));
      expect(deepLink, contains('isBedroom=true'));
    });

    test('should properly URL encode special characters in label', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: "Mom & Dad's Place",
        address: '123 Main St',
      );

      expect(deepLink, contains("label=Mom%20%26%20Dad's%20Place"));
    });

    test('should properly URL encode special characters in address', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Home',
        address: '123 Main St, Apt #5, San Francisco, CA',
      );

      expect(
        deepLink,
        contains(
          'address=123%20Main%20St%2C%20Apt%20%235%2C%20San%20Francisco%2C%20CA',
        ),
      );
    });

    test('should properly URL encode special characters in gate code', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Secure Building',
        address: '789 Oak St',
        gateCode: '*1234#',
      );

      expect(deepLink, contains('gateCode=*1234%23'));
    });

    test('should omit isBedroom parameter when false', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Office',
        address: '100 Work Plaza',
      );

      expect(deepLink, isNot(contains('isBedroom')));
    });

    test('should omit empty optional string parameters', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Simple Location',
        address: '200 Simple St',
        floor: '',
        room: '',
        gateCode: '',
      );

      expect(deepLink, isNot(contains('floor=')));
      expect(deepLink, isNot(contains('room=')));
      expect(deepLink, isNot(contains('gateCode=')));
    });

    test('should handle negative coordinates', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: -33.8688,
        longitude: 151.2093,
        label: 'Sydney',
        address: 'Sydney Opera House, Sydney NSW 2000, Australia',
      );

      expect(deepLink, contains('lat=-33.8688'));
      expect(deepLink, contains('lng=151.2093'));
    });

    test('should handle high precision coordinates', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.774929,
        longitude: -122.419418,
        label: 'Precise Location',
        address: '123 Main St',
      );

      expect(deepLink, contains('lat=37.774929'));
      expect(deepLink, contains('lng=-122.419418'));
    });

    test('should handle very small accuracy values', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Precise GPS',
        address: '123 Main St',
        accuracyMeters: 0.5,
      );

      expect(deepLink, contains('accuracy=0.5'));
    });

    test('should handle large accuracy values', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Approximate Location',
        address: '123 Main St',
        accuracyMeters: 1000,
      );

      expect(deepLink, contains('accuracy=1000'));
    });
  });

  group('DeepLinkService Location URL Format', () {
    test('should start with correct scheme and path', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Test',
        address: 'Test Address',
      );

      expect(deepLink, startsWith('safeword://location?'));
    });

    test('should create valid URI that can be parsed', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'My Home',
        address: '123 Main Street, San Francisco, CA 94102',
        floor: '2',
        room: 'Bedroom',
      );

      final uri = Uri.parse(deepLink);
      expect(uri.scheme, equals('safeword'));
      expect(uri.host, equals('location'));
      expect(uri.queryParameters, isNotEmpty);
    });

    test('should include all parameters in query string', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Full Location',
        address: '123 Main St',
        floor: '3',
        room: 'Living Room',
        gateCode: '5678',
        accuracyMeters: 15.5,
        isBedroom: true,
      );

      final uri = Uri.parse(deepLink);
      expect(uri.queryParameters['lat'], equals('37.7749'));
      expect(uri.queryParameters['lng'], equals('-122.4194'));
      expect(uri.queryParameters['label'], equals('Full Location'));
      expect(uri.queryParameters['address'], equals('123 Main St'));
      expect(uri.queryParameters['floor'], equals('3'));
      expect(uri.queryParameters['room'], equals('Living Room'));
      expect(uri.queryParameters['gateCode'], equals('5678'));
      expect(uri.queryParameters['accuracy'], equals('15.5'));
      expect(uri.queryParameters['isBedroom'], equals('true'));
    });
  });

  group('DeepLinkService Location Edge Cases', () {
    test('should handle Unicode characters in label', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Café ☕ Location',
        address: '123 Main St',
      );

      final uri = Uri.parse(deepLink);
      expect(uri.queryParameters['label'], equals('Café ☕ Location'));
    });

    test('should handle Unicode characters in address', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'International',
        address: 'Rue de la Paix, 75002 Paris, France 🇫🇷',
      );

      final uri = Uri.parse(deepLink);
      expect(
        uri.queryParameters['address'],
        equals('Rue de la Paix, 75002 Paris, France 🇫🇷'),
      );
    });

    test('should handle very long label', () {
      final longLabel = 'A' * 500;
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: longLabel,
        address: '123 Main St',
      );

      final uri = Uri.parse(deepLink);
      expect(uri.queryParameters['label'], equals(longLabel));
    });

    test('should handle very long address', () {
      final longAddress = 'B' * 1000;
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 37.7749,
        longitude: -122.4194,
        label: 'Long Address',
        address: longAddress,
      );

      final uri = Uri.parse(deepLink);
      expect(uri.queryParameters['address'], equals(longAddress));
    });

    test('should handle coordinates at poles', () {
      final northPole = DeepLinkService.encodeLocationToDeepLink(
        latitude: 90,
        longitude: 0,
        label: 'North Pole',
        address: 'Arctic Ocean',
      );

      expect(northPole, contains('lat=90'));
      expect(northPole, contains('lng=0'));

      final southPole = DeepLinkService.encodeLocationToDeepLink(
        latitude: -90,
        longitude: 0,
        label: 'South Pole',
        address: 'Antarctica',
      );

      expect(southPole, contains('lat=-90'));
      expect(southPole, contains('lng=0'));
    });

    test('should handle coordinates at date line', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 0,
        longitude: 180,
        label: 'International Date Line',
        address: 'Pacific Ocean',
      );

      expect(deepLink, contains('lat=0'));
      expect(deepLink, contains('lng=180'));
    });

    test('should handle zero coordinates', () {
      final deepLink = DeepLinkService.encodeLocationToDeepLink(
        latitude: 0,
        longitude: 0,
        label: 'Null Island',
        address: 'Atlantic Ocean',
      );

      expect(deepLink, contains('lat=0'));
      expect(deepLink, contains('lng=0'));
    });
  });
}
