# Location Deep Links

This document describes how to create, send, and process deep links containing location information in the Safeword app.

## Overview

Location deep links allow external sources (other apps, web pages, QR codes, etc.) to send location data directly to the Safeword app. When the app receives a location deep link, it automatically processes the location information and saves it to the user's location database using the `LocationCubit`.

## Deep Link Format

Location deep links follow this format:

```
safeword://location?lat={latitude}&lng={longitude}&label={label}&address={address}[&optional_params]
```

### Required Parameters

| Parameter | Type | Description | Example |
|-----------|------|-------------|---------|
| `lat` | double | Latitude coordinate | `37.7749` |
| `lng` | double | Longitude coordinate | `-122.4194` |
| `label` | string (URL-encoded) | Display name for the location | `My%20Home` |
| `address` | string (URL-encoded) | Full formatted address | `123%20Main%20St%2C%20San%20Francisco%2C%20CA` |

### Optional Parameters

| Parameter | Type | Description | Example |
|-----------|------|-------------|---------|
| `floor` | string (URL-encoded) | Floor level | `2` or `Second%20Floor` |
| `room` | string (URL-encoded) | Room details | `Bedroom` or `Master%20Bedroom` |
| `gateCode` | string (URL-encoded) | Access code or gate code | `1234` or `%231234%2A` |
| `accuracy` | double | GPS accuracy in meters | `10.5` |
| `isBedroom` | boolean | Whether this is a bedroom location | `true` or `false` |

## Creating Deep Links

### Using the Helper Method

The `DeepLinkService` provides a static helper method to create properly formatted location deep links:

```dart
import 'package:safeword/service/deep_link_service.dart';

// Create a basic location deep link
final deepLink = DeepLinkService.encodeLocationToDeepLink(
  latitude: 37.7749,
  longitude: -122.4194,
  label: 'My Home',
  address: '123 Main Street, San Francisco, CA 94102',
);
// Result: safeword://location?lat=37.7749&lng=-122.4194&label=My%20Home&address=123%20Main%20Street%2C%20San%20Francisco%2C%20CA%2094102

// Create a detailed location deep link with all optional parameters
final detailedDeepLink = DeepLinkService.encodeLocationToDeepLink(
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
```

### Manual URL Construction

You can also construct the URL manually, ensuring all string parameters are URL-encoded:

```dart
final latitude = 37.7749;
final longitude = -122.4194;
final label = Uri.encodeComponent('My Home');
final address = Uri.encodeComponent('123 Main Street, San Francisco, CA 94102');

final deepLink = 'safeword://location?lat=$latitude&lng=$longitude&label=$label&address=$address';
```

## Processing Deep Links

The app automatically processes location deep links when:

1. The app is launched via a deep link
2. The app receives a deep link while running
3. A pending deep link is processed after authentication

### How It Works

1. **Deep Link Received**: The `DeepLinkService` receives the location deep link
2. **Parameter Extraction**: Query parameters are extracted and decoded
3. **Validation**: Required parameters are validated (lat, lng, label, address)
4. **Location Saving**: The `LocationCubit` saves the location to the database
5. **User Feedback**: The cubit emits appropriate states (loading, saved, error, duplicate)

### Handling Deep Link States

Listen to `LocationCubit` states to respond to deep link processing:

```dart
BlocListener<LocationCubit, LocationState>(
  listener: (context, state) {
    if (state is LocationSaved) {
      // Location saved successfully from deep link
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    } else if (state is LocationDuplicateFound) {
      // Location already exists
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    } else if (state is LocationError) {
      // Error processing location
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    }
  },
  child: YourWidget(),
)
```

## Testing Deep Links

### iOS Simulator

```bash
# Get the booted simulator device ID
xcrun simctl list devices | grep "Booted"

# Send deep link to simulator
xcrun simctl openurl <DEVICE_ID> "safeword://location?lat=37.7749&lng=-122.4194&label=Test%20Location&address=123%20Main%20St"
```

### Android Emulator/Device

```bash
# Send deep link via adb
adb shell am start -W -a android.intent.action.VIEW -d "safeword://location?lat=37.7749&lng=-122.4194&label=Test%20Location&address=123%20Main%20St"
```

### Using the Test Script

The project includes a test script that automatically detects your platform and sends a sample location deep link:

```bash
./test_location_deeplink.sh
```

You can edit the script to test with different location data.

## Example Use Cases

### 1. Share Location from Another App

```dart
import 'package:share_plus/share_plus.dart';
import 'package:safeword/service/deep_link_service.dart';

void shareLocation() {
  final deepLink = DeepLinkService.encodeLocationToDeepLink(
    latitude: currentLatitude,
    longitude: currentLongitude,
    label: 'Meet me here',
    address: currentAddress,
  );

  Share.share('Here is my location: $deepLink');
}
```

### 2. QR Code with Location

```dart
import 'package:qr_flutter/qr_flutter.dart';
import 'package:safeword/service/deep_link_service.dart';

Widget buildLocationQR() {
  final deepLink = DeepLinkService.encodeLocationToDeepLink(
    latitude: 37.7749,
    longitude: -122.4194,
    label: 'Emergency Shelter',
    address: '123 Safe Place, San Francisco, CA 94102',
    isBedroom: false,
  );

  return QrImageView(
    data: deepLink,
    version: QrVersions.auto,
    size: 200.0,
  );
}
```

### 3. Web Page Link

```html
<!-- HTML webpage that opens the Safeword app with location -->
<a href="safeword://location?lat=37.7749&lng=-122.4194&label=Safe%20Location&address=123%20Main%20St">
  Save this safe location in Safeword
</a>
```

### 4. Partner App Integration

```dart
import 'package:url_launcher/url_launcher.dart';
import 'package:safeword/service/deep_link_service.dart';

Future<void> sendLocationToSafeword() async {
  final deepLink = DeepLinkService.encodeLocationToDeepLink(
    latitude: 37.7749,
    longitude: -122.4194,
    label: 'Home Address',
    address: '456 Oak Ave, San Francisco, CA 94102',
    floor: '2',
    room: 'Bedroom',
    isBedroom: true,
  );

  if (await canLaunchUrl(Uri.parse(deepLink))) {
    await launchUrl(Uri.parse(deepLink));
  }
}
```

## Security Considerations

1. **URL Encoding**: All string parameters MUST be URL-encoded to prevent injection attacks
2. **Validation**: The deep link service validates all parameters before processing
3. **Duplicate Detection**: The `LocationCubit` checks for duplicate locations before saving
4. **User Context**: Location deep links only work when the user is authenticated
5. **Error Handling**: Invalid or malformed deep links are safely rejected with error messages

## Implementation Details

### Files

- **Service**: `lib/service/deep_link_service.dart`
  - `_handleLocationDeepLink()`: Processes location deep links
  - `_decodeLocationFromQueryParams()`: Decodes and validates query parameters
  - `encodeLocationToDeepLink()`: Creates properly formatted deep links

- **Cubit**: `lib/cubit/location/location_cubit.dart`
  - `saveLocation()`: Saves location to database
  - Handles duplicate detection and validation

- **Test Script**: `test_location_deeplink.sh`
  - Platform-agnostic testing script

### Database Storage

Location data from deep links is stored in the encrypted database with these fields:

- `location_id`: Auto-generated unique ID
- `latitude`, `longitude`: GPS coordinates
- `name`: Display label
- `formatted_address`: Full address string
- `street_number`, `street_name`, `city`, `state`, `postal_code`, `country`: Parsed address components
- `floor_level`, `room_details`, `access_code`: Optional detail fields
- `accuracy_meters`: GPS accuracy
- `is_bedroom`: Boolean flag for bedroom locations
- `associated_user_id`: User who owns the location
- `created_at`: Timestamp

## Troubleshooting

### Deep Link Not Working

1. **Check URL Scheme Registration**
   - iOS: Verify in `ios/Runner/Info.plist`
   - Android: Verify in `android/app/src/main/AndroidManifest.xml`

2. **Check Parameter Encoding**
   - Ensure all string parameters are URL-encoded
   - Use `Uri.encodeComponent()` for special characters

3. **Check Required Parameters**
   - Verify all required parameters (lat, lng, label, address) are present
   - Verify lat/lng are valid numbers

4. **Check Authentication**
   - Location deep links only work when the user is authenticated
   - Unauthenticated deep links are stored as pending and processed after login

5. **Check Logs**
   - Look for `DeepLinkService:` debug messages in the console
   - Check for validation or parsing errors

### Common Errors

| Error | Cause | Solution |
|-------|-------|----------|
| "Missing required location parameters" | Required param missing | Include lat, lng, label, and address |
| "Invalid latitude or longitude values" | Non-numeric lat/lng | Ensure lat/lng are valid numbers |
| "Location already exists at this position" | Duplicate location | This is expected behavior, not an error |
| "No user found - cannot save location" | User not authenticated | Ensure user is logged in |

## Future Enhancements

Potential improvements to location deep links:

1. **Batch Locations**: Support multiple locations in one deep link
2. **Location Categories**: Add category parameter (home, work, emergency, etc.)
3. **Expiration**: Add timestamp for temporary locations
4. **Privacy Settings**: Add visibility parameter (private, shared, public)
5. **Navigation**: Automatically navigate to location on map after saving
6. **Confirmation UI**: Show confirmation dialog before saving from deep link
