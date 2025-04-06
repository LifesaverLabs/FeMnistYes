import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:healthyconsent/presentation/widgets/base_scaffold.dart';
import 'package:healthyconsent/service/biometric_PIN_authentication.dart';
import 'package:local_auth/local_auth.dart';

final secureStorage = FlutterSecureStorage();
final localAuth = LocalAuthentication();

class AccountHomeScreen extends StatelessWidget {
  const AccountHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Account & Partner Link",
      body: Center(
        child: ElevatedButton(
          onPressed: () => registerPinAndBiometrics(context),
          child: const Text('Set PIN & Enable Biometrics'),
        ),
      ),
      canGoBack: false
    );
  }
}
