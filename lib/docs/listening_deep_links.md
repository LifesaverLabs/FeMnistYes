# Listening Screen Deep Links with Emergency Location

This document explains how to create deep links to the listening screen with optional emergency location information.

## Overview

The listening screen can be launched via deep links with:
- Consent mode selection
- Practice mode toggle
- **Emergency location data** (for relaying address to emergency services)

This allows external apps, wearables, or emergency buttons to launch Safeword directly into listening mode with a pre-set emergency address.

## Deep Link Format

```
safeword://listening?consentMode={mode}&practiceMode={true|false}&lat={latitude}&lng={longitude}&label={label}&address={address}[&optional_params]
```

### Basic Parameters

| Parameter | Type | Required | Description | Example |
|-----------|------|----------|-------------|---------|
| `consentMode` | string | No | Consent mode to use | `Fast%20Bystander` (default) |
| `practiceMode` | boolean | No | Enable practice mode | `true` or `false` (default) |

### Emergency Location Parameters

All location parameters are optional. If `lat` and `lng` are provided, they will be available for emergency services dispatch.

| Parameter | Type | Description | Example |
|-----------|------|-------------|---------|
| `lat` | double | Latitude coordinate | `37.7749` |
| `lng` | double | Longitude coordinate | `-122.4194` |
| `label` | string (URL-encoded) | Location name | `Home` or `Mom's%20House` |
| `address` | string (URL-encoded) | Full address | `123%20Main%20St%2C%20San%20Francisco%2C%20CA` |
| `floor` | string (URL-encoded) | Floor level | `2` or `Second%20Floor` |
| `room` | string (URL-encoded) | Room details | `Bedroom` or `Master%20Suite` |
| `gateCode` | string (URL-encoded) | Access/gate code | `1234` or `%231234%2A` |
| `accuracy` | double | GPS accuracy (meters) | `10.5` |
| `isBedroom` | boolean | Is this a bedroom | `true` or `false` |

## Creating Deep Links

### Using the Helper Method

```dart
import 'package:safeword/service/deep_link_service.dart';

// Basic listening screen (no location)
final basicLink = DeepLinkService.encodeListeningScreenDeepLink(
  consentMode: 'Fast Bystander',
  practiceMode: false,
);
// Result: safeword://listening?consentMode=Fast%20Bystander

// Listening screen with emergency location
final emergencyLink = DeepLinkService.encodeListeningScreenDeepLink(
  consentMode: 'Healthy Consent',
  practiceMode: false,
  emergencyLatitude: 37.7749,
  emergencyLongitude: -122.4194,
  emergencyLabel: 'Home',
  emergencyAddress: '123 Main Street, San Francisco, CA 94102',
  emergencyFloor: '2',
  emergencyRoom: 'Bedroom',
  emergencyGateCode: '5678',
  emergencyAccuracyMeters: 10.0,
  emergencyIsBedroom: true,
);
```

### Manual URL Construction

```dart
final latitude = 37.7749;
final longitude = -122.4194;
final label = Uri.encodeComponent('My Apartment');
final address = Uri.encodeComponent('456 Oak Ave, Apt 3B, SF, CA 94102');

final deepLink = 'safeword://listening?'
    'consentMode=Fast%20Bystander&'
    'lat=$latitude&'
    'lng=$longitude&'
    'label=$label&'
    'address=$address&'
    'floor=3&'
    'room=Bedroom&'
    'isBedroom=true';
```

## Use Cases

### 1. Emergency Button/Wearable

A panic button that launches Safeword with your current location:

```dart
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> triggerEmergencyMode() async {
  // Get current location
  final position = await Geolocator.getCurrentPosition();

  // Create deep link with location
  final deepLink = DeepLinkService.encodeListeningScreenDeepLink(
    consentMode: 'Fast Bystander',
    emergencyLatitude: position.latitude,
    emergencyLongitude: position.longitude,
    emergencyLabel: 'Current Location',
    emergencyAddress: 'GPS: ${position.latitude}, ${position.longitude}',
    emergencyAccuracyMeters: position.accuracy,
  );

  // Launch Safeword
  await launchUrl(Uri.parse(deepLink));
}
```

### 2. Smart Home Integration

Launch listening mode when arriving home:

```dart
// Triggered by geofence or smart home automation
final homeLink = DeepLinkService.encodeListeningScreenDeepLink(
  consentMode: 'Healthy Consent',
  emergencyLatitude: 37.7749,
  emergencyLongitude: -122.4194,
  emergencyLabel: 'Home',
  emergencyAddress: '123 Main Street, San Francisco, CA 94102',
  emergencyFloor: '2',
  emergencyRoom: 'Bedroom',
  emergencyGateCode: '5678',
  emergencyIsBedroom: true,
);
```

### 3. Calendar Integration

Create a deep link in calendar events for planned encounters:

```
Event: Date Night
Location: Restaurant
Notes: safeword://listening?consentMode=Healthy%20Consent&lat=37.7749&lng=-122.4194&label=Restaurant&address=789%20Date%20St
```

### 4. Partner Sharing

Share your location with a partner via deep link:

```dart
import 'package:share_plus/share_plus.dart';

void shareListeningModeWithLocation() {
  final link = DeepLinkService.encodeListeningScreenDeepLink(
    consentMode: 'Healthy Consent',
    emergencyLatitude: 37.7749,
    emergencyLongitude: -122.4194,
    emergencyLabel: 'My Place',
    emergencyAddress: '123 Main St, Apt 2B, SF, CA 94102',
    emergencyFloor: '2',
    emergencyRoom: 'Bedroom',
    emergencyIsBedroom: true,
  );

  Share.share('Starting consent session at: $link');
}
```

### 5. NFC Tag at Door Entry

Place NFC tags at bedroom/dorm entrances that automatically launch Safeword with the room's location when scanned:

```dart
// NFC tag handler - triggered when tag is scanned at door entry
import 'package:nfc_manager/nfc_manager.dart';
import 'package:url_launcher/url_launcher.dart';

void setupNFCTag() {
  // Write this deep link to the NFC tag
  final dormRoomLink = DeepLinkService.encodeListeningScreenDeepLink(
    consentMode: 'Healthy Consent',
    emergencyLatitude: 37.8716,
    emergencyLongitude: -122.2727,
    emergencyLabel: 'Dorm Room 315',
    emergencyAddress: 'Smith Hall, Room 315, UC Berkeley, Berkeley, CA 94720',
    emergencyFloor: '3',
    emergencyRoom: '315',
    emergencyGateCode: '1234', // Building entry code
    emergencyIsBedroom: true,
  );

  // Program NFC tag with this URL
  // When students tap phone on tag entering room, Safeword launches with location
}

// Campus bedroom - off-campus housing
final offCampusLink = DeepLinkService.encodeListeningScreenDeepLink(
  consentMode: 'Healthy Consent',
  emergencyLatitude: 37.8697,
  emergencyLongitude: -122.2585,
  emergencyLabel: 'Off-Campus Apt',
  emergencyAddress: '2600 Durant Ave, Apt 4B, Berkeley, CA 94704',
  emergencyFloor: '4',
  emergencyRoom: 'Bedroom B',
  emergencyGateCode: '5678',
  emergencyIsBedroom: true,
);
```

**NFC Tag Benefits:**
- Automatic launch when entering room
- No manual address entry required
- Consistent location data for emergency services
- Works for dorms, apartments, fraternity/sorority houses
- Can be placed at building entrance or bedroom door
- Scalable for campus-wide deployment

## How It Works

1. **Deep Link Received**: App receives `safeword://listening?...` via URL scheme
2. **Parameter Extraction**: DeepLinkService extracts and decodes query parameters
3. **Location Decoding**: If `lat` and `lng` present, decode all location fields
4. **Navigation**: Navigate to ListeningScreenHome with location parameters
5. **Location Persistence**: Location automatically saved to database via LocationCubit
6. **Session Association**: Saved locationId linked to consent session record
7. **Session Lifecycle**: Location flows through active → ended → summary states
8. **Summary Display**: Session summary screen loads and displays location details
9. **History Access**: Location available in consent history for audit trail

## Emergency Location Flow

### Automatic Persistence

When emergency location is provided via deep link:

```dart
// 1. ListeningScreenHome receives location parameters
didChangeDependencies() {
  if (emergencyLatitude != null && emergencyLongitude != null) {
    // 2. Save location to database
    await LocationCubit.saveLocation(
      latitude: emergencyLatitude,
      longitude: emergencyLongitude,
      label: emergencyLabel ?? 'Emergency Location',
      address: emergencyAddress ?? 'Unknown Address',
      floor: emergencyFloor,
      room: emergencyRoom,
      gateCode: emergencyGateCode,
      accuracyMeters: emergencyAccuracyMeters,
      isBedroom: emergencyIsBedroom ?? false,
    );

    // 3. Get saved locationId
    final locationId = locationCubit.state.locationId;

    // 4. Start session with locationId
    ConsentSessionCubit.startSession(
      consentMode: consentMode,
      practiceMode: practiceMode,
      initialScore: initialScore,
      locationId: locationId,  // ← Location linked to session
    );
  }
}
```

### Session Summary Access

The location appears in the session summary screen:

```dart
// Session summary receives locationId
SessionSummaryScreen(
  eventScore: 85,
  locationId: 123,  // ← Passed from ended session state
  ...
)

// Load location from database
final location = await database.getLocationById(locationId);

// Display as clickable link
Row(
  children: [
    Text('Location:'),
    GestureDetector(
      onTap: () => showLocationDetailsDialog(),
      child: Text(
        location.name,
        style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
      ),
    ),
  ],
)
```

### Emergency Services Integration

The persisted location data is available for:
- **Emergency Dispatch**: Pre-filled address for 911 calls
- **First Responders**: Exact location including floor/room details
- **Partner Alerts**: Share session location with emergency contacts
- **Incident Reports**: Location documented in session audit trail
- **Legal Documentation**: Location evidence for consent records

## Testing

### iOS Simulator

```bash
# Basic listening screen
xcrun simctl openurl booted "safeword://listening?consentMode=Fast%20Bystander"

# With emergency location
xcrun simctl openurl booted "safeword://listening?consentMode=Healthy%20Consent&lat=37.7749&lng=-122.4194&label=Test%20Location&address=123%20Main%20St"
```

### Android Emulator

```bash
# Basic listening screen
adb shell am start -W -a android.intent.action.VIEW -d "safeword://listening?consentMode=Fast%20Bystander"

# With emergency location
adb shell am start -W -a android.intent.action.VIEW -d "safeword://listening?consentMode=Healthy%20Consent&lat=37.7749&lng=-122.4194&label=Test&address=123%20Main%20St"
```

## Location Persistence

**Emergency location data from deep links is automatically saved and persisted:**

### What Gets Saved

When a listening session is started with emergency location parameters:
1. Location is saved to the database via `LocationCubit.saveLocation()`
2. A `locationId` is generated and linked to the consent session
3. Location data persists through the entire session lifecycle
4. Location is available in session summary and consent history

### Where Location Appears

**1. Session Summary Screen**
- Location name displayed as clickable link next to "Initial Score"
- Click to view full location details in dialog
- Dialog shows: Address, Floor, Room, Access Code, Coordinates, Bedroom indicator

**2. Consent History** (Future)
- Each session record will show associated location
- Filter sessions by location
- Track which locations are used most frequently

**3. Emergency Dispatch**
- Location data available for 911 integration
- Pre-filled address for emergency services
- No manual entry required during emergency

### Database Schema

```sql
-- Locations table
CREATE TABLE locations (
  location_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  latitude REAL NOT NULL,
  longitude REAL NOT NULL,
  formatted_address TEXT,
  floor_level TEXT,
  room_details TEXT,
  access_code TEXT,
  accuracy_meters REAL,
  is_bedroom INTEGER DEFAULT 0,
  created_at TIMESTAMP
);

-- Consent sessions table (location_id foreign key)
CREATE TABLE consent_sessions (
  session_id TEXT PRIMARY KEY,
  location_id INTEGER,
  ...
  FOREIGN KEY (location_id) REFERENCES locations(location_id)
);
```

### Code Flow

```dart
// 1. Deep link received
safeword://listening?lat=37.7749&lng=-122.4194&label=Home&address=123 Main St

// 2. ListeningScreenHome receives parameters
ListeningScreenHome(
  emergencyLatitude: 37.7749,
  emergencyLongitude: -122.4194,
  emergencyLabel: 'Home',
  emergencyAddress: '123 Main St',
  ...
)

// 3. Location saved in didChangeDependencies()
final locationCubit = context.read<LocationCubit>();
await locationCubit.saveLocation(...);
final locationId = locationCubit.state.locationId;

// 4. Session started with locationId
context.read<ConsentSessionCubit>().startSession(
  locationId: locationId,
  ...
);

// 5. Session ends - location passed to summary
ConsentSessionEnded(
  sessionId: '...',
  locationId: locationId,
  ...
)

// 6. Session summary displays location
Navigator.pushNamed('/sessionSummary', arguments: {
  'locationId': locationId,
  ...
});

// 7. Session summary loads location from database
final location = await database.getLocationById(locationId);
setState(() => _sessionLocation = location);
```

## Security Considerations

1. **Location Privacy**: Emergency location is only used when explicitly provided via deep link
2. **Database Encryption**: All location data is stored in encrypted SQLite database (SQLCipher)
3. **Persistent Storage**: Location is automatically saved to database and linked to consent session
4. **Session Association**: Location is tied to specific session for audit trail
5. **Validation**: All coordinates and addresses are validated before saving
6. **Optional**: All location parameters are optional - app works without them
7. **User Control**: Users can manage saved locations through location management UI

## Examples

### Minimal Link
```
safeword://listening
```
Opens listening screen with default consent mode, no location.

### With Consent Mode
```
safeword://listening?consentMode=Healthy%20Consent
```

### With Location (Coordinates Only)
```
safeword://listening?lat=37.7749&lng=-122.4194
```

### Complete Emergency Link
```
safeword://listening?consentMode=Fast%20Bystander&lat=37.7749&lng=-122.4194&label=Home&address=123%20Main%20St%2C%20Apt%202B%2C%20SF%2C%20CA%2094102&floor=2&room=Bedroom&gateCode=5678&accuracy=10.0&isBedroom=true
```

## API Reference

### DeepLinkService.encodeListeningScreenDeepLink()

```dart
static String encodeListeningScreenDeepLink({
  String consentMode = 'Fast Bystander',
  bool practiceMode = false,
  double? emergencyLatitude,
  double? emergencyLongitude,
  String? emergencyLabel,
  String? emergencyAddress,
  String? emergencyFloor,
  String? emergencyRoom,
  String? emergencyGateCode,
  double? emergencyAccuracyMeters,
  bool emergencyIsBedroom = false,
})
```

**Returns**: Properly formatted and encoded deep link URL string

**Example**:
```dart
final link = DeepLinkService.encodeListeningScreenDeepLink(
  consentMode: 'Healthy Consent',
  emergencyLatitude: 37.7749,
  emergencyLongitude: -122.4194,
  emergencyLabel: 'Home',
  emergencyAddress: '123 Main St, SF, CA',
);
```

## Related Documentation

- [Location Deep Links](location_deep_links.md) - Save locations to database
- [Deep Link Service](../service/deep_link_service.dart) - Implementation details
- [Listening Screen](../presentation/screens/listening/listening_screen/listening_screen_home.dart) - Widget implementation

## Troubleshooting

### Location Not Showing

**Symptom**: Deep link opens listening screen but location isn't available

**Solutions**:
1. Verify both `lat` and `lng` are provided
2. Check URL encoding of address/label
3. Verify coordinates are valid numbers
4. Check debug logs for "Emergency location added to listening screen arguments"

### Invalid Coordinates

**Symptom**: Coordinates rejected or ignored

**Solutions**:
1. Latitude must be between -90 and 90
2. Longitude must be between -180 and 180
3. Use decimal format (not degrees/minutes/seconds)
4. Don't include units or symbols

### Address Not Decoded

**Symptom**: Address shows with %20 or other encoded characters

**Solutions**:
1. Use `Uri.encodeComponent()` when creating links
2. Check that DeepLinkService is using `Uri.decodeComponent()`
3. Verify special characters are properly encoded

## Future Enhancements

Potential improvements:
- Auto-save emergency location to favorites
- Share location with emergency contacts automatically
- Integration with 911/emergency services APIs
- Location verification before session starts
- Reverse geocoding for coordinate-only links
