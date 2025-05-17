import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class STDTalkScreen extends StatelessWidget {
  final String partner1Name;
  final String partner2Name;
  final String partner1TestedAgo;
  final String partner2TestedAgo;
  final String partner1Evidence;
  final String partner2Evidence;
  final String consentMode;
  final bool practiceMode;

  const STDTalkScreen({
    Key? key,
    required this.partner1Name,
    required this.partner2Name,
    required this.partner1TestedAgo,
    required this.partner2TestedAgo,
    required this.partner1Evidence,
    required this.partner2Evidence,
    required this.consentMode,
    required this.practiceMode,
  }) : super(key: key);

  static Route route({
    required String partner1Name,
    required String partner2Name,
    required String partner1TestedAgo,
    required String partner2TestedAgo,
    required String partner1Evidence,
    required String partner2Evidence,
    required String consentMode,
    required bool practiceMode,
  }) {
    return MaterialPageRoute(
      builder:
          (_) => STDTalkScreen(
            partner1Name: partner1Name,
            partner2Name: partner2Name,
            partner1TestedAgo: partner1TestedAgo,
            partner2TestedAgo: partner2TestedAgo,
            partner1Evidence: partner1Evidence,
            partner2Evidence: partner2Evidence,
            consentMode: consentMode,
            practiceMode: practiceMode,
          ),
      settings: const RouteSettings(name: '/stdTalk'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('STD Talk'),
        backgroundColor: Colors.deepOrange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPartnerSection(
              partner1Name,
              partner1TestedAgo,
              partner1Evidence,
              Colors.orange.shade50,
            ),
            const SizedBox(height: 20),
            _buildPartnerSection(
              partner2Name,
              partner2TestedAgo,
              partner2Evidence,
              Colors.green.shade50,
            ),
            const SizedBox(height: 32),
            Card(
              color: Colors.yellow.shade100,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.deepOrange,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Remember: Using condoms is highly recommended always, especially until you both get tested together.',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Suggested Talking Points',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildTalkingPoints(),
            const SizedBox(height: 28),
            Text(
              'How common are STDs in college-aged people?',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: () async {
                const url = 'https://www.cdc.gov/sti-statistics/annual/index.html';
                if (await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                }
              },
              child: Row(
                children: const [
                  Icon(Icons.open_in_new, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'See CDC data on STD prevalence in young adults',
                      style: TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.celebration),
              label: const Text("We've talked it through! 🎉"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepOrange,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                textStyle: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pushNamed(
                  '/groundRules',
                  arguments: {
                    'consentMode': consentMode,
                    'practiceMode': practiceMode,
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartnerSection(
    String name,
    String testedAgo,
    String evidence,
    Color color,
  ) {
    return Card(
      color: color,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 8),
            Text(
              '$name was last tested $testedAgo',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  evidence == 'Verified from Student Health Records'
                      ? Icons.verified_user
                      : Icons.person,
                  color:
                      evidence ==
                              'Verified from Student Health Records'
                          ? Colors.green
                          : Colors.grey,
                ),
                const SizedBox(width: 6),
                Wrap(
                  children: [
                    Text(
                      evidence,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            evidence ==
                                    'Verified from Student Health Records'
                                ? Colors.green
                                : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTalkingPoints() {
    final points = [
      'When were you last tested for STDs? Would you be open to getting tested together?',
      'What types of protection do you usually use?',
      'Do you know your vaccination status for HPV and Hepatitis B?',
      'Have you ever had an STD before? If so, how was it treated?',
      'Are you comfortable sharing your test results or getting tested together before having unprotected sex?',
      'What are your thoughts on using condoms at all times until we both get tested?',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          points
              .map(
                (p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontSize: 18)),
                      Expanded(child: Text(p)),
                    ],
                  ),
                ),
              )
              .toList(),
    );
  }
}
