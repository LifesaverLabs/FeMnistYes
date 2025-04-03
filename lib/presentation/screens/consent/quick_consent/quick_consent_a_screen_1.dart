import 'package:flutter/material.dart';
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

  void _giveConsent(BuildContext context) {
    if (_allChecked) {
      Navigator.of(context).pushNamed('/listening');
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
              onPressed: () async {
                final success = await authenticateUser(context);
                final message =
                    success
                        ? 'Authenticated.'
                        : 'Authentication failed. Consent not given.';
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(message)));
                if (success) {
                  if (_allChecked) {
                    _giveConsent(context);
                  } else {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("Please don't undress if not all those items are true.")));
                  }
                } else {
                  Navigator.of(context).popUntil((route) => route.isFirst);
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
