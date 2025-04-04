import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:healthyconsent/navigation_keys.dart';
import 'package:healthyconsent/presentation/screens/listening/listening_screen/listening_screen_home.dart';
import 'package:healthyconsent/presentation/widgets/google_maps_place_picker.dart';
import 'package:healthyconsent/service/biometric_PIN_authentication.dart';
import 'package:healthyconsent/service/secret_manager.dart';
import 'package:place_picker_google/place_picker_google.dart';

class _ConsentItem {
  final String text;
  bool checked;
  _ConsentItem(this.text, {this.checked = false});
}

class QuickConsentAScreen1 extends StatefulWidget {
  const QuickConsentAScreen1({super.key});

  @override
  State<QuickConsentAScreen1> createState() => _QuickConsentAScreen1State();
}

class _QuickConsentAScreen1State extends State<QuickConsentAScreen1> {
  final List<_ConsentItem> _items = [
    _ConsentItem("Neither of us have had more than one alcoholic drink."),
    _ConsentItem(
      "We are using 10K quality triple- or double-layer birth control.",
    ),
    _ConsentItem("We both fully understand what is being consented to."),
    _ConsentItem("We are both enthusiastically willing participants."),
    _ConsentItem(
      'We know we can revoke consent at any time with the active digital safewords ("Yellow Light", "Red Light", "Red Flag!).',
    ),
    _ConsentItem(
      'I am excited  to use green flags like "Green Light" or "Yes Yes Yes!!"',
    ),
  ];

  bool get _allChecked => _items.every((item) => item.checked);

  void _onCheckboxChanged(int index, bool? value) {
    setState(() {
      _items[index].checked = value ?? false;
    });
  }

  void _giveConsent(BuildContext context, {bool? apeOverride = false}) {
    // Make entries to repositories
    if (apeOverride != null && apeOverride) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "We logged an ape override. Please be careful. Use your safewords.",
          ),
        ),
      );
    }
    print("Navigating to /placepicker");
    consentNavigatorKey.currentState?.pushReplacementNamed('/placepicker');
  }

  void _showOverrideDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Consent Warning"),
            content: const Text(
              "We don't believe legal consent is possible. Do you want to have sex anyway? "
              "This could be reclassified as an ape or a rape now or later if you do.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(), // Cancel
                child: const Text("Cancel"),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final success = await authenticateUser(context);
                  final message =
                      success
                          ? 'Authenticated.'
                          : 'Authentication failed. Consent not given.';
                  if (success) {
                    Navigator.of(context).pop();
                    _giveConsent(context, apeOverride: true);
                  } else {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(message)));
                  }
                },
                child: const Text("Consent Anyway"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Color buttonColor = _allChecked ? Colors.green : Colors.grey;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text('Quick Consent'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                return CheckboxListTile(
                  title: Text(_items[index].text),
                  value: _items[index].checked,
                  onChanged: (value) => _onCheckboxChanged(index, value),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Builder(
              builder: (localContext) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: buttonColor),
                  onPressed: () async {
                    if (_allChecked) {
                      final success = await authenticateUser(localContext);
                      final message =
                          success
                              ? 'Authenticated.'
                              : 'Authentication failed. Consent not given.';
                      ScaffoldMessenger.of(localContext).showSnackBar(SnackBar(content: Text(message)));
                      if (success) {
                        _giveConsent(localContext, apeOverride: false);
                      }
                    } else {
                      _showOverrideDialog(localContext);
                    }
                  },
                  child: const Text('Give Consent'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
