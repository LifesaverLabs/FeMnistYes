// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/models/experience_preferences.dart';
import 'package:safeword/presentation/theme/app_colors.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/consent_flow_progress.dart';
import 'package:safeword/service/biometric_pin_authentication.dart';

class GroundRulesScreen extends StatefulWidget {
  const GroundRulesScreen({
    required this.consentMode,
    required this.practiceMode,
    this.effectiveDivision = ExperienceDivision.conservative,
    this.maleCouple = false,
    this.rules,
    super.key,
  });
  final String consentMode;
  final bool practiceMode;

  /// The couple's effective division — the cozier of the two partners'
  /// (APP-307). Gates which changeable rules may toggle to "yes".
  /// Defaults conservative when the couple's divisions aren't resolved.
  final ExperienceDivision effectiveDivision;

  /// True when both partners are men — shifts a couple of rules (anal
  /// play) to a gentler lane (APP-307). Defaults false, the stricter
  /// case, when the couple's genders aren't resolved.
  final bool maleCouple;

  /// Injectable rule set for tests; defaults to the module template list.
  final List<GroundRulePair>? rules;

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

  /// Active rule set (injectable for tests).
  List<GroundRulePair> get _rules => widget.rules ?? _groundRules;

  @override
  void initState() {
    super.initState();
    _showYesList = List.filled(_rules.length, false);
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get isCustom => _showYesList.any((final v) => v);

  void _toggleRule(final int idx) {
    setState(() {
      _showYesList[idx] = !_showYesList[idx];
    });
  }

  @override
  Widget build(final BuildContext context) {
    // A rule is offered as changeable only when its "yes" variant is
    // admitted at the couple's effective division; otherwise it stays a
    // firm rule (APP-307 §3.3).
    final List<GroundRulePair> unchangeableRules = _rules
        .where(
          (final rule) => !rule.toggleableAt(
            widget.effectiveDivision,
            maleCouple: widget.maleCouple,
          ),
        )
        .toList();
    final List<GroundRulePair> changeableRules = _rules
        .where(
          (final rule) => rule.toggleableAt(
            widget.effectiveDivision,
            maleCouple: widget.maleCouple,
          ),
        )
        .toList();

    // Create a map to track the original indices of rules for proper toggling
    final Map<GroundRulePair, int> ruleToOriginalIndex = {};
    for (int i = 0; i < _rules.length; i++) {
      ruleToOriginalIndex[_rules[i]] = i;
    }

    return BaseScaffold(
      title: isCustom ? 'Custom Ground Rules' : 'Vanilla Ground Rules',
      canGoBack: true,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          children: [
            ConsentFlowProgress(
              consentMode: widget.consentMode,
              step: ConsentFlowStep.groundRules,
            ),
            Image.asset(
              'assets/logos/healthy_consent_hand_heart_logo.webp',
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
                onPageChanged: (final int page) {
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
                          padding: const EdgeInsets.symmetric(vertical: 12),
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
                          (final idx) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: _GroundRuleTile(
                              pair: unchangeableRules[idx],
                              showYes:
                                  _showYesList[ruleToOriginalIndex[unchangeableRules[idx]]!],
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
                          padding: const EdgeInsets.symmetric(vertical: 12),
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
                          (final idx) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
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
                  const SizedBox(width: 100),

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
                      backgroundColor: AppColors.go,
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
                      if (!mounted) {
                        return;
                      }
                      // Store navigator before async operation
                      final navigator = Navigator.of(context);

                      // context used here for authenticateUser, if it's problematic, it would be a separate lint
                      final authenticated = await authenticateUser(context);

                      // Check mounted status after await
                      if (!mounted) {
                        return;
                      }
                      if (authenticated) {
                        await navigator.pushNamed(
                          '/placePicker',
                          arguments: {
                            'consentMode': widget.consentMode,
                            'practiceMode': widget.practiceMode,
                          },
                        );
                      }
                    },
                    child: const Text('We Agree'),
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
  const GroundRulePair({
    required this.noText,
    this.yesText,
    this.minimumDivision = ExperienceDivision.conservative,
    this.maleCoupleMinimumDivision,
  });
  final String noText;
  final String? yesText;

  /// The lowest experience division at which this rule's "yes" variant
  /// may be offered (APP-307 §3.3). Existing rules default to
  /// conservative — no behavior change until a rule is deliberately
  /// tiered through design/code/ethics review.
  final ExperienceDivision minimumDivision;

  /// An alternate minimum that applies only to a male couple (both
  /// partners men), for rules that land in a different lane there
  /// (APP-307, David 2026-06-13): anal play is Open Waters for a gay
  /// male couple but Hedonist Libertine for everyone else — lesbian,
  /// heterosexual, or unknown. Null means [minimumDivision] applies to
  /// all couples.
  final ExperienceDivision? maleCoupleMinimumDivision;

  /// The minimum that applies to a given couple.
  ExperienceDivision minimumFor({required final bool maleCouple}) =>
      (maleCouple ? maleCoupleMinimumDivision : null) ?? minimumDivision;

  /// Whether the "yes" variant can be chosen: it must have a yes variant
  /// AND [effective] must reach the minimum that applies to this couple.
  bool toggleableAt(
    final ExperienceDivision effective, {
    final bool maleCouple = false,
  }) => yesText != null && effective.admits(minimumFor(maleCouple: maleCouple));
}

final List<GroundRulePair> _groundRules = [
  const GroundRulePair(noText: 'Never ever any choking or strangulation'),
  const GroundRulePair(noText: 'No recording photos or videos during sex'),
  const GroundRulePair(
    noText:
        "You agree to confidential audio recordings if you're in a Yellow Light conflict or worse",
  ),

  const GroundRulePair(noText: 'No pressure to continue or go further'),
  const GroundRulePair(noText: 'No penetration without clear consent'),
  const GroundRulePair(
    noText: 'No spanking',
    yesText: 'Soft spanking is sexy',
    minimumDivision: ExperienceDivision.liberal, // Open Waters
  ),
  const GroundRulePair(
    noText: 'No slapping',
    yesText: 'Very very soft slapping is allowed',
    minimumDivision: ExperienceDivision.liberal, // Open Waters
  ),
  const GroundRulePair(noText: 'No biting'),
  const GroundRulePair(noText: 'No hair pulling'),
  const GroundRulePair(
    noText: "Don't mindlessly copy violent or degrading porn scripts or scenes",
  ),
  const GroundRulePair(noText: 'No unprotected sex'),
  const GroundRulePair(
    noText: 'No degrading talk',
    yesText: "Yes, let's do dirty talk",
    minimumDivision: ExperienceDivision.centripetal, // Safe Harbor
  ),
  const GroundRulePair(
    noText:
        "No cumming in anyone's mouth or eyes -- if you cum, cum in a condom or on a towel or the floor",
    yesText: "Yes, let's cum in each other's mouth, we enjoy the taste",
    minimumDivision: ExperienceDivision.liberal, // Open Waters
  ),
  const GroundRulePair(
    noText: 'No anal play or anal sex',
    yesText: "Yes, we're open to butt play",
    // Open Waters for a gay male couple; Hedonist Libertine for lesbian,
    // heterosexual, or unknown couples (David 2026-06-13).
    minimumDivision: ExperienceDivision.libertine,
    maleCoupleMinimumDivision: ExperienceDivision.liberal,
  ),
  const GroundRulePair(noText: 'Absolutely no ghosting after sex'),
];

class _GroundRuleTile extends StatelessWidget {
  const _GroundRuleTile({
    required this.pair,
    required this.showYes,
    this.onToggle,
  });
  final GroundRulePair pair;
  final bool showYes;
  final VoidCallback? onToggle;

  @override
  Widget build(final BuildContext context) {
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
