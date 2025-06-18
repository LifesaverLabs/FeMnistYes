# Steady Yes! Test Plan

## Overview
This document outlines a priority-ranked testing strategy for the Steady Yes! mobile application, focusing on critical safety features, consent management, and user privacy.

## Test Priority Rankings

### Priority 1: Critical Safety Features (Must Test)
These features directly impact user safety and must work reliably in all scenarios.

#### 1.1 Emergency Response System
- **Wake Word Detection for Emergency**
  - [ ] Test "911", "emergency", "hands_off" wake words trigger emergency mode
  - [ ] Verify wake words work with background noise
  - [ ] Test wake word detection accuracy with different accents/voices
  - [ ] Ensure wake words don't trigger during first 3 seconds (initialization period)
  
- **Emergency Navigation**
  - [ ] Test emergency screen launches correctly from wake words
  - [ ] Verify emergency screen launches from Flic button double-click
  - [ ] Test 911 dialing functionality
  - [ ] Verify emergency contact notifications work
  - [ ] Test location sharing in emergency mode

- **Emergency Recording**
  - [ ] Test conflict recording starts/stops correctly
  - [ ] Verify audio recording quality and storage
  - [ ] Test recording persistence across app states

#### 1.2 Consent Scoring & Validation
- **Real-time Consent Tracking**
  - [ ] Test score updates from wake words (green_light, yellow_light, red_light)
  - [ ] Verify score calculations are accurate (0-110 range)
  - [ ] Test letter grade assignments (O+, O, A+, A, B, C, D, F)
  - [ ] Ensure score persistence during session

- **Consent Session Management**
  - [ ] Test session start/stop functionality
  - [ ] Verify session data is properly stored
  - [ ] Test consent validation after session ends
  - [ ] Verify safeword events are logged with timestamps

### Priority 2: Authentication & Security (High Priority)
Critical for protecting user privacy and preventing unauthorized access.

#### 2.1 User Authentication
- **PIN Authentication**
  - [ ] Test PIN setup during onboarding
  - [ ] Verify PIN unlock for sensitive features
  - [ ] Test incorrect PIN handling and lockout
  - [ ] Verify PIN storage security (encrypted)

- **Biometric Authentication**
  - [ ] Test fingerprint/face ID setup
  - [ ] Verify biometric unlock functionality
  - [ ] Test fallback to PIN when biometrics fail
  - [ ] Test biometric + PIN dual authentication for history access

#### 2.2 Speaker Identification
- **Voice Enrollment**
  - [ ] Test voice profile creation during onboarding
  - [ ] Verify voice sample quality requirements
  - [ ] Test multiple user voice profiles
  - [ ] Verify voice profile storage security

- **Speaker Verification**
  - [ ] Test speaker identification accuracy
  - [ ] Verify unknown speaker detection
  - [ ] Test performance with background noise
  - [ ] Verify speaker identification during wake word detection

### Priority 3: Core Consent Features (High Priority)
Essential functionality for the app's primary purpose.

#### 3.1 Consent Modes
- **Complete Consent Mode**
  - [ ] Test intoxication level checks
  - [ ] Verify override dialog functionality
  - [ ] Test navigation to STD talk screen
  - [ ] Verify all consent checkboxes work

- **Healthy Consent Mode**
  - [ ] Test extended consent flow
  - [ ] Verify birth control screen
  - [ ] Test genetics screen functionality
  - [ ] Verify ground rules agreement

- **Fast Bystander Mode**
  - [ ] Test rapid consent initiation
  - [ ] Verify minimal setup requirements
  - [ ] Test emergency integration

#### 3.2 Wake Word Processing
- **Praisewords**
  - [ ] Test "yes_yes", "yes_yes_yes", "game_on", "nailing_it"
  - [ ] Verify score increases appropriately
  - [ ] Test wake word recognition accuracy

- **Safewords**
  - [ ] Test "stop", "timeout", "red_flag", "code_red"
  - [ ] Verify immediate session impact
  - [ ] Test emergency trigger conditions

### Priority 4: Data Privacy & Storage (Medium Priority)
Important for user trust and compliance.

#### 4.1 Database Security
- **Encrypted Storage**
  - [ ] Verify SQLCipher encryption works
  - [ ] Test database password generation/storage
  - [ ] Verify sensitive data is encrypted
  - [ ] Test database migration functionality

#### 4.2 Partner Pairing
- **Bluetooth Pairing**
  - [ ] Test device discovery
  - [ ] Verify secure key exchange (ECDH)
  - [ ] Test QR code pairing
  - [ ] Verify partner profile exchange

### Priority 5: User Experience Features (Medium Priority)
Important for usability but not safety-critical.

#### 5.1 Onboarding Flow
- [ ] Test welcome screen navigation
- [ ] Verify permissions requests work correctly
- [ ] Test onboarding completion tracking
- [ ] Verify first-time user detection

#### 5.2 Afternoon After Check-ins
- [ ] Test notification scheduling (24 hours post-session)
- [ ] Verify check-in form functionality
- [ ] Test consent validation review
- [ ] Verify notification persistence

#### 5.3 UI/UX Components
- [ ] Test navigation between screens
- [ ] Verify all buttons and interactions work
- [ ] Test landscape/portrait orientation
- [ ] Verify accessibility features

### Priority 6: Integration & Performance (Lower Priority)
Important for production readiness.

#### 6.1 External Integrations
- **Noonlight API**
  - [ ] Test emergency dispatch integration
  - [ ] Verify API authentication
  - [ ] Test location data transmission

- **Firebase Services**
  - [ ] Test authentication flow
  - [ ] Verify Google Sign-In
  - [ ] Test analytics tracking

#### 6.2 Performance Testing
- [ ] Test app performance with extended wake word listening
- [ ] Verify battery usage is acceptable
- [ ] Test memory usage during long sessions
- [ ] Verify app works on minimum supported devices

### Priority 7: Edge Cases & Error Handling (Lower Priority)
Important for robustness but less critical.

- [ ] Test network connectivity loss handling
- [ ] Verify app behavior when permissions are denied
- [ ] Test app crash recovery
- [ ] Verify error messages are user-friendly
- [ ] Test timezone handling for notifications
- [ ] Test app behavior with full device storage

## Test Environments

### Device Testing Matrix
- **iOS Devices**
  - [ ] iPhone 12 or newer (primary)
  - [ ] iPhone X (minimum supported)
  - [ ] iPad (tablet layout)
  
- **Android Devices**  
  - [ ] Pixel 6 or newer (primary)
  - [ ] Samsung Galaxy S20 (popular device)
  - [ ] Android 10 (minimum supported)

### Test Data Requirements
- Multiple test user accounts
- Various voice samples for speaker ID testing
- Background noise audio samples
- Test emergency contacts (non-real numbers)

## Automated Testing Strategy

### Unit Tests (Priority: High)
1. Wake word detection logic
2. Consent score calculations
3. Database operations
4. Encryption/decryption functions
5. Speaker identification algorithms

### Integration Tests (Priority: Medium)
1. Authentication flows
2. Consent session lifecycle
3. Emergency response chain
4. Database migrations

### UI Tests (Priority: Lower)
1. Critical user journeys
2. Onboarding flow
3. Consent mode selections
4. Emergency activation

## Test Execution Plan

### Phase 1: Safety Critical (Week 1)
- Emergency features
- Wake word detection
- Basic authentication

### Phase 2: Core Features (Week 2)
- Consent modes
- Session management
- Speaker identification

### Phase 3: Integration (Week 3)
- Partner pairing
- External APIs
- Notifications

### Phase 4: Polish (Week 4)
- UI/UX testing
- Performance testing
- Edge cases

## Success Criteria
- 100% pass rate for Priority 1 tests
- 95% pass rate for Priority 2-3 tests
- 90% pass rate for Priority 4-5 tests
- No critical bugs in production
- Wake word detection accuracy > 95%
- Speaker identification accuracy > 90%

## Notes
- Prioritize real device testing over simulators for audio features
- Test in various environments (quiet, noisy, outdoor)
- Include diverse testers for voice/accent coverage
- Document all safety-critical test failures immediately
