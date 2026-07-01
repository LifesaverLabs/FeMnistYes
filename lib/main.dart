// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Copyright 2026, Healthy Consent, Public Benefit Corp.

// Dart imports:
import 'dart:async';
import 'dart:io';

// Package imports:
import 'package:bluetooth_low_energy/bluetooth_low_energy.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
// Project imports:
import 'package:safeword/cubit/consent_history/consent_history_cubit.dart';
import 'package:safeword/cubit/consent_session/consent_session_cubit.dart';
import 'package:safeword/cubit/location/location_cubit.dart';
import 'package:safeword/cubit/onboarding/onboarding_cubit.dart';
import 'package:safeword/cubit/partner_management/partner_management_cubit.dart';
import 'package:safeword/cubit/retention_management/retention_management_cubit.dart';
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/features/user_consents/presentation/screens/consent_onboarding_screen.dart';
import 'package:safeword/firebase_options.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/presentation/screens/account/pairing/partner_device_pairing_screen.dart';
import 'package:safeword/presentation/screens/account/proximity/proceptivity_schedule_screen.dart';
import 'package:safeword/presentation/screens/consent/afternoon_after/afternoon_after_screen.dart';
import 'package:safeword/presentation/screens/consent/birth_control_screen.dart'
    as consent_birth_control;
import 'package:safeword/presentation/screens/consent/complete_consent/sobriety_check_screen.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/consent_settings_screen.dart';
import 'package:safeword/presentation/screens/consent/ground_rules/ground_rules_screen.dart';
import 'package:safeword/presentation/screens/consent/healthy_consent/birth_control_screen.dart';
import 'package:safeword/presentation/screens/consent/healthy_consent/genetics_screen_screen.dart';
import 'package:safeword/presentation/screens/consent/healthy_consent/healthy_consent_a_screen_1.dart';
import 'package:safeword/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:safeword/presentation/screens/consent/introduce_adam_and_eve/introduce_adam_and_eve_screen.dart';
import 'package:safeword/presentation/screens/consent/place_picker_screen/place_picker_screen.dart';
import 'package:safeword/presentation/screens/consent/recording_consent_screen.dart';
import 'package:safeword/presentation/screens/consent/safeword_refresher_screen.dart';
import 'package:safeword/presentation/screens/consent/std_talk_discussion_screen.dart';
import 'package:safeword/presentation/screens/consent/std_talk_screen.dart';
import 'package:safeword/presentation/screens/debug_database_screen.dart';
import 'package:safeword/presentation/screens/emergency/emergency_home_screen.dart';
import 'package:safeword/presentation/screens/health/std_document_viewer_screen.dart';
import 'package:safeword/presentation/screens/health/std_documents_screen.dart';
import 'package:safeword/presentation/screens/history/session_detail_screen.dart';
import 'package:safeword/presentation/screens/history/trends_analysis_screen.dart';
import 'package:safeword/presentation/screens/learnmore/divisions_explainer_screen.dart';
import 'package:safeword/presentation/screens/listening/listening_screen/listening_screen_home.dart';
import 'package:safeword/presentation/screens/onboarding/biometric_enrollment_screen.dart';
import 'package:safeword/presentation/screens/onboarding/create_profile_screen.dart';
import 'package:safeword/presentation/screens/onboarding/experience_preferences_screen.dart';
import 'package:safeword/presentation/screens/onboarding/onboarding_pin_setup_screen.dart';
import 'package:safeword/presentation/screens/onboarding/onboarding_speaker_registration_screen.dart';
import 'package:safeword/presentation/screens/onboarding/onboarding_welcome_screen.dart';
import 'package:safeword/presentation/screens/onboarding/permissions_screen.dart';
import 'package:safeword/presentation/screens/onboarding/personal_details_screen.dart';
import 'package:safeword/presentation/screens/onboarding/pin_setup_screen.dart';
import 'package:safeword/presentation/screens/onboarding/welcome_screen.dart';
import 'package:safeword/presentation/screens/partner/partner_profile_screen.dart';
import 'package:safeword/presentation/screens/session_summary/session_summary_screen.dart';
import 'package:safeword/presentation/screens/settings/feedback_screen.dart';
import 'package:safeword/presentation/screens/settings/oss_licenses_screen.dart';
import 'package:safeword/presentation/screens/settings/preferences_screen.dart';
import 'package:safeword/presentation/screens/settings/safeword_test_screen.dart';
import 'package:safeword/presentation/widgets/google_maps_place_picker.dart';
import 'package:safeword/root_bottom_navigation.dart';
import 'package:safeword/secrets_dev.dart';
import 'package:safeword/service/background_audio_service.dart';
import 'package:safeword/service/deep_link_service.dart';
import 'package:safeword/service/division_sync_service.dart';
import 'package:safeword/service/experience_preferences_repository.dart';
import 'package:safeword/service/flic_button_manager.dart';
import 'package:safeword/service/global_wake_word_service.dart';
import 'package:safeword/service/notification_service.dart';
import 'package:safeword/service/onboarding_service.dart';
import 'package:safeword/service/pairing_cloud_relay.dart';
import 'package:safeword/service/pairing_connection_manager.dart';
import 'package:safeword/service/pairing_session_controller.dart';
import 'package:safeword/service/partner_device_repository.dart';
import 'package:safeword/service/proceptivity_repository.dart';
import 'package:safeword/service/proceptivity_service.dart';
import 'package:safeword/service/proximity_service.dart';
import 'package:safeword/service/secure_config.dart';
import 'package:safeword/service/session_suggestion_service.dart';
import 'package:safeword/service/sherpa_fast_init.dart';
import 'package:safeword/service/unpair_notice_service.dart';
import 'package:safeword/service/wakeword_manager.dart';
import 'package:safeword/splash_gatekeeper_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

const _platform = MethodChannel('app.safeword.mobile/secrets');

/// Background FCM handler for cloud-relay wake-ups (APP-306 Phase 3).
///
/// Runs in its own isolate with the app closed. Deliberately content-free:
/// nothing is decrypted here — the notification only invites opening the
/// app, which syncs the relay, decrypts locally, and shows the real
/// both-Green suggestion if it applies. The push payload itself carries no
/// status (the server never has any to send).
@pragma('vm:entry-point')
Future<void> safewordBackgroundPushHandler(final RemoteMessage message) async {
  if (message.data['type'] != 'pairing_status_update') {
    return;
  }
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await NotificationService().showNotification(
      id: 307,
      title: 'Your partner updated their status',
      body: 'Open Safeword to see it.',
      payload: '/consentHome',
    );
  } catch (e) {
    debugPrint('Background push handling failed: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPaintSizeEnabled = false;
  debugPrint('main(): WidgetsFlutterBinding ensured.');

  try {
    tz.initializeTimeZones();
    debugPrint('main(): Time zones initialized.');
  } catch (e, s) {
    debugPrint('main(): Error initializing time zones: $e\n$s');
  }

  bool isFirstTimeUser = false;
  try {
    debugPrint('main(): Checking onboarding state...');
    final onboardingService = OnboardingService();
    isFirstTimeUser = await onboardingService.isFirstTimeUser();
    debugPrint(
      'main(): Onboarding state checked. isFirstTimeUser=$isFirstTimeUser',
    );
  } catch (e, s) {
    debugPrint('main(): Error checking onboarding state: $e\n$s');
  }

  // Prime BLE adapter state - cancel immediately after receiving first state
  StreamSubscription<BluetoothLowEnergyStateChangedEventArgs>? bleSubscription;
  try {
    final centralManager = CentralManager();
    debugPrint('🔧 Adapter state: ${centralManager.state}');
    bleSubscription = centralManager.stateChanged.listen((final args) {
      debugPrint('🔧 Adapter state: ${args.state}');
      // Cancel immediately after receiving first state (save ~2 seconds)
      bleSubscription?.cancel();
      debugPrint('main(): BLE adapter state received and listener cancelled.');
    });
    debugPrint('main(): BLE adapter state listener set.');
  } catch (e, s) {
    debugPrint('main(): Error setting BLE adapter state listener: $e\n$s');
  }

  // Defer Google Maps initialization to after first frame (save ~100ms on startup)
  // Maps won't be needed until user navigates to a map screen
  if (localSecrets.containsKey('GOOGLE_MAPS_API_KEY') && Platform.isIOS) {
    unawaited(_deferredGoogleMapsInit());
  }

  // Defer notification service initialization to after first frame (save ~200ms)
  // NotificationService will be lazily initialized when first needed

  try {
    debugPrint('main(): Initializing Firebase...');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(safewordBackgroundPushHandler);
    debugPrint('main(): Firebase initialized.');
  } catch (e, s) {
    debugPrint('main(): Error initializing Firebase: $e\n$s');
  }

  // Defer secure storage cleanup to after first frame (save ~200ms)
  // This will run asynchronously after the app starts rendering
  unawaited(_deferredSecureStorageCleanup());

  // Initialize WakeWordManager only for existing users (not first-time users)
  // For first-time users, it will be initialized after onboarding completes
  if (!isFirstTimeUser) {
    try {
      debugPrint('main(): Initializing WakeWordManager for existing user...');
      final wakeWordManager = WakeWordManager();
      // Check if permissions are already granted before initializing
      // WakeWordManager is now a stub - actual functionality moved to sherpa_onnx
      await wakeWordManager.initialize([], enableSpeakerIdentification: false);
      debugPrint(
        'main(): WakeWordManager initialized (stub mode for sherpa_onnx).',
      );
    } catch (e, s) {
      debugPrint('main(): Error initializing WakeWordManager: $e\n$s');
    }
  } else {
    debugPrint(
      'main(): Skipping WakeWordManager initialization for first-time user.',
    );
  }

  // Fast Sherpa initialization - check if models are ready without blocking startup
  debugPrint('main(): Checking Sherpa model readiness...');
  final modelsReady = await SherpaFastInit.areModelsReady();
  if (modelsReady) {
    debugPrint(
      'main(): Sherpa models already cached, starting background initialization...',
    );
    // Models are cached, initialize Sherpa in background (non-blocking)
    unawaited(SherpaFastInit.initializeInBackground());
  } else {
    debugPrint(
      'main(): Sherpa models need extraction, deferring to first use...',
    );
    // Models need extraction - defer until first use to avoid blocking startup
  }

  try {
    debugPrint('main(): Setting up Flic channel handler...');
    const flicChannel = MethodChannel('app.safeword.mobile/flic_channel');
    flicChannel.setMethodCallHandler((final call) async {
      if (call.method == 'onFlicEvent') {
        final arguments = call.arguments as Map<String, dynamic>?;
        final flicAction = arguments?['flic_action'] as String?;
        if (flicAction == 'io.flic.flic2.ACTION_BUTTON_DOUBLE_CLICK') {
          await navigatorKey.currentState?.pushReplacementNamed(
            '/listening',
            arguments: {'consentMode': 'Fast Bystander', 'practiceMode': false},
          );
        } else if (flicAction == 'io.flic.flic2.ACTION_BUTTON_HOLD') {
          await navigatorKey.currentState?.pushReplacementNamed(
            '/emergency',
            arguments: {'consentMode': 'Fast Bystander', 'practiceMode': false},
          );
        }
      }
    });
    debugPrint('main(): Flic channel handler set.');
  } catch (e, s) {
    debugPrint('main(): Error setting up Flic channel handler: $e\n$s');
  }

  debugPrint('main(): Running app...');
  runApp(
    MultiProvider(
      providers: [
        Provider<Client>(
          create: (_) => Client(),
          dispose: (_, final client) => client.close(),
        ),
        ChangeNotifierProvider(create: (_) => NavigationState()),
        ChangeNotifierProvider(create: (_) => ConsentProgressProvider()),
        ChangeNotifierProvider(create: (_) => FlicButtonManager()),
        BlocProvider(create: (_) => OnboardingCubit()),
        BlocProvider(create: (_) => LocationCubit()),
      ],
      child: SafewordApp(isFirstTimeUser: isFirstTimeUser),
    ),
  );
}

class NavigationState with ChangeNotifier {
  int _currentIndex = 2;
  int get currentIndex => _currentIndex;

  void setIndex(final int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }
}

class ConsentProgressProvider extends ChangeNotifier {
  int _currentScore = 92;
  int get currentScore => _currentScore;

  void updateScore(final int newScore) {
    _currentScore = newScore.clamp(0, 110);
    notifyListeners();
  }
}

class SafewordApp extends StatefulWidget {
  const SafewordApp({super.key, this.isFirstTimeUser = false});
  final bool isFirstTimeUser;

  @override
  State<SafewordApp> createState() => _SafewordAppState();
}

class _SafewordAppState extends State<SafewordApp> with WidgetsBindingObserver {
  final DeepLinkService _deepLinkService = DeepLinkService.instance;
  final BackgroundAudioService _backgroundAudioService =
      BackgroundAudioService();
  final GlobalWakeWordService _globalWakeWordService = GlobalWakeWordService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeDeepLinks();
    _initializeGlobalWakeWordService();
  }

  Future<void> _initializeDeepLinks() async {
    await _deepLinkService.initialize(
      navigatorKey: navigatorKey,
      // Using default routing in DeepLinkService (no custom handler)
      isAuthenticated:
          false, // Initially not authenticated, will be handled after auth
    );
  }

  /// Initialize the global wake word service for app-wide safeword detection
  /// Deferred to after first frame to avoid blocking startup
  Future<void> _initializeGlobalWakeWordService() async {
    // Skip for first-time users - they need to complete onboarding first
    if (widget.isFirstTimeUser) {
      debugPrint(
        '[Main] Skipping global wake word service for first-time user',
      );
      return;
    }

    // Defer initialization to after first frame renders (save ~300ms on startup)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        debugPrint(
          '[Main] Initializing global wake word service (deferred)...',
        );
        _globalWakeWordService.initialize(navigatorKey: navigatorKey);
        await _globalWakeWordService.startListening();
        debugPrint('[Main] Global wake word service started');
      } catch (e, s) {
        debugPrint(
          '[Main] Error initializing global wake word service: $e\n$s',
        );
      }
      await _initializeProximityService();
    });
  }

  /// Ambient partner-proximity monitor and Green-mode services (APP-306).
  /// All internally gated on opt-ins and a persisted pairing, so
  /// constructing them for everyone is cheap.
  Future<void> _initializeProximityService() async {
    try {
      final database = await SafewordDatabase.instance;
      final deviceRepository = PartnerDeviceRepository(database);
      final service = ProximityService(
        manager: PairingConnectionManager.instance,
        repository: deviceRepository,
      );
      ProximityService.appInstance = service;
      await service.start();

      final proceptivityRepository = ProceptivityRepository(database);
      final proceptivity = ProceptivityService(
        repository: proceptivityRepository,
        manager: PairingConnectionManager.instance,
      );
      ProceptivityService.appInstance = proceptivity;
      final relay = PairingCloudRelay(
        store: FirestoreRelayStore(),
        secrets: const SecureStoragePairingStore(),
        onPartnerStatus: proceptivity.recordRelayedPartnerStatus,
        // Cheating-aware offline path (APP-308, flag-gated): the partner
        // left a tombstone while we were unreachable — hear it kindly,
        // then release our side so no phantom pairing lingers.
        onPartnerUnpaired: !SecureConfig.bumpToPairEnabled
            ? null
            : (final at) async {
                await NotificationService().showNotification(
                  title: 'Your Safeword pairing ended',
                  body:
                      'Your partner disconnected your paired devices. '
                      'Take care of yourself. 💙',
                );
                await PairingConnectionManager.instance.controller
                    .forgetPairedDevice();
                final unpairedPartnerId = await deviceRepository
                    .currentPartnerId();
                if (unpairedPartnerId != null) {
                  await deviceRepository.deactivatePairedDevice(
                    partnerId: unpairedPartnerId,
                  );
                }
              },
        subscribeTopic: FirebaseMessaging.instance.subscribeToTopic,
        unsubscribeTopic: FirebaseMessaging.instance.unsubscribeFromTopic,
      );
      PairingCloudRelay.appInstance = relay;
      proceptivity.onStatusChanged.add(relay.publish);

      final experienceRepository = ExperiencePreferencesRepository(database);
      final partnerId = await deviceRepository.currentPartnerId();
      if (partnerId != null) {
        await proceptivity.start(partnerId: partnerId);
        await relay.start();

        final suggestions = SessionSuggestionService(
          proceptivity: proceptivity,
          repository: proceptivityRepository,
          proximitySnapshot: service.snapshot,
        );
        SessionSuggestionService.appInstance = suggestions;
        await suggestions.start(partnerId: partnerId);

        final divisionSync = DivisionSyncService(
          repository: experienceRepository,
          manager: PairingConnectionManager.instance,
        );
        DivisionSyncService.appInstance = divisionSync;
        await divisionSync.start(partnerId: partnerId);

        // Cheating-aware disconnection (APP-308, flag-gated): live unpair
        // notices in, honest disclosures out. The service is a no-op set
        // in un-flagged builds, but we skip constructing it entirely.
        if (SecureConfig.bumpToPairEnabled) {
          final unpairNotice = UnpairNoticeService(
            database: database,
            manager: PairingConnectionManager.instance,
            notify: ({required final title, required final body}) =>
                NotificationService().showNotification(
                  title: title,
                  body: body,
                ),
          );
          UnpairNoticeService.appInstance = unpairNotice;
          await unpairNotice.start(partnerId: partnerId);
        }
      }
      debugPrint('[Main] Proximity & Green-mode services initialized');
    } catch (e, s) {
      debugPrint('[Main] Error initializing proximity services: $e\n$s');
    }
  }

  @override
  void dispose() {
    _deepLinkService.dispose();
    _globalWakeWordService.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(final AppLifecycleState state) {
    debugPrint('[Main] App lifecycle state changed: $state');

    switch (state) {
      case AppLifecycleState.resumed:
        // App came to foreground
        _backgroundAudioService.onAppForegrounded();
        ProximityService.appInstance?.onForeground();
        debugPrint('[Main] App resumed - notified background audio service');
      case AppLifecycleState.paused:
        // App went to background
        _backgroundAudioService.onAppBackgrounded();
        ProximityService.appInstance?.onBackground();
        debugPrint('[Main] App paused - notified background audio service');
      case AppLifecycleState.detached:
        // App is being terminated
        debugPrint('[Main] App detached');
      case AppLifecycleState.inactive:
        // App is inactive (e.g., during phone call)
        debugPrint('[Main] App inactive');
      case AppLifecycleState.hidden:
        // App is hidden (iOS 13+)
        debugPrint('[Main] App hidden');
    }
  }

  @override
  Widget build(final BuildContext context) {
    final flicManager = Provider.of<FlicButtonManager>(context);
    if (!flicManager.isInitialized) {
      flicManager.initialize();
      flicManager.getButtons();
    }

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Safeword',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      navigatorObservers: [
        NavigatorObserverWithCallback((final routeName) {
          flicManager.navigateTo = (final route) {
            Navigator.of(routeName.context).pushNamed(route);
          };
        }),
        // Track route changes for global wake word service exclusions
        GlobalWakeWordRouteObserver(),
      ],
      home: widget.isFirstTimeUser
          ? const OnboardingWelcomeScreen()
          : const SplashGatekeeperScreen(),
      routes: <String, WidgetBuilder>{
        '/afternoonAfter': AfternoonAfterScreen.fromRoute,
        '/biometricEnrollment': (final BuildContext context) =>
            const BiometricEnrollmentScreen(),
        '/birthControl': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return HealthyConsentBirthControlScreen(
            consentMode: (args?['consentMode'] as String?) ?? 'Healthy Consent',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/consentBirthControl': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return consent_birth_control.BirthControlScreen(
            currentConfig: args?['currentConfig'] as ConsentTopicConfig?,
            partnerId: args?['partnerId'] as int?,
            consentMode:
                (args?['consentMode'] as String?) ?? 'Complete Consent',
          );
        },
        '/consentHome': (final BuildContext context) =>
            const ConsentHomeScreen(),
        '/consentSettings': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return ConsentSettingsScreen(
            currentPartner: args?['currentPartner'] as PartnerProfile?,
            consentMode:
                (args?['consentMode'] as String?) ?? 'Complete Consent',
          );
        },
        '/consentStdTalk': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return STDTalkDiscussionScreen(
            currentConfig: args?['currentConfig'] as ConsentTopicConfig?,
            partnerId: args?['partnerId'] as int?,
            consentMode:
                (args?['consentMode'] as String?) ?? 'Complete Consent',
          );
        },
        '/debugDatabase': (final BuildContext context) =>
            const DebugDatabaseScreen(),
        '/emergency': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return EmergencyHomeScreen(
            consentMode: (args?['consentMode'] as String?) ?? 'Fast Bystander',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
            initialScore: (args?['initialScore'] as int?) ?? 65,
            eventScore: (args?['eventScore'] as int?) ?? 65,
          );
        },
        '/fastBystander': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return IntroduceAdamAndEveScreen(
            consentMode: (args?['consentMode'] as String?) ?? 'Fast Bystander',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/geneticsScreen': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return GeneticsScreen(
            consentMode: (args?['consentMode'] as String?) ?? 'Healthy Consent',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/googleMapsPlacePicker': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return GoogleMapsPlacePicker(
            consentMode: (args?['consentMode'] as String?) ?? 'Fast Bystander',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/groundRules': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return GroundRulesScreen(
            consentMode: (args?['consentMode'] as String?) ?? 'Fast Bystander',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/healthyConsentA': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return HealthyConsentAScreen1(
            consentMode: (args?['consentMode'] as String?) ?? 'Healthy Consent',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/listening': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return ListeningScreenHome(
            consentMode: (args?['consentMode'] as String?) ?? 'Fast Bystander',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
            silentMode: (args?['silentMode'] as bool?) ?? false,
            // Initial safeword from global wake word detection
            initialSafeword: args?['initialSafeword'] as String?,
            initialSafewordAction: args?['initialSafewordAction'] as String?,
            triggeredByGlobalDetection:
                (args?['triggeredByGlobalDetection'] as bool?) ?? false,
            // Emergency location parameters from deep link
            emergencyLatitude: args?['emergencyLatitude'] as double?,
            emergencyLongitude: args?['emergencyLongitude'] as double?,
            emergencyAddress: args?['emergencyAddress'] as String?,
            emergencyLabel: args?['emergencyLabel'] as String?,
            emergencyFloor: args?['emergencyFloor'] as String?,
            emergencyRoom: args?['emergencyRoom'] as String?,
            emergencyGateCode: args?['emergencyGateCode'] as String?,
            emergencyAccuracyMeters:
                args?['emergencyAccuracyMeters'] as double?,
            emergencyIsBedroom: args?['emergencyIsBedroom'] as bool?,
          );
        },
        '/onboardingBiometricEnrollment': (final BuildContext context) =>
            const BiometricEnrollmentScreen(),
        '/onboardingCreateProfile': (final BuildContext context) =>
            const CreateProfileScreen(),
        '/onboardingConsents': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          final userId = args?['userId'] as String? ?? '';
          final birthDate = args?['birthDate'] as DateTime?;
          return ConsentOnboardingScreen(userId: userId, birthDate: birthDate);
        },
        '/onboardingExperience': (final BuildContext context) =>
            const ExperiencePreferencesScreen(),
        '/preferences': (final BuildContext context) =>
            const PreferencesScreen(),
        '/divisionsLearnMore': (final BuildContext context) =>
            const DivisionsExplainerScreen(),
        '/onboardingPersonalDetails': (final BuildContext context) =>
            const PersonalDetailsScreen(),
        '/onboardingPinSetup': (final BuildContext context) =>
            const OnboardingPinSetupScreen(),
        '/onboardingSpeakerRegistration': (final BuildContext context) =>
            const OnboardingSpeakerRegistrationScreen(),
        '/onboardingWelcome': (final BuildContext context) =>
            const OnboardingWelcomeScreen(),
        '/pairPartnerDevice': PartnerDevicePairingScreen.fromRoute,
        '/proceptivitySchedule': (final BuildContext context) =>
            const ProceptivityScheduleScreen(),
        '/partnerProfile': (final BuildContext context) =>
            FutureBuilder<SafewordDatabase>(
              future: SafewordDatabase.instance,
              builder: (final context, final snapshot) {
                if (!snapshot.hasData) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                return BlocProvider(
                  create: (final context) =>
                      PartnerManagementCubit(database: snapshot.data!),
                  child: const PartnerProfileScreen(),
                );
              },
            ),
        '/permissions': (final BuildContext context) =>
            const PermissionsScreen(),
        '/pinSetup': (final BuildContext context) => const PinSetupScreen(),
        '/placePicker': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return PlacePickerScreen(
            consentMode: (args?['consentMode'] as String?) ?? 'Fast Bystander',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/practiceMode': (final BuildContext context) =>
            const ConsentHomeScreen(initialPracticeMode: true),
        '/recordingConsent': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return RecordingConsentScreen(
            currentConfig: args?['currentConfig'] as ConsentTopicConfig?,
            partnerId: args?['partnerId'] as int?,
            consentMode:
                (args?['consentMode'] as String?) ?? 'Complete Consent',
          );
        },
        '/root': (final BuildContext context) => const RootBottomNavigation(),
        '/sessionDetail': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          final sessionId = args?['sessionId'] as String?;

          return FutureBuilder<SafewordDatabase>(
            future: SafewordDatabase.instance,
            builder: (final context, final snapshot) {
              if (!snapshot.hasData) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              return MultiBlocProvider(
                providers: [
                  BlocProvider<ConsentHistoryCubit>(
                    create: (final context) =>
                        ConsentHistoryCubit(database: snapshot.data!),
                  ),
                  BlocProvider<RetentionManagementCubit>(
                    create: (final context) =>
                        RetentionManagementCubit(database: snapshot.data!),
                  ),
                ],
                child: SessionDetailScreen(sessionId: sessionId),
              );
            },
          );
        },
        '/safewordRefresher': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return SafewordRefresherScreen(
            consentMode: (args?['consentMode'] as String?) ?? 'Fast Bystander',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/sessionSummary': (final BuildContext context) =>
            FutureBuilder<SafewordDatabase>(
              future: SafewordDatabase.instance,
              builder: (final context, final snapshot) {
                if (!snapshot.hasData) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                return BlocProvider(
                  create: (final context) =>
                      ConsentSessionCubit(snapshot.data!),
                  child: SessionSummaryScreen.routeBuilder(context),
                );
              },
            ),
        '/ossLicenses': (final BuildContext context) =>
            const OssLicensesScreen(),
        '/feedback': (final BuildContext context) => const FeedbackScreen(),
        '/stdDocuments': (final BuildContext context) =>
            const StdDocumentsScreen(),
        '/stdDocumentViewer': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return StdDocumentViewerScreen(
            filePath: args?['filePath'] as String? ?? '',
            documentName: args?['documentName'] as String? ?? 'Document',
          );
        },
        '/sherpaTest': (final BuildContext context) => const SherpaTestScreen(),
        '/sobrietyCheck': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return SobrietyCheckScreen(
            consentMode:
                (args?['consentMode'] as String?) ?? 'Complete Consent',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/splashGatekeeper': (final BuildContext context) =>
            const SplashGatekeeperScreen(),
        '/stdTalk': (final BuildContext context) {
          final args =
              ModalRoute.of(context)?.settings.arguments
                  as Map<String, dynamic>?;
          return STDTalkScreen(
            partner1Name: (args?['partner1Name'] as String?) ?? 'Partner 1',
            partner2Name: (args?['partner2Name'] as String?) ?? 'Partner 2',
            partner1TestedAgo:
                (args?['partner1TestedAgo'] as String?) ?? 'three months ago',
            partner2TestedAgo:
                (args?['partner2TestedAgo'] as String?) ?? 'three months ago',
            partner1Evidence:
                (args?['partner1Evidence'] as String?) ?? 'Self-reported',
            partner2Evidence:
                (args?['partner2Evidence'] as String?) ?? 'Self-reported',
            consentMode: (args?['consentMode'] as String?) ?? 'Fast Bystander',
            practiceMode: (args?['practiceMode'] as bool?) ?? false,
          );
        },
        '/trendsAnalysis': (final BuildContext context) =>
            FutureBuilder<SafewordDatabase>(
              future: SafewordDatabase.instance,
              builder: (final context, final snapshot) {
                if (!snapshot.hasData) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }
                return BlocProvider<ConsentHistoryCubit>(
                  create: (final context) =>
                      ConsentHistoryCubit(database: snapshot.data!),
                  child: const TrendsAnalysisScreen(),
                );
              },
            ),
        '/welcome': (final BuildContext context) => const WelcomeScreen(),
      },
    );
  }
}

Future<void> clearSecureStorageOnReinstall() async {
  const String key = 'safeword_has_run_before';
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  if (!(prefs.getBool(key) ?? false)) {
    await const FlutterSecureStorage().deleteAll();
    await prefs.setBool(key, true);
  }
}

/// Deferred secure storage cleanup - runs after first frame to avoid blocking startup
Future<void> _deferredSecureStorageCleanup() async {
  // Wait for first frame to render before doing IO-intensive work
  await Future<void>.delayed(const Duration(milliseconds: 100));
  try {
    debugPrint('main(): Clearing secure storage on reinstall (deferred)...');
    await clearSecureStorageOnReinstall();
    debugPrint('main(): Secure storage cleared if needed.');
  } catch (e, s) {
    debugPrint('main(): Error clearing secure storage: $e\n$s');
  }
}

/// Deferred Google Maps initialization - runs after first frame to avoid blocking startup
Future<void> _deferredGoogleMapsInit() async {
  // Wait for first frame to render before initializing maps
  await Future<void>.delayed(const Duration(milliseconds: 200));
  try {
    debugPrint(
      'main(): Sending Google Maps API key to iOS native (deferred)...',
    );
    await _platform.invokeMethod('initGoogleMaps', {
      'GOOGLE_MAPS_API_KEY': localSecrets['GOOGLE_MAPS_API_KEY'],
    });
    debugPrint('main(): Sent Google Maps API key to iOS native.');
  } catch (e, s) {
    debugPrint(
      'main(): Error sending Google Maps API key to iOS native: $e\n$s',
    );
  }
}

class NavigatorObserverWithCallback extends NavigatorObserver {
  NavigatorObserverWithCallback(this.onNavigatorAvailable);
  final void Function(NavigatorState navigator) onNavigatorAvailable;

  @override
  void didPush(
    final Route<dynamic> route,
    final Route<dynamic>? previousRoute,
  ) {
    onNavigatorAvailable(navigator!);
  }

  @override
  void didPop(final Route<dynamic> route, final Route<dynamic>? previousRoute) {
    onNavigatorAvailable(navigator!);
  }
}
