// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:safeword/presentation/theme/app_colors.dart';
import 'package:safeword/presentation/widgets/base_scaffold.dart';
import 'package:safeword/presentation/widgets/consent_flow_progress.dart';

class GeneticsScreen extends StatefulWidget {
  const GeneticsScreen({
    required this.consentMode,
    required this.practiceMode,
    super.key,
  });

  final String consentMode;
  final bool practiceMode;

  @override
  State<GeneticsScreen> createState() => _GeneticsScreenState();
}

class _GeneticsScreenState extends State<GeneticsScreen> {
  late String consentMode;
  late bool practiceMode;

  String? _selection;
  bool _checkInConsent = false;

  int getConsentScore(final String? value) {
    switch (value) {
      case 'shared':
        return 3;
      case 'will_share':
        return 1;
      case 'wont_share':
        return -2;
      default:
        return 0;
    }
  }

  @override
  void initState() {
    consentMode = widget.consentMode;
    practiceMode = widget.practiceMode;
    super.initState();
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
    title: 'Genetics Screen',
    canGoBack: true,
    body: Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConsentFlowProgress(
              consentMode: consentMode,
              step: ConsentFlowStep.genetics,
            ),
            Center(
              child: Image.asset(
                'assets/images/genetics_share.webp',
                height: 180,
                fit: BoxFit.contain,
                errorBuilder: (_, final _, final _) =>
                    const Icon(Icons.science, size: 80),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Have you and your partner shared or do you want to share genetic test results to help avoid rare but serious recessive issues in children?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            RadioGroup<String>(
              groupValue: _selection,
              onChanged: (final val) => setState(() => _selection = val),
              child: Column(
                children: [
                  RadioListTile<String>(
                    title: const Text("Yes, we've shared our results"),
                    value: 'shared',
                    activeColor: AppColors.go.shade800,
                  ),
                  if (_selection == 'shared')
                    const ListTile(
                      title: Text('Awesome!'),
                      subtitle: Text(
                        '+3 calm',
                        style: TextStyle(color: AppColors.go),
                      ),
                    ),
                  RadioListTile<String>(
                    title: const Text(
                      'We will get tested and share our results',
                    ),
                    value: 'will_share',
                    activeColor: AppColors.go.shade400,
                  ),
                  if (_selection == 'will_share')
                    CheckboxListTile(
                      title: const Text(
                        'Great! Can we check in with you in a week about '
                        'your progress?',
                      ),
                      value: _checkInConsent,
                      onChanged: (final val) =>
                          setState(() => _checkInConsent = val ?? false),
                      subtitle: const Text(
                        '+1 calm',
                        style: TextStyle(color: AppColors.go),
                      ),
                    ),
                  const RadioListTile<String>(
                    title: Text("No, we won't get tested or share"),
                    value: 'wont_share',
                    activeColor: AppColors.caution,
                  ),
                  if (_selection == 'wont_share')
                    const ListTile(
                      title: Text(
                        'We hope you change your mind and decide to get '
                        'tested and share privately with each other in the '
                        'future.',
                      ),
                      subtitle: Text(
                        '-2 calm',
                        style: TextStyle(color: AppColors.stop),
                      ),
                      isThreeLine: true,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _selection != null
                  ? () {
                      getConsentScore(_selection);
                      // Handle score as needed...
                      Navigator.of(context).pushNamed(
                        '/sobrietyCheck',
                        arguments: {
                          'consentMode': consentMode,
                          'practiceMode': practiceMode,
                        },
                      );
                    }
                  : null,
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    ),
  );
}
