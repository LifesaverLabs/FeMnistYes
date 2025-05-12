import 'dart:io';

import 'package:flutter/material.dart';
import 'package:saferyes/navigation_keys.dart';
import 'package:saferyes/service/secret_manager.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ContactYourRepsReversibleSpermBlock extends StatelessWidget {
  const ContactYourRepsReversibleSpermBlock({super.key});

  Future<Map<String, String>> lookupCongressionalEmails(
    Position position,
  ) async {
    final String civicApiKey;
    if (Platform.isAndroid) {
      civicApiKey =
          await SecretManager.getSecret("GOOGLE_CIVIC_API_KEY_ANDROID") ?? "";
    } else if (Platform.isIOS) {
      civicApiKey =
          await SecretManager.getSecret("GOOGLE_CIVIC_API_KEY_IOS") ?? "";
    } else {
      civicApiKey = "Unsupported platform";
    }

    final url = Uri.parse(
      'https://www.googleapis.com/civicinfo/v2/representatives'
      '?key=$civicApiKey'
      '&address=${position.latitude},${position.longitude}',
    );

    final response = await http.get(url);
    debugPrint(
      "Google Civic API Response: ${response.statusCode}, ${response.body}",
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch representatives');
    }

    final data = jsonDecode(response.body);

    String? houseEmail;
    String? senatorEmails;

    final offices = data['offices'] as List<dynamic>;
    final officials = data['officials'] as List<dynamic>;

    for (final office in offices) {
      final name = office['name'] as String;
      final indices = List<int>.from(office['officialIndices']);

      if (name.contains('United States Senate')) {
        senatorEmails = indices
            .map((i) => officials[i]['emails']?[0])
            .whereType<String>()
            .join(',');
      } else if (name.contains('United States House of Representatives')) {
        houseEmail = officials[indices.first]['emails']?[0];
      }
    }

    return {
      'house': houseEmail ?? 'support@healthyconsent.com',
      'senators': senatorEmails ?? 'support@healthyconsent.com',
    };
  }

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return await Geolocator.getCurrentPosition();
  }

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      title: const Text("Reversible Male Sperm Block (ex: ADAM by Contraline)"),
      subtitle: const Text(
        "Score: 4.99 / 5 - Miracle not yet widely available",
      ),
      value: false,
      onChanged: (_) {
        showDialog(
          context: context,
          builder:
              (dialogContext) => AlertDialog(
                title: const Text("Not fully approved in the US yet"),
                content: const Text(
                  "This type of contraception would be a miracle. It's almost there, we just need to accelerate clinical trials. Do you want to contact your Congressional Representatives about this? It could get us reversible sperm block faster and cut a huge piece of the Gordian knot on the difficult pro-choice/pro-life debate.\n\nUntil wide release, you've got to pick other forms of birth control.",
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text("Don't Write"),
                  ),
                  TextButton(
                    onPressed: () async {
                      final pos = await getCurrentLocation();
                      final emails = await lookupCongressionalEmails(pos);
                      final Uri emailUri = Uri(
                        scheme: 'mailto',
                        path: emails['house'],
                        query: Uri.encodeFull(
                          'subject=Support Reversible Sperm Block Trials',
                        ),
                      );
                      launchUrl(emailUri);
                      Navigator.of(dialogContext).pop();
                    },
                    child: const Text("Message House Rep"),
                  ),
                  TextButton(
                    onPressed: () async {
                      final pos = await getCurrentLocation();
                      final emails = await lookupCongressionalEmails(pos);
                      final Uri emailUri = Uri(
                        scheme: 'mailto',
                        path: emails['senators'],
                        query: Uri.encodeFull(
                          'subject=Support Reversible Sperm Block Trials' +
                              'body=Dear Senator Test\nI want to support reversible sperm blocks.\n\nHarmlessly,\nYour Name',
                        ),
                      );
                      launchUrl(emailUri);
                      Navigator.of(dialogContext).pop();
                    },
                    child: const Text("Message Senators"),
                  ),
                ],
              ),
        );
      },
    );
  }
}
