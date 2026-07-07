// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:saferyes/app.dart';
import 'package:saferyes/data/db/connection.dart';
import 'package:saferyes/data/recordings/recording_clip_key.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:saferyes/data/services/auth/firebase_auth_service.dart';
import 'package:saferyes/data/services/billing/in_app_purchase_billing_service.dart';
import 'package:saferyes/data/services/dispatch/geolocator_location_provider.dart';
import 'package:saferyes/data/services/dispatch/platform_dispatch_service.dart';
import 'package:saferyes/data/services/flic/flic_button_service.dart';
import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/data/services/listening/safeword_trial_service.dart';
import 'package:saferyes/data/services/listening/sherpa_listening_service.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_service.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/pairing/invite_link_receiver.dart';
import 'package:saferyes/data/services/pairing/qr_pairing_service.dart';
import 'package:saferyes/data/services/permissions/permission_service.dart';
import 'package:saferyes/data/services/push/push_notification_service.dart';
import 'package:saferyes/data/services/security/biometric_authenticator.dart';
import 'package:saferyes/data/services/session/platform_session_foreground_service.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart'
    show Scenario;
import 'package:saferyes/features/sti/health/health_document_import_service.dart';
import 'package:saferyes/features/sti/health/platform_health_records_service.dart';

/// Device entry point: wires the real platform implementations. Widget tests
/// construct [SaferYesApp] directly and get the simulated/local fallbacks.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase is auth-only. If it isn't configured yet (see
  // MANDATORY_INTEGRATION_SETUP §2) the app degrades to an on-device profile.
  AuthService authService = LocalAuthService();
  // Real cross-distance push once Firebase is up; a no-op (local-only) otherwise.
  PushNotificationService push = const NoopPushNotificationService();
  try {
    await Firebase.initializeApp();
    authService = FirebaseAuthService();
    // The FCM background-isolate handler must be registered before runApp.
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    final FirebasePushNotificationService realPush =
        FirebasePushNotificationService();
    await realPush.initialize();
    push = realPush;
  } on Exception {
    // No Firebase config — keep the local fallback (no cross-distance push).
  }

  // Real QR pairing crypto backed by the platform keychain/keystore. The
  // ECDH/agreement service is hoisted to a local (not just nested inside
  // `QrPairingService`) so the couple-sync recording link can reuse the very
  // same device identity/keys the pairing was established with.
  const SecureStore secureStore = FlutterSecureStore();
  final EcdhKeyService ecdhKeys = EcdhKeyService(store: secureStore);
  final QrPairingService qrPairingService = QrPairingService(
    keys: ecdhKeys,
    store: secureStore,
  );

  // The stable per-install pairing device id (secure-storage backed, minted on
  // first run). Feeds the SYMMETRIC linkId so both phones agree on one id, and
  // the couple-sync BLE role assignment.
  final String deviceId = await qrPairingService.deviceId();

  // This phone's at-rest clip key for the conflict recordings it seals
  // (generated + persisted in the keychain on first run).
  final List<int> clipKey = await loadOrCreateRecordingClipKey(secureStore);

  // On-device SQLCipher-encrypted settings store. If it can't be opened, run
  // without persistence rather than block launch.
  SettingsStore? settingsStore;
  try {
    settingsStore = SettingsStore(await openEncryptedAppDatabase());
  } on Exception {
    settingsStore = null;
  }

  // One shared Flic config repo: the button service records paired buttons into
  // it, and the couple-sync handler broadcasts/receives them so both phones know
  // the buttons at both bed locations.
  final FlicConfigRepository? flicConfig = settingsStore == null
      ? null
      : FlicConfigRepository(settingsStore);

  // One shared voiceprint store: the listening service reads it for
  // attribution, enrolment writes it, and the couple link mirrors this
  // device's own print to the partner's phone (and stores theirs) so BOTH
  // voices are enrolled on BOTH phones.
  final VoiceprintStore voiceprints = VoiceprintStore();

  // One shared on-device listening service: the live session uses it to detect
  // safewords + attribute the speaker, and onboarding enrols the voiceprint
  // through the very same instance (so its VoiceprintStore is the one that
  // attribution later reads back).
  final SherpaListeningService listening = SherpaListeningService(
    voiceprintStore: voiceprints,
  );

  runApp(
    SaferYesApp(
      // A REAL install starts as a new user — unpaired, no plan. The demo
      // scenarios (subscriber/covered) are for widget tests and previews
      // only; the subscriber default was leaking a fabricated paired state
      // onto devices as the hydration fallback.
      scenario: Scenario.newUser,
      authService: authService,
      // Real on-device safeword detection (needs `mise run models` + mic
      // permission) and real Face ID / fingerprint confirmation.
      listeningService: listening,
      biometricAuthenticator: LocalAuthAuthenticator(),
      // Real OS runtime-permission prompts for the onboarding permissions step.
      permissions: const PlatformPermissionService(),
      // Real mic capture + voiceprint enrolment for the onboarding voice step.
      voiceEnrollment: PlatformVoiceEnrollmentService(listening: listening),
      // The mandatory live speak-check (ASR + speaker-ID over the SAME
      // pipeline the session runs) that safewords must pass to be confirmed.
      safewordTrial: ListeningSafewordTrialService(listening: listening),
      voiceprints: voiceprints,
      // Receive side of partner invites: /j/<CODE> links open the app when
      // installed (App Links / Universal Links) and land in the pair step.
      inviteLinks: AppLinksInviteLinkSource(),
      // Real cross-distance push: subscribed to the couple's wake topic while
      // linked (FirebaseMessaging), so a relayed event reaches the partner even
      // when they're apart and BLE can't connect.
      push: push,
      qrPairingService: qrPairingService,
      settingsStore: settingsStore,
      // Device seams for the conflict-recording + couple-BLE-sync subsystem.
      // These stay null in widget tests (which build SaferYesApp directly), so
      // the coordinator is never stood up there.
      secureStore: secureStore,
      ecdhKeys: ecdhKeys,
      myDeviceId: deviceId,
      clipKey: clipKey,
      // Real StoreKit 2 / Play Billing. Purchases only succeed once the
      // saferyes_plus_annual / saferyes_plus_monthly products exist in the
      // stores (MANDATORY_INTEGRATION_SETUP §5); until then a purchase fails
      // closed and the plan stays put.
      billing: InAppPurchaseBillingService(),
      // Background listening: Android mic foreground service + iOS background
      // audio session, and a full-screen / time-sensitive alert that surfaces a
      // safeword heard while backgrounded (MANUAL_TESTING_REQUIRED §1b).
      sessionForeground: PlatformSessionForegroundService(),
      // Reads STD test results from Apple Health (clinical records) / Health Connect
      // for the STI verify flow (MANDATORY_INTEGRATION_SETUP §1c).
      healthRecords: PlatformHealthRecordsService(),
      // Imports STD results from an uploaded FHIR export / photo of a lab report.
      healthDocumentImport: PlatformHealthDocumentImportService(),
      // Flic 2 bystander button: single = start session, double = end, hold = SOS.
      flicButton: PlatformFlicButtonService(config: flicConfig),
      flicConfig: flicConfig,
      // Real emergency dispatch: "Call 911" dials, "Send the 911 text" opens a
      // composer prefilled with the captured location, and the GPS fix embedded
      // in it comes from the device (accurate regardless of any VPN). The silent
      // Neighbor 911 crowd raise remains a documented vendor seam.
      dispatch: const PlatformDispatchService(),
      location: const GeolocatorLocationProvider(),
    ),
  );
}
