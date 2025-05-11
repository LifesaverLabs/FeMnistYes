import 'package:flutter/material.dart';
import 'package:saferyes/navigation_keys.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';

class _ConsentItem {
  final String text;
  bool checked;
  _ConsentItem(this.text, {this.checked = false});
}

class QuickConsentAScreen1 extends StatefulWidget {
  const QuickConsentAScreen1({super.key, required this.consentMode, required this.practiceMode});

  final String consentMode;
  final bool practiceMode;

  @override
  State<QuickConsentAScreen1> createState() => _QuickConsentAScreen1State();
}

class _QuickConsentAScreen1State extends State<QuickConsentAScreen1> {
  late String consentMode;
  late bool practiceMode;

  @override
  void initState() {
    consentMode = widget.consentMode;
    practiceMode = widget.practiceMode;
    super.initState();
  }

  final List<_ConsentItem> _items = [
    _ConsentItem(
      "We are using triple- or double-layer high-quality birth control or we want to get pregnant and be responsible parents.",
    ),
    _ConsentItem("Neither of us have had more than one alcoholic drink. We're not intoxicated in any way."),    
    _ConsentItem("We both fully understand what 'baseball base' is being consented to."),
    _ConsentItem("We are both enthusiastically willing participants."),
    _ConsentItem(
      'We know we can revoke consent at any time with the active digital stopwords ("Yellow Light", "Red Light", "Red Flag!).',
    ),
    _ConsentItem(
      'I am excited to use fair green flags like "Green Light" or "Yes Yes Yes!!" when deserved',
    ),
        _ConsentItem(
      'I will protect the integrity of the consent grading system',
    ),
    _ConsentItem("We're both above the age of consent or have a true Romeo and Juliet exception under local law."),


  ];

  bool get _allChecked => _items.every((item) => item.checked);

  void _checkAllItems() {
    setState(() {
      for (var item in _items) {
        item.checked = true;
      }
    });
  }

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
    print("Navigating to /placepicker with consentMode: $consentMode and practiceMode: $practiceMode");
    Navigator.of(context).pushNamed('/placepicker', arguments: {'consentMode': consentMode, 'practiceMode': practiceMode});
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

    return BaseScaffold(
      title: "Quick Consent",
      overrideNavigator: consentNavigatorKey.currentState,
      canGoBack: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _checkAllItems,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text("Thoughtfully Check All After Reading"),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                return CheckboxListTile(
                  title: Text(_items[index].text, style: const TextStyle(fontSize: 14)),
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
                      ScaffoldMessenger.of(
                        localContext,
                      ).showSnackBar(SnackBar(content: Text(message)));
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
