import 'package:flutter/material.dart';
import 'package:healthyconsent/presentation/widgets/base_scaffold.dart';
import 'package:healthyconsent/service/secret_manager.dart';
import 'package:http/http.dart' as http;

class EmergencyHomeScreen extends StatefulWidget {
  const EmergencyHomeScreen({super.key});

  @override
  State<EmergencyHomeScreen> createState() => _EmergencyHomeScreenState();
}

class _EmergencyHomeScreenState extends State<EmergencyHomeScreen> {
  String? noonLightSecret;
  String? responseBody;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadSecretAndCallApi();
  }

  Future<void> _loadSecretAndCallApi() async {
    try {
      final secret = await SecretManager.getSecret("NOONLIGHT_SECRET");
      final url = Uri.https('example.com', 'whatsit/create');

      final response = await http.post(url, body: {
        'name': 'doodle',
        'color': 'blue',
        'secret': secret, // assuming you're sending it
      });

      if (response.statusCode == 200) {
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
        setState(() {
          noonLightSecret = secret;
          responseBody = response.body;
        });
      } else {
        print('Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Consent Emergency!!",
      body: Center(
        child: Text(noonLightSecret != null
            ? 'Secret loaded and response received.'
            : 'Loading...'),
      ),
    );
  }
}