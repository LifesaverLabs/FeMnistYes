// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:saferyes/core/theme/sy_theme.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/ledger/audit_ledger.dart';
import 'package:saferyes/data/ledger/secure_ledger_signer.dart';
import 'package:saferyes/data/ledger/settings_ledger_store.dart';
import 'package:saferyes/data/repositories/account_eraser.dart';
import 'package:saferyes/data/repositories/paired_partner_repository.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:saferyes/data/services/auth/firebase_auth_service.dart'
    show FirebaseAuthService;
import 'package:saferyes/data/services/billing/billing_service.dart';
import 'package:saferyes/data/services/billing/in_app_purchase_billing_service.dart'
    show InAppPurchaseBillingService;
import 'package:saferyes/data/services/billing/stub_billing_service.dart'
    show StubBillingService;
import 'package:saferyes/data/services/dispatch/dispatch_service.dart';
import 'package:saferyes/data/services/dispatch/geolocator_location_provider.dart'
    show GeolocatorLocationProvider;
import 'package:saferyes/data/services/dispatch/location_provider.dart';
import 'package:saferyes/data/services/dispatch/platform_dispatch_service.dart'
    show PlatformDispatchService;
import 'package:saferyes/data/services/dispatch/stub_dispatch_service.dart'
    show StubDispatchService;
import 'package:saferyes/data/services/flic/flic_button_service.dart';
import 'package:saferyes/data/services/flic/flic_config.dart';
import 'package:saferyes/data/services/listening/safeword_trial_service.dart';
import 'package:saferyes/data/services/listening/voice_enrollment_service.dart';
import 'package:saferyes/data/services/listening/voiceprint_store.dart';
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/pairing/ble_transport_opener.dart';
import 'package:saferyes/data/services/pairing/couple_sync_service.dart';
import 'package:saferyes/data/services/pairing/ecdh_key_service.dart';
import 'package:saferyes/data/services/pairing/invite_link_receiver.dart';
import 'package:saferyes/data/services/pairing/invite_service.dart';
import 'package:saferyes/data/services/pairing/pairing_role.dart';
import 'package:saferyes/data/services/pairing/qr_pairing_service.dart';
import 'package:saferyes/data/services/permissions/permission_service.dart';
import 'package:saferyes/data/services/push/cloud_relay_transport.dart';
import 'package:saferyes/data/services/push/firestore_cloud_relay_gateway.dart';
import 'package:saferyes/data/services/push/push_notification_service.dart';
import 'package:saferyes/data/services/safety/trusted_contact_invite_service.dart';
import 'package:saferyes/data/services/security/biometric_authenticator.dart';
import 'package:saferyes/data/services/security/pin_store.dart';
import 'package:saferyes/data/services/session/platform_session_foreground_service.dart'
    show PlatformSessionForegroundService;
import 'package:saferyes/data/services/session/session_foreground_service.dart';
import 'package:saferyes/domain/common.dart' show Speaker;
import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/birth_control/screens/birth_control_screen.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/bond/screens/bond_screen.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';
import 'package:saferyes/features/check_in/screens/check_in_screen.dart';
import 'package:saferyes/features/check_in/screens/fresh_sign_screen.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/closeness/screens/closeness_sheet.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/ground_rules/screens/ground_rules_screen.dart';
import 'package:saferyes/features/home/screens/home_screen.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
import 'package:saferyes/features/journal/data/journal_entry_store.dart';
import 'package:saferyes/features/journal/models/journal_entry.dart';
import 'package:saferyes/features/journal/models/journal_note.dart';
import 'package:saferyes/features/journal/screens/journal_screen.dart';
import 'package:saferyes/features/morning_after/cubit/morning_after_cubit.dart';
import 'package:saferyes/features/morning_after/screens/morning_after_screen.dart';
import 'package:saferyes/features/onboarding/cubit/onboarding_cubit.dart';
import 'package:saferyes/features/onboarding/screens/onboarding_host.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/pairing_screen.dart';
import 'package:saferyes/features/partnership/screens/partner_screen.dart';
import 'package:saferyes/features/partnership/screens/plan_screen.dart';
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/features/places/models/place.dart' show Place;
import 'package:saferyes/features/places/screens/places_screen.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/screens/profile_screen.dart';
import 'package:saferyes/features/profile/screens/profile_sections.dart';
import 'package:saferyes/features/recordings/capture/clip_cipher.dart';
import 'package:saferyes/features/recordings/capture/mic_pcm_source.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_repository.dart';
import 'package:saferyes/features/recordings/couple_link_coordinator.dart';
import 'package:saferyes/features/recordings/playback/clip_audio_player.dart';
import 'package:saferyes/features/recordings/sync/drift_recording_store.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';
import 'package:saferyes/features/safety/cubit/training_cubit.dart';
import 'package:saferyes/features/safety/flic_button_coordinator.dart';
import 'package:saferyes/features/safety/screens/safety_screen.dart';
import 'package:saferyes/features/safety/screens/sos_screen.dart';
import 'package:saferyes/features/safety/screens/training_screen.dart';
import 'package:saferyes/features/safety/screens/trusted_contact_screen.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_cubit.dart';
import 'package:saferyes/features/security/cubit/security_cubit.dart';
import 'package:saferyes/features/security/screens/biometric_gate_overlay.dart';
import 'package:saferyes/features/security/screens/security_screen.dart';
import 'package:saferyes/features/session/cubit/session_cubit.dart';
import 'package:saferyes/features/session/screens/start_sheet.dart';
import 'package:saferyes/features/shell/cubit/nav_cubit.dart';
import 'package:saferyes/features/shell/root_shell.dart';
import 'package:saferyes/features/sti/cubit/sti_copy.dart';
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/health/consumer_health_consent.dart';
import 'package:saferyes/features/sti/health/health_document_import_service.dart';
import 'package:saferyes/features/sti/health/health_records_service.dart';
import 'package:saferyes/features/sti/health/platform_health_records_service.dart'
    show PlatformHealthRecordsService;
import 'package:saferyes/features/sti/screens/sti_disclosure_screen.dart';
import 'package:saferyes/features/sti/screens/sti_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart' show launchUrl;
import 'package:uuid/uuid.dart';

/// Root widget of the Safer Yes app: the shared [Clock] provider, the cubit
/// composition root, the themed [MaterialApp], and the [RootShell] hosting the
/// five tab surfaces.
///
/// Dependencies are injectable so widget tests can supply a [FixedClock],
/// a demo [Scenario], and disable the [SessionCubit] ticker.
class SaferYesApp extends StatelessWidget {
  const SaferYesApp({
    super.key,
    this.clock = const SystemClock(),
    this.scenario = Scenario.subscriber,
    this.enableSessionTicker = true,
    this.authService,
    this.listeningService,
    this.biometricAuthenticator,
    this.permissions,
    this.voiceEnrollment,
    this.safewordTrial,
    this.voiceprints,
    this.inviteLinks,
    this.qrPairingService,
    this.settingsStore,
    this.secureStore,
    this.ecdhKeys,
    this.myDeviceId,
    this.clipKey,
    this.billing,
    this.sessionForeground,
    this.healthRecords,
    this.healthDocumentImport,
    this.flicButton,
    this.flicConfig,
    this.push,
    this.dispatch,
    this.location,
  });

  final Clock clock;
  final Scenario scenario;
  final bool enableSessionTicker;

  /// Authentication backend. Null falls back to [LocalAuthService] (demo /
  /// tests); the device entry point (`main`) injects [FirebaseAuthService].
  final AuthService? authService;

  /// On-device safeword listening. Null falls back to the simulated service
  /// (demo / tests); `main` injects the real `SherpaListeningService`.
  final ListeningService? listeningService;

  /// Real OS biometric prompt. Null runs the simulated gate scan (demo /
  /// tests); `main` injects `LocalAuthAuthenticator`. Also drives the
  /// onboarding biometric-unlock enrolment.
  final BiometricAuthenticator? biometricAuthenticator;

  /// Real OS runtime-permission prompts for the onboarding permissions step.
  /// Null keeps the simulated grant (demo / tests); `main` injects
  /// [PlatformPermissionService].
  final PermissionService? permissions;

  /// Real voiceprint enrolment for the onboarding voice step (records the mic
  /// and enrols via the shared listening service). Null keeps the simulated
  /// counter (demo / tests); `main` injects [PlatformVoiceEnrollmentService].
  final VoiceEnrollmentService? voiceEnrollment;

  /// Live safeword speak-check over the real listening pipeline: chosen
  /// safewords are only confirmed once the ASR heard them AND the voiceprint
  /// matched the speaker. Null simulates a pass (demo / tests); `main`
  /// injects [ListeningSafewordTrialService].
  final SafewordTrialService? safewordTrial;

  /// The device's enrolled voiceprints, shared between the listening service
  /// and the couple link so each phone can mirror its own print to the
  /// partner. Null in demo/tests (no live link, simulated listening).
  final VoiceprintStore? voiceprints;

  /// Inbound `/j/<CODE>` invite deep links (verified App Links / Universal
  /// Links). Null in demo/tests — no platform link stream.
  final InviteLinkSource? inviteLinks;

  /// Real QR pairing crypto (ECDH + signed payload). Null switches the
  /// pairing UI to its simulated affordance (demo / tests); `main` injects
  /// a device-backed [QrPairingService].
  final QrPairingService? qrPairingService;

  /// On-device SQLCipher-encrypted settings store. Null runs the persistence-
  /// capable cubits purely in memory (demo / tests); `main` injects a store
  /// backed by the encrypted database so settings survive restarts.
  final SettingsStore? settingsStore;

  /// Platform keychain/keystore for the couple-sync recording link (the
  /// persisted per-partner session key). Null in demo/tests → no live link.
  final SecureStore? secureStore;

  /// The device's long-lived ECDH/Ed25519 identity, reused to sign couple-sync
  /// envelopes on the recording link. Null in demo/tests.
  final EcdhKeyService? ecdhKeys;

  /// This install's stable pairing device id. Feeds the symmetric linkId and
  /// the BLE role assignment. Null in demo/tests.
  final String? myDeviceId;

  /// This phone's 32-byte at-rest clip key for the recordings it seals. Null in
  /// demo/tests.
  final List<int>? clipKey;

  /// Subscription billing backend. Null falls back to [StubBillingService]
  /// (demo / tests grant instantly); `main` injects [InAppPurchaseBillingService]
  /// so real StoreKit 2 / Play purchases gate the plan.
  final BillingService? billing;

  /// Keeps safeword listening alive in the background and brings a detected
  /// safeword to the front. Null → no-op (demo / tests); `main` injects
  /// [PlatformSessionForegroundService].
  final SessionForegroundService? sessionForeground;

  /// Reads STD test results from Apple Health / Health Connect for the STI verify
  /// flow. Null → the unavailable stub (demo / tests fall back to illustrative
  /// panels); `main` injects [PlatformHealthRecordsService].
  final HealthRecordsService? healthRecords;

  /// Imports STD results from an uploaded document (FHIR export / photo OCR).
  /// Null → demo/tests keep the illustrative parse; `main` injects the platform
  /// one.
  final HealthDocumentImportService? healthDocumentImport;

  /// Flic 2 bystander button (single = start session, double = end, hold = SOS).
  /// Null → no button (demo / tests); `main` injects [PlatformFlicButtonService].
  final FlicButtonService? flicButton;

  /// The couple's Flic-button config, couple-synced so both phones know the
  /// buttons at both bed locations. Shared with [flicButton]; `main` builds one.
  final FlicConfigRepository? flicConfig;

  /// Real cross-distance push (FCM). Null in demo/tests keeps notifications
  /// local; `main` injects [FirebasePushNotificationService]. Subscribed to the
  /// couple's wake topic while linked (via [CoupleLinkCoordinator]).
  final PushNotificationService? push;

  /// Emergency-dispatch backend for the SOS flow. Null falls back to the inert
  /// [StubDispatchService] (demo / tests); `main` injects [PlatformDispatchService]
  /// so "Call 911" dials and "Send the 911 text" opens a prefilled composer.
  final DispatchService? dispatch;

  /// Device GPS for SOS dispatch. Null falls back to [NoLocationProvider] (no
  /// fix in demo / tests); `main` injects [GeolocatorLocationProvider] so the
  /// 911 text carries exact coordinates.
  final LocationProvider? location;

  @override
  Widget build(final BuildContext context) {
    // Local so the null check promotes inside the closures below.
    final SettingsStore? store = settingsStore;
    // One durable, device-signed audit ledger for the whole app (SOS events,
    // sealed clips). Backed by the encrypted settings store; null (unrecorded)
    // in demo/tests with no store. Records are hash-chained AND signed by a
    // hardware-held EC P-256 key (iOS Secure Enclave / Android Keystore) via
    // SecureLedgerSigner, so an exported ledger verifies offline
    // (LedgerSignatureVerifier). Signing fails soft if the platform channel is
    // absent — the chain stays tamper-evident.
    final AuditLedger? ledger = store == null
        ? null
        : AuditLedger(
            store: SettingsBackedLedgerStore(store),
            signer: const SecureLedgerSigner(),
            clock: clock,
          );
    // Real salted-hash PIN storage when the platform keychain is available
    // (device); null keeps the prototype's count-only PIN flows (demo/tests).
    final SecureStore? secure = secureStore;
    final PinStore? pins = secure == null ? null : PinStore(store: secure);
    return Provider<Clock>.value(
      value: clock,
      child: Provider<AuthService>.value(
        value: authService ?? LocalAuthService(),
        child: Provider<QrPairingService?>.value(
          value: qrPairingService,
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => NavCubit()),
              BlocProvider(
                create: (_) =>
                    IdentityCubit(clock: clock, store: settingsStore),
              ),
              BlocProvider(
                create: (final ctx) => PartnershipCubit(
                  scenario: scenario,
                  clock: clock,
                  store: settingsStore,
                  myAge: () => ctx.read<IdentityCubit>().myAge,
                  myStateCode: () => ctx.read<IdentityCubit>().myStateCode,
                  // Symmetric linkId across both phones (composition root only).
                  myDeviceId: myDeviceId,
                  // Capture the partner's durable recording consent live on pairing
                  // (no store in demo/tests → null → no-op).
                  recordingAuthorization: store == null
                      ? null
                      : RecordingAuthorization(
                          RecordingConsentRepository(store),
                        ),
                  // Real store billing on device; null → StubBillingService.
                  billing: billing,
                ),
              ),
              BlocProvider(
                create: (final ctx) => OnboardingCubit(
                  identity: ctx.read<IdentityCubit>(),
                  // Real provider sign-in: the ambient AuthService is the injected
                  // FirebaseAuthService on device, LocalAuthService in demo/tests.
                  authService: ctx.read<AuthService>(),
                  // Accepting the T&C establishes conflict-recording consent;
                  // persist it on device (no store in demo/tests → no-op).
                  onTermsAccepted: store == null
                      ? null
                      : () =>
                            RecordingAuthorization(
                              RecordingConsentRepository(store),
                            ).acceptTerms(
                              termsVersion: kRecordingTermsVersion,
                              now: clock.now(),
                            ),
                  planSnapshot: () {
                    final PartnershipState p = ctx
                        .read<PartnershipCubit>()
                        .state;
                    return (
                      plan: p.plan,
                      paired: p.paired,
                      trialActive: p.trialActive,
                    );
                  },
                  // First-run gate: hydrate the persisted completion flag and show
                  // onboarding until it's done (no store in demo/tests → never
                  // hydrates → the shell shows directly).
                  store: settingsStore,
                  // Real OS permission prompts + biometric enrolment on device;
                  // null in demo/tests keeps the simulated grants.
                  permissions: permissions,
                  biometric: biometricAuthenticator,
                  // Real mic capture + voiceprint enrolment on device.
                  voiceEnrollment: voiceEnrollment,
                  // The mandatory live speak-check: safewords are only
                  // confirmed once they are heard AND attributed on-device.
                  safewordTrial: safewordTrial,
                  // Real personalized invite link + OS share sheet on device;
                  // null keeps the prototype's placeholder + toast.
                  invite: store == null
                      ? null
                      : ShareInviteService(store: store),
                  // The lock step actually stores the backup PIN the gate's
                  // fallback verifies against.
                  pins: pins,
                ),
              ),
              BlocProvider(
                create: (_) => SessionCubit(
                  clock: clock,
                  tickerEnabled: enableSessionTicker,
                  store: settingsStore,
                  // Real sherpa listening on device; simulated in demo/tests
                  // (MANUAL_TESTING_REQUIRED §1).
                  listening: listeningService ?? SimulatedListeningService(),
                  // Keeps listening alive in the background + brings a safeword to
                  // the front. Null → no-op (demo/tests); `main` injects the real one.
                  foreground: sessionForeground,
                ),
              ),
              BlocProvider(
                // A real phone must never boot with the fabricated demo
                // journal (fake sessions, notes, score trend) — devices start
                // empty and fill with REAL entries recorded at session end,
                // persisted in the encrypted drift DB; the seeds are
                // preview/widget-test affordances.
                create: (_) => store == null
                    ? JournalCubit(clock: clock)
                    : JournalCubit(
                        clock: clock,
                        store: settingsStore,
                        entries: const <JournalEntry>[],
                        notes: const <String, JournalNote>{},
                        entryStore: DriftJournalEntryStore(store.db),
                        partnerName: () async =>
                            (await PairedPartnerRepository(store).load())?.name,
                      ),
              ),
              BlocProvider(
                // Real sealed-clip playback + own-copy delete on device:
                // newest sealed recording from the drift store, decrypted
                // with the couple clip key, played via just_audio; replays
                // and delete requests ride the couple link. Null seams keep
                // the prototype's demo state machine.
                create: (_) => (store == null || clipKey == null)
                    ? ClipCubit()
                    : ClipCubit(
                        store: DriftRecordingStore(store.db),
                        cipher: ClipCipher(clipKey!),
                        player: JustAudioClipPlayer(),
                        settings: store,
                        ledger: ledger,
                        clock: clock,
                      ),
              ),
              BlocProvider(
                // Real GPS capture on device, and a device NEVER starts with
                // the fabricated demo places (fake addresses + door codes) —
                // those are for previews/tests only.
                create: (_) => PlacesCubit(
                  clock: clock,
                  location: location,
                  places: location == null ? null : const <Place>[],
                ),
              ),
              BlocProvider(create: (_) => CheckInCubit(store: settingsStore)),
              BlocProvider(create: (_) => ClosenessCubit(store: settingsStore)),
              BlocProvider(
                create: (_) => ConsentPulseCubit(store: settingsStore),
              ),
              BlocProvider(
                create: (_) =>
                    GroundRulesCubit(store: settingsStore, clock: clock),
              ),
              BlocProvider(
                create: (_) => BirthControlCubit(store: settingsStore),
              ),
              BlocProvider(
                // Persisted feedback/sealed records + the REAL prefilled
                // 911 SMS composer for the police-text request on device.
                create: (_) => MorningAfterCubit(
                  store: settingsStore,
                  dispatch: dispatch,
                  clock: clock,
                ),
              ),
              BlocProvider(
                create: (_) => StiCubit(
                  store: store,
                  health: healthRecords,
                  documentImport: healthDocumentImport,
                  // Name the platform's real health source: Google Health Connect
                  // on Android, Apple Health on iOS (the default was iOS-only, so
                  // Android showed "Apple Health" incorrectly).
                  healthAppName: defaultTargetPlatform == TargetPlatform.iOS
                      ? stiHealthAppIos
                      : stiHealthAppAndroid,
                  // MHMDA: separate, explicit, recorded consent gates the health
                  // records read (null in demo/tests → gate skipped).
                  healthConsent: store == null
                      ? null
                      : ConsumerHealthConsentRepository(store, clock: clock),
                  // Audit trail for health-data consent, read, and deletion.
                  ledger: ledger,
                ),
              ),
              BlocProvider(create: (_) => BondCubit(store: settingsStore)),
              BlocProvider(
                // Real SOS events append to the durable ledger. On device the
                // injected [PlatformDispatchService] dials/texts 911 and the
                // [GeolocatorLocationProvider] captures the GPS fix embedded in that
                // text; both are null in demo/tests (stub dispatch + no fix). The
                // silent Neighbor 911 crowd raise stays a documented vendor seam
                // (MANDATORY_INTEGRATION_SETUP.md).
                create: (_) => SafetyCubit(
                  store: settingsStore,
                  ledger: ledger,
                  dispatch: dispatch,
                  location: location,
                  invite: const SharePlusTrustedContactInviteService(),
                ),
              ),
              BlocProvider(
                create: (final ctx) => TrainingCubit(
                  onDrillComplete: () =>
                      ctx.read<BondCubit>().markDrillComplete(),
                ),
              ),
              BlocProvider(create: (_) => SecurityCubit(pins: pins)),
              BlocProvider(
                create: (final ctx) => BiometricGateCubit(
                  authenticator: biometricAuthenticator,
                  // Real backup-PIN verification (fail-closed without a
                  // stored PIN); the DURESS PIN opens the gate normally on
                  // screen while silently raising the quiet SOS.
                  pinVerifier: pins?.verify,
                  onDuress: () => unawaited(ctx.read<SafetyCubit>().sosQuiet()),
                ),
              ),
              BlocProvider(
                // The bystander-button pairing flow drives the real Flic scan when
                // a service is injected (device); `null` keeps the simulated flow.
                create: (final ctx) => ProfileCubit(
                  store: settingsStore,
                  flicButton: flicButton,
                  clock: clock,
                  // Real delivery: opens the OS mail composer prefilled to
                  // the feedback inbox. Null (demo/tests) keeps the flag.
                  sendFeedback: (final subject, final body) => launchUrl(
                    Uri(
                      scheme: 'mailto',
                      path: 'feedback@saferyes.app',
                      queryParameters: <String, String>{
                        'subject': subject,
                        'body': body,
                      },
                    ),
                  ),
                  // Real re-record + the live speak-check for changed words
                  // and the voice check; null keeps the simulated flows.
                  voiceEnrollment: voiceEnrollment,
                  safewordTrial: safewordTrial,
                  // REAL account deletion: DB + voiceprints + keychain +
                  // cloud identity, then back to onboarding. Null (demo /
                  // widget tests) keeps the state-only flip.
                  onDeleteAccount:
                      (store == null || secure == null || voiceprints == null)
                      ? null
                      : () async {
                          // Read both before the await: no BuildContext use
                          // across the async gap.
                          final AuthService auth = ctx.read<AuthService>();
                          final OnboardingCubit onboarding = ctx
                              .read<OnboardingCubit>();
                          await AccountEraser(
                            db: store.db,
                            secureStore: secure,
                            voiceprints: voiceprints!,
                            auth: auth,
                          ).eraseAll();
                          onboarding.restartAfterSignOut();
                        },
                ),
              ),
            ],
            child: MaterialApp(
              onGenerateTitle: (final ctx) => AppLocalizations.of(ctx).appTitle,
              debugShowCheckedModeBanner: false,
              theme: SyTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              // The biometric gate sits above the Navigator so it covers pushed
              // routes and sheets (spec 07 §4.24).
              builder: (final ctx, final child) =>
                  Stack(children: [?child, const BiometricGateOverlay()]),
              // First-run onboarding gates the app shell; once complete, the shell
              // (with its recording/BLE link host) shows.
              home: InviteLinkHost(
                source: inviteLinks,
                child: OnboardingGate(
                  child: FlicButtonHost(
                    service: flicButton,
                    child: CoupleLinkHost(
                      store: store,
                      secureStore: secureStore,
                      voiceprints: voiceprints,
                      keys: ecdhKeys,
                      deviceId: myDeviceId,
                      clipKey: clipKey,
                      ledger: ledger,
                      clock: clock,
                      flicConfig: flicConfig,
                      push: push,
                      child: const RootShellHost(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Composition-root host that activates the conflict-recording + couple-BLE-
/// sync subsystem for the life of the app shell.
///
/// It stands up exactly one [CoupleLinkCoordinator] — wired to the live cubits
/// and the real device seams (BLE transport, microphone buffer, persisted
/// session key, at-rest clip key, audit ledger) — and starts it, so the couple
/// link follows the pairing lifecycle. The coordinator is built ONLY when the
/// full device dependency set is present ([store], [secureStore], [deviceId],
/// [clipKey]); in demo/tests (any of them null) this is a transparent
/// pass-through with no live recording, so widget tests that build [SaferYesApp]
/// with `settingsStore: null` are unaffected.
///
/// The partner identity the live link needs — device id, agreement/signing
/// keys, and the session-key reference — is loaded from the durable
/// [PairedPartnerRepository] (written at pair time), so an already-`paired`
/// launch re-establishes the link ACROSS RESTART rather than fail-closing on a
/// missing (previously transient) partner id.
///
/// Recording stays fail-closed: the coordinator only decides *when a link
/// exists*; every capture still runs through [RecordingAuthorization]. And when
/// the per-partner crypto needed for a live link isn't reachable (no durable
/// partner, or no persisted session key), the transport/session-key seams throw
/// rather than fabricate a key — no key ⇒ no transport ⇒ no recording.
class CoupleLinkHost extends StatefulWidget {
  const CoupleLinkHost({
    required this.child,
    required this.clock,
    super.key,
    this.store,
    this.secureStore,
    this.keys,
    this.deviceId,
    this.clipKey,
    this.ledger,
    this.flicConfig,
    this.push,
    this.voiceprints,
  });

  final Widget child;
  final Clock clock;
  final SettingsStore? store;
  final SecureStore? secureStore;

  /// Shared voiceprint store: the couple link mirrors this device's own
  /// print to the partner (and receives theirs) while connected.
  final VoiceprintStore? voiceprints;
  final EcdhKeyService? keys;
  final String? deviceId;
  final List<int>? clipKey;
  final AuditLedger? ledger;
  final FlicConfigRepository? flicConfig;
  final PushNotificationService? push;

  @override
  State<CoupleLinkHost> createState() => _CoupleLinkHostState();
}

class _CoupleLinkHostState extends State<CoupleLinkHost> {
  CoupleLinkCoordinator? _coordinator;

  /// Watches paired→unpaired transitions so a severed link forgets the
  /// persisted session key (the durable partner record is cleared by the cubit;
  /// the secure-storage key is this composition root's to drop). Null in
  /// demo/tests where no live link is stood up.
  StreamSubscription<PartnershipState>? _pairedSub;
  bool _wasPaired = false;

  /// Secure-storage ref of the session key currently in use, cached whenever a
  /// durable partner is loaded so the key can be forgotten on unlink even after
  /// the durable record itself has been cleared.
  String? _sessionKeyRef;

  @override
  void initState() {
    super.initState();
    final SettingsStore? store = widget.store;
    final SecureStore? secureStore = widget.secureStore;
    final String? deviceId = widget.deviceId;
    final List<int>? clipKey = widget.clipKey;
    // No persistence or no device crypto ⇒ no live recording (demo/tests).
    if (store == null ||
        secureStore == null ||
        deviceId == null ||
        clipKey == null) {
      return;
    }
    unawaited(_activate(store, secureStore, deviceId, clipKey));
  }

  /// Stands up the coordinator once the durable partner has been loaded, so the
  /// partner's signing key (persisted at pair time) is available across restart
  /// for inbound author-verification. Runs after an async load, so it bails if
  /// the host was disposed meanwhile.
  Future<void> _activate(
    final SettingsStore store,
    final SecureStore secureStore,
    final String deviceId,
    final List<int> clipKey,
  ) async {
    final PairedPartnerRepository repo = PairedPartnerRepository(store);
    final DurablePairedPartner? partner = await repo.load();
    if (!mounted) {
      return;
    }
    _sessionKeyRef = partner?.sharedSecretRef;

    final PartnershipCubit partnership = context.read<PartnershipCubit>();
    _wasPaired = partnership.state.paired;
    _pairedSub = partnership.stream.listen(
      (final state) => _onPairedState(state, secureStore),
    );

    final CoupleLinkCoordinator coordinator = CoupleLinkCoordinator(
      partnership: partnership,
      groundRules: context.read<GroundRulesCubit>(),
      bond: context.read<BondCubit>(),
      session: context.read<SessionCubit>(),
      flicConfig: widget.flicConfig,
      voiceprints: widget.voiceprints,
      clips: context.read<ClipCubit>(),
      closeness: context.read<ClosenessCubit>(),
      sti: context.read<StiCubit>(),
      push: widget.push,
      recordingStore: DriftRecordingStore(store.db),
      authorization: RecordingAuthorization(RecordingConsentRepository(store)),
      buildBuffer: buildMicRollingBuffer,
      clipKey: clipKey,
      linkId: () => partnership.state.linkId ?? '',
      deviceId: deviceId,
      newId: () => const Uuid().v4(),
      clock: widget.clock,
      ledger: widget.ledger,
      keys: widget.keys,
      // The partner's Ed25519 signing key now persists across restarts (loaded
      // above), so inbound author-verification is armed on an already-paired
      // launch; null only until the first pairing of the session.
      partnerSigningKeyBase64: partner?.signingPublicKeyBase64,
      openTransport: () =>
          _openTransport(repo, deviceId, () => partnership.state.linkId ?? ''),
      sessionKey: () => _sessionKey(repo, secureStore),
    )..start();
    _coordinator = coordinator;
  }

  /// Opens the live BLE transport for the durable partner. Fail-closed: with no
  /// persisted partner (never paired, or unlinked) this throws instead of
  /// touching the radio, so no link (and no recording) can come up.
  Future<DisposableSyncTransport> _openTransport(
    final PairedPartnerRepository repo,
    final String ownDeviceId,
    final String Function() linkId,
  ) async {
    final DurablePairedPartner? partner = await repo.load();
    final String? partnerId = partner?.partnerId;
    if (partnerId == null || partnerId.isEmpty) {
      throw StateError(
        'No durable partner identity — couple-sync link stays closed.',
      );
    }
    _sessionKeyRef = partner!.sharedSecretRef;
    final DisposableSyncTransport ble = await openBleTransport(
      role: pairingRoleFor(
        ownDeviceId: ownDeviceId,
        partnerDeviceId: partnerId,
      ),
    );
    // With Firebase up (push injected), also run the cloud relay so the same
    // sealed frames reach the partner when apart. BLE is first, so a near
    // partner gets it over BLE and an apart one falls through to the cloud.
    final String id = linkId();
    if (widget.push == null || id.isEmpty) {
      return ble;
    }
    final CloudRelaySyncTransport cloud = CloudRelaySyncTransport(
      gateway: FirestoreCloudRelayGateway(linkId: id),
      ownDeviceId: ownDeviceId,
    );
    return CompositeSyncTransport(
      direct: <DisposableSyncTransport>[ble],
      relay: <DisposableSyncTransport>[cloud],
    );
  }

  /// Loads the AES-256-GCM couple-sync session key persisted by
  /// `QrPairingService.derivePairing` at pairing time, named by the durable
  /// partner's [DurablePairedPartner.sharedSecretRef]. Fail-closed: no durable
  /// partner or no stored key ⇒ throws ⇒ no link, no recording (never a
  /// fabricated key).
  Future<List<int>> _sessionKey(
    final PairedPartnerRepository repo,
    final SecureStore secureStore,
  ) async {
    final DurablePairedPartner? partner = await repo.load();
    if (partner == null) {
      throw StateError('No durable partner — cannot load couple-sync key.');
    }
    _sessionKeyRef = partner.sharedSecretRef;
    final String? stored = await secureStore.read(partner.sharedSecretRef);
    if (stored == null || stored.isEmpty) {
      throw StateError(
        'No persisted session key for partner ${partner.partnerId}.',
      );
    }
    return base64Url.decode(stored);
  }

  /// On the paired→unpaired edge, forgets the persisted session key so a severed
  /// link truly drops the partner's key material (the cubit already cleared the
  /// durable partner record). Uses the cached ref because the record may already
  /// be gone by the time this fires.
  void _onPairedState(
    final PartnershipState state,
    final SecureStore secureStore,
  ) {
    if (state.paired == _wasPaired) {
      return;
    }
    _wasPaired = state.paired;
    if (state.paired) {
      return;
    }
    final String? ref = _sessionKeyRef;
    _sessionKeyRef = null;
    if (ref != null && ref.isNotEmpty) {
      unawaited(secureStore.delete(ref));
    }
    // The partner's voiceprint is their biometric data — an unlink forgets it
    // the same way it forgets their key material.
    final VoiceprintStore? voiceprints = widget.voiceprints;
    if (voiceprints != null) {
      unawaited(voiceprints.remove(Speaker.partner));
    }
  }

  @override
  void dispose() {
    // Tears down the coordinator and the live link. StatefulWidget.dispose is
    // synchronous, so this fire-and-forgets the async teardown.
    unawaited(_pairedSub?.cancel());
    _pairedSub = null;
    unawaited(_coordinator?.dispose());
    _coordinator = null;
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => widget.child;
}

/// Hosts the [RootShell] with a screen per [SyTab]. The SOS flow and the
/// safeword flash wiring are built in later slices.
/// Stands up the Flic 2 button coordinator when a real service is injected:
/// single press starts a session (→ listening), double press ends it, a hold
/// raises SOS. A no-op passthrough in demo / tests.
class FlicButtonHost extends StatefulWidget {
  const FlicButtonHost({required this.service, required this.child, super.key});

  final FlicButtonService? service;
  final Widget child;

  @override
  State<FlicButtonHost> createState() => _FlicButtonHostState();
}

/// Composition-root host for the invite deep-link receive side: forwards
/// every inbound `/j/<CODE>` link (including the app-launching one) to the
/// ambient [OnboardingCubit] so the pair step can acknowledge the invite.
/// A transparent pass-through when no [source] is injected (demo / tests).
class InviteLinkHost extends StatefulWidget {
  const InviteLinkHost({required this.child, super.key, this.source});

  final Widget child;
  final InviteLinkSource? source;

  @override
  State<InviteLinkHost> createState() => _InviteLinkHostState();
}

class _InviteLinkHostState extends State<InviteLinkHost> {
  StreamSubscription<Uri>? _sub;

  @override
  void initState() {
    super.initState();
    final InviteLinkSource? source = widget.source;
    if (source == null) {
      return;
    }
    final OnboardingCubit onboarding = context.read<OnboardingCubit>();
    _sub = source.uris.listen((final uri) {
      final String? code = InviteLinks.codeFromUri(uri);
      if (code != null && !onboarding.isClosed) {
        onboarding.receiveInviteCode(code);
      }
    });
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => widget.child;
}

class _FlicButtonHostState extends State<FlicButtonHost> {
  FlicButtonCoordinator? _coordinator;

  @override
  void initState() {
    super.initState();
    final FlicButtonService? service = widget.service;
    if (service == null) {
      return;
    }
    final SessionCubit session = context.read<SessionCubit>();
    final BondCubit bond = context.read<BondCubit>();
    final JournalCubit journal = context.read<JournalCubit>();
    _coordinator = FlicButtonCoordinator(
      service: service,
      onStartSession: session.startQuick,
      onEndSession: () {
        final SessionEndOutcome outcome = session.endSession();
        bond.applySessionEnd(outcome);
        unawaited(journal.recordSessionEnd(outcome));
      },
      onSos: () {
        if (mounted) {
          showSos(context);
        }
      },
    );
    unawaited(_coordinator!.start());
  }

  @override
  void dispose() {
    unawaited(_coordinator?.dispose());
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => widget.child;
}

class RootShellHost extends StatelessWidget {
  const RootShellHost({super.key});

  @override
  Widget build(final BuildContext context) => RootShell(
    onSos: () => showSos(context),
    tabs: {
      SyTab.home: (final tabCtx) => HomeScreen(
        onOpenFlow: (final flow) {
          switch (flow) {
            case HomeFlow.startSheet:
              showStartSheet(tabCtx);
            case HomeFlow.closeness:
              showClosenessSheet(tabCtx);
            case HomeFlow.morningAfter:
              showMorningAfter(tabCtx);
            case HomeFlow.sti:
              showSti(tabCtx);
            case HomeFlow.pairing:
              showPairing(tabCtx);
            case HomeFlow.standardCheckIn:
              showCheckIn(tabCtx);
            case HomeFlow.freshSign:
              showFreshSign(tabCtx);
            case HomeFlow.drill:
              showDrill(tabCtx);
          }
        },
      ),
      SyTab.partner: (final tabCtx) => PartnerScreen(
        onOpenFlow: (final flow) {
          switch (flow) {
            case PartnerFlow.groundRules:
              showGroundRules(tabCtx);
            case PartnerFlow.birthControl:
              showBirthControl(tabCtx);
            case PartnerFlow.sti:
              showSti(tabCtx);
            case PartnerFlow.bond:
              showBond(tabCtx);
            case PartnerFlow.pairing:
              showPairing(tabCtx);
            case PartnerFlow.sharedHealth:
              showStiDisclosure(tabCtx);
          }
        },
      ),
      SyTab.safety: (final tabCtx) => SafetyScreen(
        onOpenFlow: (final flow) {
          switch (flow) {
            case SafetyFlow.places:
              showPlaces(tabCtx);
            case SafetyFlow.changeWords:
              showChangeSafewordsFlow(tabCtx);
            case SafetyFlow.bystander:
              showBystanderButtonFlow(tabCtx);
            case SafetyFlow.voiceCheck:
              showVoiceCheckFlow(tabCtx);
            case SafetyFlow.trustedContact:
              showTrustedContact(tabCtx);
            case SafetyFlow.drill:
              showDrill(tabCtx);
            case SafetyFlow.practiceSafewords:
            case SafetyFlow.emergencyStyle:
            case SafetyFlow.consentPulse:
              break;
          }
        },
      ),
      SyTab.journal: (_) => const JournalScreen(),
      SyTab.profile: (final tabCtx) => ProfileScreen(
        onOpenFlow: (final flow) {
          switch (flow) {
            case ProfileFlow.plan:
              showPlan(tabCtx);
            case ProfileFlow.security:
              showSecurity(tabCtx);
            case ProfileFlow.replayOnboarding:
              showOnboarding(tabCtx);
            case ProfileFlow.account:
            case ProfileFlow.preferences:
            case ProfileFlow.feedback:
            case ProfileFlow.about:
            case ProfileFlow.privacy:
            case ProfileFlow.signOut:
              showProfileSection(tabCtx, flow);
          }
        },
      ),
    },
  );
}
