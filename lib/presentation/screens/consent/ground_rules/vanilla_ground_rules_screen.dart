import 'package:flutter/material.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';

class VanillaGroundRulesScreen extends StatefulWidget {
  final String consentMode;
  final bool practiceMode;

  const VanillaGroundRulesScreen({
    Key? key,
    required this.consentMode,
    required this.practiceMode,
  }) : super(key: key);

  static const Color safetyOrange = Color(0xFFFF6600);

  @override
  State<VanillaGroundRulesScreen> createState() => _VanillaGroundRulesScreenState();
}

class _VanillaGroundRulesScreenState extends State<VanillaGroundRulesScreen> {
  // Track toggled state for each rule
  late List<bool> _showYesList;

  @override
  void initState() {
    super.initState();
    _showYesList = List.filled(_groundRules.length, false);
  }

  bool get isCustom => _showYesList.any((v) => v);

  void _toggleRule(int idx) {
    setState(() {
      _showYesList[idx] = !_showYesList[idx];
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: isCustom ? "Custom Ground Rules" : "Vanilla Ground Rules",
      canGoBack: true,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logos/healthy_consent_hand_heart_logo.png',
                height: 120,
                width: 120,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              Text(
                isCustom ? 'Custom Ground Rules' : 'Vanilla Ground Rules',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: VanillaGroundRulesScreen.safetyOrange,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'These ground rules help ensure everyone feels safe, respected, and comfortable during your first sexual experience together. Always communicate and respect boundaries.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              ...List.generate(_groundRules.length, (idx) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: _GroundRuleTile(
                  pair: _groundRules[idx],
                  showYes: _showYesList[idx],
                  onToggle: _groundRules[idx].yesText != null
                      ? () => _toggleRule(idx)
                      : null,
                ),
              )),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    final authenticated = await authenticateUser(context);
                    if (authenticated) {
                      Navigator.of(context).pushReplacementNamed('/listening', arguments: {
                        'consentMode': widget.consentMode,
                        'practiceMode': widget.practiceMode,
                      });
                    }
                  },
                  child: const Text("We Agree"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GroundRulePair {
  final String noText;
  final String? yesText;
  const GroundRulePair({required this.noText, this.yesText});
}

final List<GroundRulePair> _groundRules = [
  GroundRulePair(
    noText: "No recording (photos/videos) during sex",
    yesText: "Yes, let's record (photos/videos) during sex",
  ),
  GroundRulePair(
    noText: "No pressure to continue or go further",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No penetration without clear consent",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No anal play or sex",
    yesText: "Yes, let's have anal play or sex",
  ),
  GroundRulePair(
    noText: "No slapping",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No biting",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No hair pulling",
    yesText: "Yes, let's pull each other's hair",
  ),
  GroundRulePair(
    noText: "Never ever any choking",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No unprotected sex",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No cumming in anyone's mouth or eyes -- if you cum, cum in a condom or on a towel or the floor",
    yesText: "Yes, let's cum in each other's mouth",
  ),
  GroundRulePair(
    noText: "No dirty talk unless you both want to, and then by all means, let loose!",
    yesText: "Yes, let's do dirty talk",
  ),
  GroundRulePair(
    noText: "Don't mindlessly copy porn scripts or scenes",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "Absolutely no ghosting after sex",
    yesText: null, // Not changeable
  ),
];

class _GroundRuleTile extends StatelessWidget {
  final GroundRulePair pair;
  final bool showYes;
  final VoidCallback? onToggle;
  const _GroundRuleTile({required this.pair, required this.showYes, this.onToggle});

  @override
  Widget build(BuildContext context) {
    final isChangeable = pair.yesText != null && onToggle != null;
    return GestureDetector(
      onLongPress: isChangeable ? onToggle : null,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          child: Row(
            children: [
              Icon(
                showYes && isChangeable ? Icons.check_circle : Icons.check_circle_outline,
                color: VanillaGroundRulesScreen.safetyOrange,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  showYes && isChangeable ? pair.yesText! : pair.noText,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16),
                ),
              ),
              if (isChangeable)
                Tooltip(
                  message: 'Long press to toggle',
                  child: Icon(Icons.swap_horiz, color: Colors.grey[500]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}


