import 'package:flutter/material.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';

class BiometricEnrollmentScreen extends StatefulWidget {
  const BiometricEnrollmentScreen({super.key});

  @override
  State<BiometricEnrollmentScreen> createState() =>
      _BiometricEnrollmentScreenState();
}

class _BiometricEnrollmentScreenState extends State<BiometricEnrollmentScreen> {
  bool areBiometricsEnrolled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enroll Biometrics')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!areBiometricsEnrolled)
              const Text(
                'Enroll Your Biometrics',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            if (areBiometricsEnrolled)
              const Text(
                'Biometrics Enrolled',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 20),
            if (!areBiometricsEnrolled)
              const Text(
                'Use your fingerprint or face to secure your account.',
                textAlign: TextAlign.center,
              ),
            if (areBiometricsEnrolled)
              const Text(
                'Your biometrics have been successfully enrolled.',
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 40),
            if (!areBiometricsEnrolled)
              ElevatedButton(
                onPressed: () async {
                  final status = await registerBiometrics(context);
                  areBiometricsEnrolled =
                      status ==
                      BiometricRegistrationStatus.strongBiometricsEnabled;
                  setState(() {});
                },
                child: const Text('Enroll Biometrics'),
              ),
            if (areBiometricsEnrolled)
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/permissions');
                },
                child: const Text('Next'),
              ),
          ],
        ),
      ),
    );
  }
}
