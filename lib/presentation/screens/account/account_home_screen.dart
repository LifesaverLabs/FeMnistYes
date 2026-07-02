// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Package imports:
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flic_button/flic_button.dart';
// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
// Project imports:
import 'package:safeword/cubit/partner_management/partner_management_cubit.dart';
import 'package:safeword/cubit/partner_management/partner_management_state.dart';
import 'package:safeword/database/drift_database.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/user_profile.dart';
import 'package:safeword/presentation/widgets/account_auth.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/partner_device_pairing_tile.dart';
import 'package:safeword/presentation/widgets/partner_proximity_section.dart';
import 'package:safeword/presentation/widgets/proceptivity_tile.dart';
import 'package:safeword/presentation/widgets/user_profile.dart';
import 'package:safeword/service/auth_service.dart';
import 'package:safeword/service/biometric_pin_authentication.dart';
import 'package:safeword/service/flic_button_manager.dart';

final localAuth = LocalAuthentication();
final AuthService authService = AuthService();

class AccountHomeScreen extends StatefulWidget {
  const AccountHomeScreen({super.key});

  @override
  State<AccountHomeScreen> createState() => _AccountHomeScreenState();
}

class _AccountHomeScreenState extends State<AccountHomeScreen> {
  final ScrollController _scrollController = ScrollController();

  bool _biometricsRegistered = false;

  UserProfile? _userProfile;
  bool _isLoadingProfile = false;
  String? _profileError;

  @override
  void initState() {
    super.initState();
    _checkBiometricStatus();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometricStatus() async {
    final hasOnboarded =
        await secureStorage.read(key: 'safeword_onboarding_complete') == 'true';
    setState(() {
      _biometricsRegistered = hasOnboarded;
    });
  }

  Future<void> _loadUserProfile() async {
    final user = auth.FirebaseAuth.instance.currentUser;
    // print('[AccountHomeScreen] Current user: $user');
    if (user == null) {
      // print('[AccountHomeScreen] No user signed in.');
      return;
    }
    setState(() {
      _isLoadingProfile = true;
      _profileError = null;
    });
    try {
      final profile = await fetchUserProfile(user);
      // print(
      //   '[AccountHomeScreen] Fetched profile: '
      //   'displayName=${profile.displayName}, photoUrl=${profile.photoUrl}',
      // );
      setState(() {
        _userProfile = profile;
      });
    } catch (e) {
      // print('[AccountHomeScreen] Profile error: $e');
      setState(() {
        _profileError = e.toString();
      });
    } finally {
      // print('[AccountHomeScreen] Loading profile complete.');
      setState(() {
        _isLoadingProfile = false;
      });
    }
  }

  Future<UserProfile> fetchUserProfile(final auth.User user) async =>
      UserProfile(
        displayName: user.displayName ?? user.email ?? 'Anonymous',
        photoUrl: user.photoURL,
        birthdate: DateTime(1986, 3, 31),
        affiliation: 'Georgia Tech',
        achievementIcons: [
          'agreement',
          'A+',
          'calendaring',
          'organ_donor',
          'std_free',
          'validation',
          'birth_control',
          'justice',
        ],
      );

  Widget _buildFlicButtonSection(final BuildContext context) {
    final manager = Provider.of<FlicButtonManager>(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: manager.startStopScanning,
              child: Text(
                manager.isScanning ? 'Stop Scanning' : 'Scan for Buttons',
              ),
            ),
            const SizedBox(height: 10),
            if (manager.buttonsFound.isEmpty)
              const Text('No buttons found yet.')
            else
              ...manager.buttonsFound.values.map(
                (final button) => ListTile(
                  leading: Icon(
                    Icons.radio_button_on,
                    color:
                        button.connectionState ==
                            Flic2ButtonConnectionState.connected_ready
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).disabledColor,
                  ),
                  title: Text('Safeword @${button.buttonAddr}'),
                  subtitle: Text(
                    'Battery: ${button.battPercentage}%\nName: ${button.name}',
                  ),
                  trailing: ElevatedButton(
                    onPressed: () => manager.connectDisconnectButton(button),
                    child: Text(
                      button.connectionState ==
                              Flic2ButtonConnectionState.connected_ready
                          ? 'Disconnect'
                          : 'Connect',
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    final BuildContext context, {
    required final String title,
    required final IconData icon,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );

  Widget _buildProfileSection(final BuildContext context) {
    if (_isLoadingProfile) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (_profileError != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Error: [38;5;9m$_profileError[0m'),
        ),
      );
    }
    if (_userProfile == null) {
      return const SizedBox.shrink();
    }
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            UserProfileWidget(profile: _userProfile!),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async => auth.FirebaseAuth.instance.signOut(),
                child: const Text('Sign Out'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerSection(
    final BuildContext context,
  ) => FutureBuilder<SafewordDatabase>(
    future: SafewordDatabase.instance,
    builder: (final context, final dbSnapshot) {
      if (!dbSnapshot.hasData) {
        return const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        );
      }

      return BlocProvider(
        create: (final context) =>
            PartnerManagementCubit(database: dbSnapshot.data!),
        child: BlocBuilder<PartnerManagementCubit, PartnerManagementState>(
          builder: (final context, final state) => Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  // Reload on return: the partner profile screen mutates
                  // partner data through its own cubit instance, so this
                  // tab's snapshot is stale the moment we come back.
                  onTap: () async {
                    await Navigator.pushNamed(context, '/partnerProfile');
                    if (context.mounted) {
                      await context
                          .read<PartnerManagementCubit>()
                          .loadPartnerData();
                    }
                  },
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Current Partner',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (state is PartnerManagementLoading)
                          const Center(child: CircularProgressIndicator())
                        else if (state is PartnerManagementLoaded &&
                            state.currentPartner != null)
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundImage:
                                    state.currentPartner!.profilePhotoUrl !=
                                        null
                                    ? NetworkImage(
                                        state.currentPartner!.profilePhotoUrl!,
                                      )
                                    : null,
                                child:
                                    state.currentPartner!.profilePhotoUrl ==
                                        null
                                    ? Text(
                                        state.currentPartner!.displayName
                                            .substring(0, 1)
                                            .toUpperCase(),
                                        style: const TextStyle(fontSize: 20),
                                      )
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.currentPartner!.displayName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (state
                                        .currentPartner!
                                        .relationshipType
                                        .isNotEmpty)
                                      Text(
                                        state.currentPartner!.relationshipType,
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.secondary,
                                          fontSize: 14,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              _buildVerificationIcon(
                                state.currentPartner!.verificationLevel,
                                context,
                              ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              const Icon(
                                Icons.person_add,
                                size: 48,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'No active partner',
                                style: TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap to add a partner',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),
                PartnerDevicePairingTile(
                  partner: state is PartnerManagementLoaded
                      ? state.currentPartner
                      : null,
                  onReturned: () =>
                      context.read<PartnerManagementCubit>().loadPartnerData(),
                ),
                PartnerProximitySection(
                  partner: state is PartnerManagementLoaded
                      ? state.currentPartner
                      : null,
                ),
                ProceptivityTile(
                  partner: state is PartnerManagementLoaded
                      ? state.currentPartner
                      : null,
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _buildVerificationIcon(
    final VerificationLevel level,
    final BuildContext context,
  ) {
    IconData icon;
    Color color;

    switch (level) {
      case VerificationLevel.unverified:
        icon = Icons.shield_outlined;
        color = Colors.grey;
      case VerificationLevel.basic:
        icon = Icons.verified_outlined;
        color = Colors.blue;
      case VerificationLevel.standard:
        icon = Icons.verified;
        color = Colors.green;
      case VerificationLevel.enhanced:
        icon = Icons.workspace_premium;
        color = Colors.orange;
      case VerificationLevel.premium:
        icon = Icons.stars;
        color = Colors.purple;
    }

    return Icon(icon, color: color, size: 24);
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Account',
    canGoBack: false,
    body: StreamBuilder<auth.User?>(
      stream: auth.FirebaseAuth.instance.authStateChanges(),
      builder: (final context, final snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            if (auth.FirebaseAuth.instance.currentUser == null) ...[
              const AccountAuthWidget(),
              const SizedBox(height: 16),
            ],
            // User Profile Section
            _buildProfileSection(context),
            const SizedBox(height: 16),

            // Security Section
            _buildSectionHeader(
              context,
              title: 'Security',
              icon: Icons.security,
            ),
            _buildSecuritySection(context),
            const SizedBox(height: 16),

            // Partner Section
            _buildSectionHeader(context, title: 'Partner', icon: Icons.people),
            _buildPartnerSection(context),
            const SizedBox(height: 16),

            // Flic Button Section
            _buildSectionHeader(
              context,
              title: 'Safeword Bystander Buttons',
              icon: Icons.radio_button_checked,
            ),
            _buildFlicButtonSection(context),
            const SizedBox(height: 24),

            // API test buttons are developer tooling — hidden from
            // release builds (APP-309).
            if (kDebugMode) ...[
              ElevatedButton(
                onPressed: () async {
                  await authService.authorizedGet('sanitycheck');
                  // Show feedback...
                },
                child: const Text('Make an authorized request'),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  // Unauth request...
                },
                child: const Text('Make an unauthorized request'),
              ),
            ],
            const SizedBox(height: 24),

            // App Version
            Center(
              child: Text(
                'Safeword v1.0.0',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        );
      },
    ),
  );

  Widget _buildSecuritySection(final BuildContext context) => Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ListTile(
      leading: Icon(
        _biometricsRegistered ? Icons.fingerprint : Icons.fingerprint_outlined,
        color: _biometricsRegistered
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.error,
      ),
      title: Text(
        _biometricsRegistered ? 'Biometrics Enabled' : 'Security Not Set Up',
      ),
      subtitle: Text(
        _biometricsRegistered
            ? 'Your account is protected with biometrics'
            : 'Add an extra layer of security',
      ),
      trailing: ElevatedButton(
        onPressed: () async {
          await registerBiometrics(context);
          await _checkBiometricStatus();
        },
        child: Text(_biometricsRegistered ? 'Change' : 'Set Up'),
      ),
    ),
  );
}
