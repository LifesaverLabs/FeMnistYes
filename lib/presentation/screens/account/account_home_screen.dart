import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:saferyes/models/user_profile.dart';
import 'package:saferyes/presentation/widgets/account_auth.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/presentation/widgets/bluetooth_pairing.dart';
import 'package:saferyes/presentation/widgets/user_profile.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';
import 'package:local_auth/local_auth.dart';

final localAuth = LocalAuthentication();

class AccountHomeScreen extends StatelessWidget {
  const AccountHomeScreen({super.key});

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
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (user == null) ...[
                  const AccountAuthWidget(),
                ] else ...[
                  FutureBuilder<UserProfile>(
                    future: fetchUserProfile(user),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const CircularProgressIndicator();
                      }
                      if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      }
                      final profile = snapshot.data!;
                      return Column(
                        children: [
                          UserProfileWidget(profile: profile),
                          TextButton(
                            onPressed: () async => FirebaseAuth.instance.signOut(),
                            child: const Text("Sign Out"),
                          ),
                        ],
                      );
                    },
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => registerPinAndBiometrics(context),
                  child: const Text('Set PIN & Enable Biometrics'),
                ),
                const SizedBox(height: 16),
                const BluetoothPairingWidget(),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Temporary mock. Replace with actual backend call or Firestore lookup.
  Future<UserProfile> fetchUserProfile(User user) async {
    // Example mock profile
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
        "justice"
      ],
    );
  }
}
