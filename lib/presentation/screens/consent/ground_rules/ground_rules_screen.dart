// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/service/biometric_pin_authentication.dart';

class GroundRulesScreen extends StatefulWidget {
  final String consentMode;
  final bool practiceMode;

  const GroundRulesScreen({
    super.key,
    required this.consentMode,
    required this.practiceMode,
  });

  static const Color safetyOrange = Color(0xFFFF6600);

  @override
  State<GroundRulesScreen> createState() => _GroundRulesScreenState();
}

class _GroundRulesScreenState extends State<GroundRulesScreen> {
  // Track toggled state for each rule
  late List<bool> _showYesList;

  // Controller for PageView
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _showYesList = List.filled(_groundRules.length, false);
    _pageController = PageController(initialPage: 0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get isCustom => _showYesList.any((v) => v);

  void _toggleRule(int idx) {
    setState(() {
      _showYesList[idx] = !_showYesList[idx];
    });
  }

  @override
  Widget build(BuildContext context) {
    // Separate rules by changeability
    final List<GroundRulePair> unchangeableRules = _groundRules
        .where((rule) => rule.yesText == null)
        .toList();
    final List<GroundRulePair> changeableRules = _groundRules
        .where((rule) => rule.yesText != null)
        .toList();

    // Create a map to track the original indices of rules for proper toggling
    final Map<GroundRulePair, int> ruleToOriginalIndex = {};
    for (int i = 0; i < _groundRules.length; i++) {
      ruleToOriginalIndex[_groundRules[i]] = i;
    }

    return BaseScaffold(
      title: isCustom ? "Custom Ground Rules" : "Vanilla Ground Rules",
      canGoBack: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logos/healthy_consent_hand_heart_logo.png',
              height: 100,
              width: 100,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
            Text(
              isCustom ? 'Custom Ground Rules' : 'Vanilla Ground Rules',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: GroundRulesScreen.safetyOrange,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'These ground rules help ensure everyone feels safe, respected, and comfortable.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Page indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Page ${_currentPage + 1} of 2',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(width: 8),
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentPage == 0
                            ? GroundRulesScreen.safetyOrange
                            : Colors.grey[300],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentPage == 1
                            ? GroundRulesScreen.safetyOrange
                            : Colors.grey[300],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Swipeable container
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (int page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                children: [
                  // First page - Unchangeable rules (cannot be toggled)
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          child: Text(
                            'Non-Negotiable Ground Rules',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: GroundRulesScreen.safetyOrange,
                                ),
                          ),
                        ),
                        ...List.generate(
                          unchangeableRules.length,
                          (idx) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: _GroundRuleTile(
                              pair: unchangeableRules[idx],
                              showYes:
                                  _showYesList[ruleToOriginalIndex[unchangeableRules[idx]]!],
                              onToggle: null, // These are unchangeable
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Second page - Changeable rules (can be toggled)
                  SingleChildScrollView(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          child: Text(
                            'Customizable Ground Rules',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: GroundRulesScreen.safetyOrange,
                                ),
                          ),
                        ),
                        Text(
                          'Long press on any rule to toggle between options',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ...List.generate(
                          changeableRules.length,
                          (idx) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: _GroundRuleTile(
                              pair: changeableRules[idx],
                              showYes:
                                  _showYesList[ruleToOriginalIndex[changeableRules[idx]]!],
                              onToggle: () => _toggleRule(
                                ruleToOriginalIndex[changeableRules[idx]]!,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Navigation buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentPage > 0)
                  ElevatedButton.icon(
                    onPressed: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Previous'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: Colors.black87,
                    ),
                  )
                else
                  const SizedBox(width: 100), // Placeholder for layout balance

                if (_currentPage < 1)
                  ElevatedButton.icon(
                    onPressed: () {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Next'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GroundRulesScreen.safetyOrange,
                    ),
                  )
                else
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () async {
                      if (!mounted) return;
                      // Store navigator before async operation
                      final navigator = Navigator.of(context);

                      // context used here for authenticateUser, if it's problematic, it would be a separate lint
                      final authenticated = await authenticateUser(context);

                      // Check mounted status after await
                      if (!mounted) return;
                      if (authenticated) {
                        navigator.pushNamed(
                          '/placePicker',
                          arguments: {
                            'consentMode': widget.consentMode,
                            'practiceMode': widget.practiceMode,
                          },
                        );
                      }
                    },
                    child: const Text("We Agree"),
                  ),
              ],
            ),
          ],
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
    noText: "Never ever any choking or strangulation",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No recording photos or videos during sex",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText:
        "You agree to confidential audio recordings if you're in a Yellow Light conflict or worse",
    yesText: null, // Not changeable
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
    noText: "No spanking",
    yesText: "Soft spanking is sexy", // Not changeable
  ),
  GroundRulePair(
    noText: "No slapping",
    yesText: "Very very soft slapping is allowed",
  ),
  GroundRulePair(
    noText: "No biting",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No hair pulling",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "Don't mindlessly copy violent or degrading porn scripts or scenes",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No unprotected sex",
    yesText: null, // Not changeable
  ),
  GroundRulePair(
    noText: "No degrading talk",
    yesText: "Yes, let's do dirty talk",
  ),
  GroundRulePair(
    noText:
        "No cumming in anyone's mouth or eyes -- if you cum, cum in a condom or on a towel or the floor",
    yesText: "Yes, let's cum in each other's mouth, we enjoy the taste",
  ),
  GroundRulePair(
    noText: "No anal play or anal sex",
    yesText: "Yes, we're open to butt play",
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
  const _GroundRuleTile({
    required this.pair,
    required this.showYes,
    this.onToggle,
  });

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
                showYes && isChangeable
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                color: GroundRulesScreen.safetyOrange,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  showYes && isChangeable ? pair.yesText! : pair.noText,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontSize: 16),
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
