// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

// Dart imports:
import 'dart:convert';
import 'dart:io';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

// Project imports:
import 'package:steadyyes/service/secret_manager.dart';

// Google Civic Information API has deprecated the /representatives endpoint and so far I haven't found any good free replacements

class ContactYourRepsReversibleSpermBlock extends StatelessWidget {
  const ContactYourRepsReversibleSpermBlock({super.key});

  Future<Map<String, String>> lookupCongressionalEmails(
    final Position position,
  ) async {
    final String civicApiKey;
    if (Platform.isAndroid) {
      civicApiKey =
          await SecretManager.getSecret('GOOGLE_CIVIC_API_KEY_ANDROID') ?? '';
    } else if (Platform.isIOS) {
      civicApiKey =
          await SecretManager.getSecret('GOOGLE_CIVIC_API_KEY_IOS') ?? '';
    } else {
      civicApiKey = 'Unsupported platform';
    }

    debugPrint(civicApiKey);

    final url = Uri.https(
      'civicinfo.googleapis.com',
      '/civicinfo/v2/representatives',
      {
        'key': civicApiKey,
        'address': '${position.latitude},${position.longitude}',
      },
    );

    final response = await http.get(url);
    debugPrint(
      'Google Civic API Response: ${response.statusCode}, ${response.body}',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch representatives');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    String? houseEmail;
    String? senatorEmails;

    final offices = data['offices'] as List<dynamic>;
    final officials = data['officials'] as List<dynamic>;

    for (final dynamic officeData in offices) {
      final office = officeData as Map<String, dynamic>;
      final name = office['name'] as String;
      final indices = List<int>.from(
        office['officialIndices'] as List<dynamic>,
      );

      if (name.contains('United States Senate')) {
        senatorEmails = indices
            .map((final i) {
              final official = officials[i] as Map<String, dynamic>;
              final emails = official['emails'] as List<dynamic>?;
              return emails?[0] as String?;
            })
            .whereType<String>()
            .join(',');
      } else if (name.contains('United States House of Representatives')) {
        final official = officials[indices.first] as Map<String, dynamic>;
        final emails = official['emails'] as List<dynamic>?;
        houseEmail = emails?[0] as String?;
      }
    }

    return {
      'house': houseEmail ?? 'support@healthyconsent.com',
      'senators': senatorEmails ?? 'support@healthyconsent.com',
    };
  }

  Future<Position> getCurrentLocation() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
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

    return Geolocator.getCurrentPosition();
  }

  @override
  Widget build(final BuildContext context) => CheckboxListTile(
    title: const Text('Reversible Male Sperm Block (ex: ADAM by Contraline)'),
    subtitle: const Text('Score: 4.99 / 5 - Miracle not yet widely available'),
    value: false,
    onChanged: (_) {
      showDialog<void>(
        context: context,
        builder: (final dialogContext) => AlertDialog(
          title: const Text('Not fully approved in the US yet'),
          content: const Text(
            "This type of contraception would be a miracle. It's almost there, we just need to accelerate clinical trials.\n\nDo you want to contact your Congressional Representatives about this? Federal research funding could get us reversible sperm block faster and cut a huge piece of the Gordian knot on the difficult pro-choice/pro-life debate.\n\nPoliticians talk a big game about being 'pro-life' or 'pro-choice', but when it comes to actually delivering new miraculous forms of contraceptives that cut down on unwanted pregnancies and abortions, they're not doing enough.\n\nUntil wide release, you've got to pick other forms of birth control.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Dismiss'),
            ),
          ],
        ),
      );
    },
  );
}
