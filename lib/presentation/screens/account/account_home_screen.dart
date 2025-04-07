import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:saferyes/presentation/widgets/account_auth.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/presentation/widgets/bluetooth_pairing.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';
import 'package:local_auth/local_auth.dart';

final secureStorage = FlutterSecureStorage();
final localAuth = LocalAuthentication();

class AccountHomeScreen extends StatelessWidget {
  const AccountHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Account & Partner Link",
      body: SingleChildScrollView(
        child: Column(
          children: [
            Center(
              child: ElevatedButton(
                onPressed: () => registerPinAndBiometrics(context),
                child: const Text('Set PIN & Enable Biometrics'),
              ),
            ),
            AccountAuthWidget(),
            BluetoothPairingWidget()
          ],
        ),
      ),
      canGoBack: false
    );
  }
}
