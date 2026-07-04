// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:saferyes/core/theme/sy_theme.dart';
import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/data/repositories/settings_store.dart';
import 'package:saferyes/data/services/auth/auth_service.dart';
import 'package:saferyes/data/services/auth/firebase_auth_service.dart' show FirebaseAuthService;
import 'package:saferyes/data/services/listening_service.dart';
import 'package:saferyes/data/services/pairing/qr_pairing_service.dart';
import 'package:saferyes/data/services/security/biometric_authenticator.dart';
import 'package:saferyes/features/birth_control/cubit/birth_control_cubit.dart';
import 'package:saferyes/features/birth_control/screens/birth_control_screen.dart';
import 'package:saferyes/features/bond/cubit/bond_cubit.dart';
import 'package:saferyes/features/bond/screens/bond_screen.dart';
import 'package:saferyes/features/check_in/cubit/check_in_cubit.dart';
import 'package:saferyes/features/closeness/cubit/closeness_cubit.dart';
import 'package:saferyes/features/closeness/screens/closeness_sheet.dart';
import 'package:saferyes/features/consent_pulse/cubit/consent_pulse_cubit.dart';
import 'package:saferyes/features/ground_rules/cubit/ground_rules_cubit.dart';
import 'package:saferyes/features/ground_rules/screens/ground_rules_screen.dart';
import 'package:saferyes/features/home/screens/home_screen.dart';
import 'package:saferyes/features/identity/cubit/identity_cubit.dart';
import 'package:saferyes/features/journal/cubit/clip_cubit.dart';
import 'package:saferyes/features/journal/cubit/journal_cubit.dart';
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
import 'package:saferyes/features/places/screens/places_screen.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/screens/profile_screen.dart';
import 'package:saferyes/features/profile/screens/profile_sections.dart';
import 'package:saferyes/features/recordings/consent/recording_authorization.dart';
import 'package:saferyes/features/recordings/consent/recording_consent_repository.dart';
import 'package:saferyes/features/safety/cubit/safety_cubit.dart';
import 'package:saferyes/features/safety/cubit/training_cubit.dart';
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
import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/screens/sti_disclosure_screen.dart';
import 'package:saferyes/features/sti/screens/sti_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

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
    this.qrPairingService,
    this.settingsStore,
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
  /// tests); `main` injects `LocalAuthAuthenticator`.
  final BiometricAuthenticator? biometricAuthenticator;

  /// Real QR pairing crypto (ECDH + signed payload). Null switches the
  /// pairing UI to its simulated affordance (demo / tests); `main` injects
  /// a device-backed [QrPairingService].
  final QrPairingService? qrPairingService;

  /// On-device SQLCipher-encrypted settings store. Null runs the persistence-
  /// capable cubits purely in memory (demo / tests); `main` injects a store
  /// backed by the encrypted database so settings survive restarts.
  final SettingsStore? settingsStore;

  @override
  Widget build(final BuildContext context) {
    // Local so the null check promotes inside the closures below.
    final SettingsStore? store = settingsStore;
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
            create: (_) => IdentityCubit(clock: clock, store: settingsStore),
          ),
          BlocProvider(
            create: (final ctx) => PartnershipCubit(
              scenario: scenario,
              clock: clock,
              store: settingsStore,
              myAge: () => ctx.read<IdentityCubit>().myAge,
              myStateCode: () => ctx.read<IdentityCubit>().myStateCode,
            ),
          ),
          BlocProvider(
            create: (final ctx) => OnboardingCubit(
              identity: ctx.read<IdentityCubit>(),
              // Accepting the T&C establishes conflict-recording consent;
              // persist it on device (no store in demo/tests → no-op).
              onTermsAccepted: store == null
                  ? null
                  : () => RecordingAuthorization(
                      RecordingConsentRepository(store),
                    ).acceptTerms(
                      termsVersion: kRecordingTermsVersion,
                      now: clock.now(),
                    ),
              planSnapshot: () {
                final PartnershipState p = ctx.read<PartnershipCubit>().state;
                return (
                  plan: p.plan,
                  paired: p.paired,
                  trialActive: p.trialActive,
                );
              },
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
            ),
          ),
          BlocProvider(
            create: (_) => JournalCubit(clock: clock, store: settingsStore),
          ),
          BlocProvider(create: (_) => ClipCubit()),
          BlocProvider(create: (_) => PlacesCubit(clock: clock)),
          BlocProvider(create: (_) => CheckInCubit(store: settingsStore)),
          BlocProvider(create: (_) => ClosenessCubit(store: settingsStore)),
          BlocProvider(create: (_) => ConsentPulseCubit(store: settingsStore)),
          BlocProvider(create: (_) => GroundRulesCubit(store: settingsStore)),
          BlocProvider(create: (_) => BirthControlCubit(store: settingsStore)),
          BlocProvider(create: (_) => MorningAfterCubit()),
          BlocProvider(create: (_) => StiCubit(store: settingsStore)),
          BlocProvider(create: (_) => BondCubit(store: settingsStore)),
          BlocProvider(create: (_) => SafetyCubit(store: settingsStore)),
          BlocProvider(
            create: (final ctx) => TrainingCubit(
              onDrillComplete: () => ctx.read<BondCubit>().markDrillComplete(),
            ),
          ),
          BlocProvider(create: (_) => SecurityCubit()),
          BlocProvider(
            create: (_) =>
                BiometricGateCubit(authenticator: biometricAuthenticator),
          ),
          BlocProvider(create: (_) => ProfileCubit(store: settingsStore)),
        ],
        child: MaterialApp(
          onGenerateTitle: (final ctx) => AppLocalizations.of(ctx).appTitle,
          debugShowCheckedModeBanner: false,
          theme: SyTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // The biometric gate sits above the Navigator so it covers pushed
          // routes and sheets (spec 07 §4.24).
          builder: (final ctx, final child) => Stack(
            children: [
              ?child,
              const BiometricGateOverlay(),
            ],
          ),
          home: const RootShellHost(),
          ),
          ),
        ),
      ),
    );
  }
}

/// Hosts the [RootShell] with a screen per [SyTab]. The SOS flow and the
/// safeword flash wiring are built in later slices.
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
              case HomeFlow.freshSign:
              case HomeFlow.drill:
                break;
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
