# Permission Fix Test Plan

## Overview
This test plan verifies that the "Display Over Other Apps" (system alert window) permission is no longer requested too early in the app flow.

## Changes Made
1. Removed automatic permission requests from `WakeWordManager.initialize()` method
2. Added conditional initialization in `main.dart` - only initializes for existing users, not first-time users
3. Added permission check methods to `WakeWordManager`: `hasAudioPermission()`, `hasSystemAlertWindowPermission()`, and `ensurePermissions()`
4. Updated `BiometricEnrollmentScreen` to request wake word audio permission after voice registration
5. Kept system alert window permission request in `PermissionsScreen` at the end of onboarding

## Test Scenarios

### Scenario 1: First-Time User Flow
1. **Clean Install**: Delete the app and reinstall
2. **Launch App**: Open the app for the first time
3. **Expected**: 
   - No permission popups should appear on app launch
   - Wake word manager should NOT be initialized
   - Console should show: "main(): Skipping WakeWordManager initialization for first-time user."
4. **Onboarding Flow**:
   - Complete welcome screen
   - Create profile
   - Set up PIN
   - **Biometric Enrollment**: 
     - Microphone permission should be requested when trying to record voice
     - No system alert window permission should be requested here
   - **Permissions Screen**: 
     - Should show two permissions to grant:
       1. Notifications
       2. Display Over Other Apps (Android only)
     - System alert window permission should only be requested when user taps "Grant Permission" for Display Over Other Apps

### Scenario 2: Existing User Flow
1. **Launch App**: Open the app as an existing user
2. **Expected**:
   - Wake word manager checks for existing permissions
   - If permissions exist, wake word manager initializes
   - If permissions don't exist, wake word manager doesn't initialize
   - No permission popups should appear automatically
3. **Console Output**: Should show either:
   - "main(): WakeWordManager initialized." (if permissions granted)
   - "main(): WakeWordManager not initialized - missing permissions." (if permissions missing)

### Scenario 3: Permission Recovery Flow
1. **Revoke Permissions**: Go to device settings and revoke app permissions
2. **Launch App**: Open the app
3. **Expected**:
   - App should launch normally without permission popups
   - Wake word features may not work until permissions are re-granted
   - User can re-grant permissions through app settings

## Platform-Specific Notes

### Android
- System alert window permission (Display Over Other Apps) is required
- Permission dialog will redirect to system settings
- User must manually toggle the permission in settings

### iOS
- System alert window permission is not needed (iOS doesn't have this concept)
- Only microphone and notification permissions are relevant
- Permissions screen should show system alert window as automatically granted

## Verification Checklist
- [ ] No permission popups on first launch for new users
- [ ] Wake word manager not initialized for first-time users
- [ ] Microphone permission requested only in biometric enrollment screen
- [ ] System alert window permission requested only in permissions screen
- [ ] Existing users don't get permission popups if already granted
- [ ] Console logs confirm correct initialization behavior
- [ ] App doesn't crash if permissions are denied
- [ ] Wake word detection works after completing full onboarding flow