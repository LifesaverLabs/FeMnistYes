import 'package:biometric_signature/android_config.dart';
import 'package:biometric_signature/ios_config.dart';
import 'package:biometric_signature/biometric_signature.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HealthyConsentAScreen1 extends StatefulWidget {
  HealthyConsentAScreen1({super.key});

  @override
  State<HealthyConsentAScreen1> createState() => _HealthyConsentAScreen1State();
}

class _HealthyConsentAScreen1State extends State<HealthyConsentAScreen1> {
  final BiometricSignature _biometricSignature = BiometricSignature();

  @override
  void initState() {
    super.initState();
  }

  Future<void> buttonBiometricsInit() async {
    try {
      final String? biometricsType =
          await _biometricSignature.biometricAuthAvailable();
      debugPrint("biometricsType : $biometricsType");
      // if (condition) {
      final bool? result = await _biometricSignature.deleteKeys();
      // }
      final bool doExist =
          await _biometricSignature.biometricKeyExists(checkValidity: true) ??
          false;
      debugPrint("doExist : $doExist");
      if (!doExist) {
        final String? publicKey = await _biometricSignature.createKeys(
          androidConfig: AndroidConfig(useDeviceCredentials: true),
          iosConfig: IosConfig(useDeviceCredentials: false),
        );
        debugPrint("publicKey : $publicKey");
      }
      final String? signature = await _biometricSignature.createSignature(
        options: {
          "payload": "Biometric payload",
          "promptMessage": "You are Welcome!",
          "shouldMigrate": "true",
          "allowDeviceCredentials": "true",
        },
      );
      debugPrint("signature : $signature");
    } on PlatformException catch (e) {
      debugPrint(e.message);
      debugPrint(e.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text('Healthy Consent'),
      ),
      body: Column(
        children: [
          Center(child: Text("Healthy Consent A Pursuit: Option A")),
          ElevatedButton(
            onPressed: () async {
              final biometrics =
                  await _biometricSignature.biometricAuthAvailable();
              debugPrint(biometrics);
              if (!biometrics!.contains("none, ")) {
                try {
                  await buttonBiometricsInit();
                  Navigator.of(context).pushNamed('/listening');
                } on PlatformException catch (e) {
                  debugPrint(e.message);
                  debugPrint(e.code);
                }
              }
            },
            child: Text("Start Listening"),
          ),
        ],
      ),
    );
  }
}
