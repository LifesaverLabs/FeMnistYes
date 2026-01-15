# App Store Readiness Gaps Analysis

*Generated: January 2026*

This document identifies gaps between the current Safeword codebase and the requirements for TestFlight (iOS) and Play Console Closed Testing (Android) approval.

---

## Executive Summary

| Category | Status | Blocker? |
|----------|--------|----------|
| Privacy Policy & ToS | PARTIAL | **YES - BLOCKER** |
| Age Rating & Content Classification | MISSING | **YES - BLOCKER** |
| Export Compliance (Encryption) | MISSING | **YES - BLOCKER** |
| App Store Metadata | MISSING | **YES - BLOCKER** |
| Permission Usage Descriptions | COMPLETE | No |
| App Functionality | WORKING | No |
| Emergency Services Disclaimers | MISSING | **YES - BLOCKER (Apple)** |
| Data Safety Declaration (Google) | MISSING | **YES - BLOCKER** |
| App Privacy Details (Apple) | PARTIAL | Needs completion |

---

## Category 1: Privacy Policy & Terms of Service

### Status: PARTIAL - BLOCKER

**What Exists:**
- In-app consent documents in `lib/features/user_consents/data/consent_default_documents.dart`
- Privacy Policy content embedded in app (lines 202-347)
- Terms & Conditions content embedded in app (lines 102-200)

**What's Missing:**
1. **Publicly accessible Privacy Policy URL** - Both Apple and Google require a URL that's accessible without app installation
2. **Publicly accessible Terms of Service URL** - Required for app store listings
3. **Placeholder dates** - Documents contain `[Date]` placeholders that need real dates
4. **Placeholder addresses** - Documents contain `[Company Address]` that needs real info
5. **Invalid email domains** - Uses `privacy@safewordcom` (missing `.org` or `.com`)

**Apple Requirements:**
- Privacy Policy URL required in App Store Connect
- Must be accessible without login
- Must accurately describe data collection practices

**Google Requirements:**
- Privacy Policy URL required in Play Console
- Must cover all data types declared in Data Safety section
- Must be accessible in user's language

**Fix Required:**
1. Host Privacy Policy and Terms at public URLs (e.g., `https://safeword.app/privacy`, `https://safeword.app/terms`)
2. Update placeholder values in consent documents
3. Ensure URLs are accessible before submission

---

## Category 2: Age Rating & Content Classification

### Status: MISSING - BLOCKER

**What's Missing:**
1. **IARC (International Age Rating Coalition) responses** - Required by Google Play
2. **App Store Content Ratings questionnaire** - Required by Apple
3. **Age gate implementation verification**

**Critical Considerations for This App:**
- App deals with sexual consent - requires mature content ratings
- App mentions "sexual assault prevention" - needs careful classification
- Emergency features - may affect rating
- Recording features - legal implications

**Expected Rating:**
- Apple: Likely 17+ due to mature themes
- Google: Likely "Mature 17+" or needs specific content warnings

**Fix Required:**
1. Complete Apple's age rating questionnaire honestly (will likely result in 17+)
2. Complete Google's IARC content rating questionnaire
3. Document that app requires age verification (18+) at signup

---

## Category 3: Export Compliance (Encryption)

### Status: MISSING - BLOCKER

**What This App Uses:**
- SQLCipher (SQLite encryption at rest)
- HTTPS/TLS for network communications
- Biometric authentication
- Cryptographic key management (ECDHKeyService)
- Voice embeddings (potentially encrypted)

**Apple Requirements:**
- Export Compliance documentation in App Store Connect
- Possible ECCN classification needed
- ITSAppUsesNonExemptEncryption key in Info.plist

**Current State:**
- No `ITSAppUsesNonExemptEncryption` key in Info.plist
- No export compliance documentation

**Fix Required:**
1. Add to `ios/Runner/Info.plist`:
   ```xml
   <key>ITSAppUsesNonExemptEncryption</key>
   <true/>
   ```
2. Complete Export Compliance questionnaire in App Store Connect
3. Determine if ECCN classification is needed (SQLCipher may qualify for mass market exemption)
4. Document encryption usage for Play Console

---

## Category 4: App Store Metadata & Screenshots

### Status: MISSING - BLOCKER

**What's Missing:**

### Apple App Store Connect:
- [ ] App Name (max 30 characters)
- [ ] Subtitle (max 30 characters)
- [ ] Promotional Text (max 170 characters)
- [ ] Description (max 4000 characters)
- [ ] Keywords (max 100 characters)
- [ ] Support URL
- [ ] Marketing URL
- [ ] Screenshots (6.7" iPhone - minimum 3, up to 10)
- [ ] Screenshots (6.5" iPhone - minimum 3)
- [ ] Screenshots (5.5" iPhone - minimum 3)
- [ ] iPad Pro screenshots (if universal)
- [ ] App Preview videos (optional but recommended)
- [ ] App Icon (1024x1024)

### Google Play Console:
- [ ] Title (max 30 characters)
- [ ] Short description (max 80 characters)
- [ ] Full description (max 4000 characters)
- [ ] Feature Graphic (1024 x 500)
- [ ] Phone screenshots (2-8 required)
- [ ] Tablet screenshots (if tablet-compatible)
- [ ] Hi-res icon (512 x 512)

**Fix Required:**
1. Create marketing copy for all store listings
2. Generate screenshots for all required device sizes
3. Create feature graphic for Play Store
4. Consider promotional video for both stores

---

## Category 5: Emergency Services Disclaimers

### Status: MISSING - BLOCKER (Apple especially strict)

**Why This Matters:**
- App integrates with Noonlight for emergency dispatch
- Wake word detection triggers emergency protocols
- Claims to help prevent sexual assault

**Apple Specific Concerns:**
- Apps claiming emergency functionality face extra scrutiny
- Must have clear disclaimers about service limitations
- Must not imply replacement for 911

**What's Needed:**
1. **In-app disclaimer** visible before using emergency features:
   - "This app is not a replacement for calling 911"
   - "Emergency response times may vary"
   - "Service requires internet connection"
   - "Noonlight integration requires separate subscription"

2. **App Store description disclaimer** about emergency feature limitations

3. **Terms of Service disclaimer** about:
   - No guaranteed emergency response
   - User responsibility to contact 911 directly in emergencies
   - Service availability limitations

**Fix Required:**
1. Add prominent disclaimer in onboarding
2. Add disclaimer before first emergency feature use
3. Include in App Store description
4. Update Terms of Service with explicit limitations

---

## Category 6: Google Play Data Safety Declaration

### Status: MISSING - BLOCKER

**Required Data Types to Declare:**
Based on codebase analysis, the following must be declared:

| Data Type | Collected | Shared | Purpose |
|-----------|-----------|--------|---------|
| Personal info (name, email) | Yes | No | Account creation |
| Location (precise) | Yes | Yes (emergency services) | Safety features |
| Location (approximate) | Yes | No | Recording compliance |
| Audio (voice recordings) | Yes | No | Wake word detection, safety recordings |
| Device identifiers | Yes | No | App functionality |
| App interactions | Yes | No | Analytics |
| Biometric data | Yes | No | Authentication |
| Calendar data | Yes | No | Partner sync |

**Security Practices to Declare:**
- Data encrypted in transit (TLS)
- Data encrypted at rest (SQLCipher)
- Data deletion available
- Data not sold

**Fix Required:**
1. Complete Data Safety form in Play Console
2. Ensure all declared practices match actual implementation
3. Update Privacy Policy to match declarations

---

## Category 7: Apple App Privacy Details

### Status: PARTIAL

**What Exists:**
- PrivacyInfo.xcprivacy files from dependencies (Firebase, GoogleMaps, etc.)

**What's Missing:**
- Custom PrivacyInfo.xcprivacy for Runner app
- App Store Connect privacy nutrition label responses

**Data Types to Declare:**
- Contact Info (email, phone for emergency contacts)
- Health & Fitness (if any health data is tracked)
- Location (precise location for emergency dispatch)
- Identifiers (device ID)
- Audio Data (voice recordings)
- Diagnostics (crash logs via Firebase)

**Fix Required:**
1. Complete App Privacy questionnaire in App Store Connect
2. Consider adding custom PrivacyInfo.xcprivacy to Runner target
3. Ensure consistency with in-app Privacy Policy

---

## Category 8: App Functionality Requirements

### Status: ACCEPTABLE for TestFlight/Closed Testing

**What Works:**
- Core consent flow screens functional
- Wake word detection operational
- Emergency features integrated
- Biometric authentication working
- Database encryption functional

**Known Issues (Non-blocking for closed testing):**
- Large app size (~231MB iOS, ~259MB Android debug)
- Partner sync not fully implemented
- Some UI polish needed

**Apple Review Considerations:**
- Must demonstrate core functionality during review
- Noonlight integration may require test account credentials
- Background audio needs justified explanation

---

## Category 9: Permission Justification Strings

### Status: COMPLETE

**iOS Info.plist Permissions:**
All required NSUsageDescription keys present:
- NSMicrophoneUsageDescription
- NSCameraUsageDescription
- NSLocationWhenInUseUsageDescription
- NSLocationAlwaysAndWhenInUseUsageDescription
- NSBluetoothAlwaysUsageDescription
- NSFaceIDUsageDescription
- NSPhotoLibraryUsageDescription
- NSSpeechRecognitionUsageDescription
- NSCalendarsUsageDescription
- NSMotionUsageDescription

**Android Permissions:**
All required permissions declared in AndroidManifest.xml with appropriate foreground service types.

**Status:** Ready for submission

---

## Category 10: App Signing & Distribution

### Status: PARTIAL

**iOS:**
- [ ] Apple Developer Program membership active
- [ ] App ID registered
- [ ] Provisioning profiles created
- [ ] Signing certificates valid

**Android:**
- [x] Keystore creation script exists (`android/create-release-keystore.sh`)
- [ ] Release keystore created and secured
- [ ] Play App Signing enabled

**Fix Required:**
1. Verify Apple Developer Program status
2. Create release signing configuration
3. Enable Play App Signing in Play Console

---

## Priority Action Items

### Immediate Blockers (Must fix before ANY submission):

1. **Host Privacy Policy & Terms of Service at public URLs**
   - Estimated effort: 1-2 hours (if hosting exists)
   - Blocker: Both Apple and Google

2. **Complete Age Rating Questionnaires**
   - Estimated effort: 30 minutes each platform
   - Blocker: Both Apple and Google

3. **Add Export Compliance to Info.plist**
   - Estimated effort: 5 minutes
   - Blocker: Apple

4. **Complete Google Data Safety Declaration**
   - Estimated effort: 1-2 hours
   - Blocker: Google

5. **Add Emergency Services Disclaimer**
   - Estimated effort: 2-4 hours
   - Blocker: Apple (high risk of rejection without)

### Before Public Release (Can do after closed testing):

6. **Create App Store Screenshots & Metadata**
   - Estimated effort: 4-8 hours
   - Note: Minimal metadata sufficient for TestFlight

7. **Complete Apple App Privacy Details**
   - Estimated effort: 1 hour

8. **Optimize App Size**
   - Estimated effort: 2-4 days
   - Note: Not blocking for testing, but affects user experience

---

## Recommended Submission Order

1. **TestFlight (iOS Closed Testing)**
   - Lower barrier than App Store
   - Can iterate quickly
   - Good for early testers
   - Still requires Privacy Policy URL

2. **Play Console Closed Testing (Android)**
   - Internal testing requires minimal setup
   - Closed testing requires Data Safety completion
   - Good for Android-first testers

---

## References

- [Apple App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Google Play Developer Policy Center](https://play.google.com/about/developer-content-policy/)
- [Apple Export Compliance](https://developer.apple.com/documentation/security/complying_with_encryption_export_regulations)
- [Google Data Safety Form](https://support.google.com/googleplay/android-developer/answer/10787469)

---

*This analysis is based on codebase inspection as of January 2026. Requirements may have changed. Always verify current platform requirements before submission.*
