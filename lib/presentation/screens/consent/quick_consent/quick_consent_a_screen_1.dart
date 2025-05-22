import 'package:flutter/material.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';

class _ConsentItem {
  final String text;
  bool checked;
  _ConsentItem(this.text, {this.checked = false});
}

class QuickConsentAScreen1 extends StatefulWidget {
  const QuickConsentAScreen1({
    super.key,
    required this.consentMode,
    required this.practiceMode,
  });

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
      "I'm certain I'm not drunk or intoxicated -- I'm totally sober or slightly high or tipsy but nothing worse.",
    ),
    _ConsentItem("I swear I won't go any farther than my partner wishes."),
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
    print(
      "Navigating to /stdTalk with consentMode: $consentMode and practiceMode: $practiceMode",
    );
    Navigator.of(context).pushNamed(
      '/stdTalk',
      arguments: {
        'consentMode': consentMode,
        'practiceMode': practiceMode,
        'partner1Name': 'Adam',
        'partner2Name': 'Eve',
        'partner1TestedAgo': '3 months ago',
        'partner2TestedAgo': '5 days ago',
        'partner1Evidence': 'Self-reported',
        'partner2Evidence': 'Verified from Medical Records',
      },
    );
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
    Color buttonColor = _allChecked ? Colors.green : Colors.grey.shade400;
    final theme = Theme.of(context);

    return BaseScaffold(
      title: "Quick Consent",
      canGoBack: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.purple.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  color: Colors.blue.shade700,
                  size: 36,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Consent Checklist",
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Please thoughtfully check each item",
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _checkAllItems,
                  icon: const Icon(
                    Icons.checklist_rounded,
                    color: Colors.green,
                  ),
                  label: const Text("Check All After Reading"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.green.shade700,
                    side: BorderSide(color: Colors.green.shade200),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                itemCount: _items.length,
                separatorBuilder:
                    (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: CheckboxListTile(
                      title: Text(
                        _items[index].text,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: _items[index].checked,
                      onChanged: (value) => _onCheckboxChanged(index, value),
                      activeColor: Colors.blue.shade600,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18.0),
              child: Builder(
                builder: (localContext) {
                  return SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        elevation: _allChecked ? 4 : 0,
                      ),
                      onPressed: () async {
                        if (_allChecked) {
                          final success = await authenticateUser(localContext);
                          if (success) {
                            _giveConsent(localContext, apeOverride: false);
                          }
                        } else {
                          _showOverrideDialog(localContext);
                        }
                      },
                      child: const Text('Continue'),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
