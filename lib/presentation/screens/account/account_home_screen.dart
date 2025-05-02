import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:saferyes/models/partner_profile.dart';
import 'package:saferyes/models/user_profile.dart';
import 'package:saferyes/presentation/widgets/account_auth.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/presentation/widgets/bluetooth_pairing.dart';
import 'package:saferyes/presentation/widgets/dev_google_sign_in_button.dart';
import 'package:saferyes/presentation/widgets/flic_button_connector.dart';
import 'package:saferyes/presentation/widgets/user_profile.dart';
import 'package:saferyes/service/auth_service.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';
import 'package:local_auth/local_auth.dart';

final localAuth = LocalAuthentication();

class AccountHomeScreen extends StatefulWidget {
  const AccountHomeScreen({super.key});

  @override
  State<AccountHomeScreen> createState() => _AccountHomeScreenState();
}

class _AccountHomeScreenState extends State<AccountHomeScreen> {
  final ScrollController _scrollController = ScrollController();

  PartnerProfile? _linkedPartner;
  bool _biometricsRegistered = false;

  Color _buttonColorAuthRequest = Colors.red;
  Color _buttonColorUnauthRequest = Colors.red;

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
        await secureStorage.read(key: 'has_onboarded') == 'true';
    setState(() {
      _biometricsRegistered = hasOnboarded;
    });
  }

  Future<void> _loadUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() {
      _isLoadingProfile = true;
      _profileError = null;
    });
    try {
      final profile = await fetchUserProfile(user);
      setState(() {
        _userProfile = profile;
      });
    } catch (e) {
      setState(() {
        _profileError = e.toString();
      });
    } finally {
      setState(() {
        _isLoadingProfile = false;
      });
    }
  }

  void _onPartnerLinked(PartnerProfile partner) {
    setState(() {
      _linkedPartner = partner;
    });
  }

  void _onUnlink() {
    setState(() {
      _linkedPartner = null;
    });
  }

  Future<UserProfile> fetchUserProfile(User user) async {
    return UserProfile(
      displayName: user.displayName ?? user.email ?? "Anonymous",
      photoUrl: user.photoURL,
      birthdate: DateTime(1986, 3, 31),
      affiliation: "Georgia Tech",
      achievementIcons: [
        "agreement",
        "A+",
        "calendaring",
        "organ_donor",
        "std_free",
        "validation",
        "birth_control",
        "justice",
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Account & Partner Link",
      canGoBack: false,
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          final user = snapshot.data;

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (user == null) ...[
                  const AccountAuthWidget(),
                ] else ...[
                  if (_isLoadingProfile)
                    const CircularProgressIndicator()
                  else if (_profileError != null)
                    Text('Error: $_profileError')
                  else if (_userProfile != null)
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 24),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            UserProfileWidget(profile: _userProfile!),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed:
                                    () async => FirebaseAuth.instance.signOut(),
                                child: const Text("Sign Out"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
                if (!_biometricsRegistered) ...[
                  ElevatedButton.icon(
                    icon: const Icon(Icons.fingerprint),
                    onPressed: () async {
                      await registerBiometrics(context);
                      await _checkBiometricStatus();
                    },
                    label: const Text('Set PIN & Enable Biometrics'),
                  ),
                  const SizedBox(height: 24),
                ],
                const SizedBox(height: 24),
                // Partner Link Section
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.link, size: 32),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Partner Link Status",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _linkedPartner == null
                                    ? Chip(
                                      label: const Text("Unlinked"),
                                      backgroundColor: Colors.orange[100],
                                      avatar: const Icon(
                                        Icons.warning_amber,
                                        size: 18,
                                      ),
                                    )
                                    : Chip(
                                      label: Text(
                                        "Linked to ${_linkedPartner!.partnerName}",
                                      ),
                                      backgroundColor: Colors.green[100],
                                      avatar: const Icon(
                                        Icons.check_circle,
                                        size: 18,
                                      ),
                                    ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _linkedPartner == null
                            ? Column(
                              children: [
                                const Text(
                                  "Link your partner using secure Bluetooth pairing. This lets you both share consents and validate key actions together.",
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.bluetooth),
                                  label: const Text(
                                    "Link with Partner via Bluetooth",
                                  ),
                                  onPressed: () {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(24),
                                        ),
                                      ),
                                      builder:
                                          (context) => BluetoothPairingWidget(
                                            onPartnerLinked: _onPartnerLinked,
                                          ),
                                    );
                                  },
                                ),
                              ],
                            )
                            : Column(
                              children: [
                                CircleAvatar(
                                  radius: 32,
                                  backgroundImage: NetworkImage(
                                    _linkedPartner!.partnerPhotoUrl,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _linkedPartner!.partnerName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextButton.icon(
                                  onPressed: _onUnlink,
                                  icon: const Icon(Icons.link_off),
                                  label: const Text("Unlink Partner"),
                                ),
                              ],
                            ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    final response = await authService.authorizedGet(
                      "sanitycheck",
                    );
                    if (response.statusCode == 200) {
                      setState(() {
                        _buttonColorAuthRequest = Colors.green;
                      });
                    }
                  },
                  style: ButtonStyle(
                    foregroundColor: WidgetStateProperty.all(Colors.white),
                    backgroundColor: WidgetStateProperty.all(
                      _buttonColorAuthRequest,
                    ),
                  ),
                  child: const Text("Make an authorized request"),
                ),
                ElevatedButton(
                  child: const Text("Make an unauthorized request"),
                  onPressed: () async {
                    final uri = Uri.parse(
                      "https://saferyes-api-995449297107.us-central1.run.app/api/sanitycheck",
                    );
                    final response = await http.get(uri);
                    if (response.statusCode == 200) {
                      setState(() {
                        _buttonColorUnauthRequest = Colors.green;
                      });
                    }
                  },
                  style: ButtonStyle(
                    foregroundColor: WidgetStateProperty.all(Colors.white),
                    backgroundColor: WidgetStateProperty.all(
                      _buttonColorUnauthRequest,
                    ),
                  ),
                ),
                FlicButtonConnector(),
                DevGoogleSignInButton()
              ],
            ),
          );
        },
      ),
    );
  }
}
