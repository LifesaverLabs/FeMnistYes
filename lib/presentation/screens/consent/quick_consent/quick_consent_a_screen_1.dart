import 'package:flutter/material.dart';
import 'package:healthyconsent/presentation/screens/listening/listening_screen/listening_screen_home.dart';
import 'package:healthyconsent/service/biometric_PIN_authentication.dart';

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
    _ConsentItem("We know we can revoke consent at any time."),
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("We logged an ape override. Please be careful. Use your safewords.")));
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const ListeningScreenHome()),
    );
  }

  void _showOverrideDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
              final message = success
                ? 'Authenticated.'
                : 'Authentication failed. Consent not given.';
              if (success) {
                _giveConsent(context, apeOverride: true);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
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
          Center(child: Text("Quick Consent A Pursuit: Option A")),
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
              child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
              ),
              onPressed: () async {
                if (_allChecked) {
                  final success = await authenticateUser(context);
                  final message = success
                    ? 'Authenticated.'
                    : 'Authentication failed. Consent not given.';
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                  if (success) {
                    _giveConsent(context, apeOverride: false);
                  }
                } else { 
                  _showOverrideDialog(context);
                }
              },
              child: const Text('Give Consent'),
            ),
          ),
        ],
      ),
    );
  }
}
