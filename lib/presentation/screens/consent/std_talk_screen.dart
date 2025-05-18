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
            Text(
              "Before we play, can I just say—\nWhen was your last STD test day?",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.deepOrange,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildModernPartnerCard(
                    context,
                    partner1Name,
                    partner1TestedAgo,
                    partner1Evidence,
                    Colors.orange.shade100,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildModernPartnerCard(
                    context,
                    partner2Name,
                    partner2TestedAgo,
                    partner2Evidence,
                    Colors.green.shade100,
                  ),
                ),
              ],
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
                const url =
                    'https://www.cdc.gov/sti-statistics/annual/index.html';
                if (await canLaunchUrl(Uri.parse(url))) {
                  await launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  );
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
            const SizedBox(height: 20),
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

  Widget _buildModernPartnerCard(
    BuildContext context,
    String name,
    String testedAgo,
    String evidence,
    Color color,
  ) {
    return Card(
      color: color,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 28,
                  color: Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Last update: Tested $testedAgo',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
              decoration: BoxDecoration(
                color:
                    evidence == 'Verified from Medical Records'
                        ? Colors.green.shade100
                        : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.center,  
                spacing: 5,
                children: [
                  Icon(
                    evidence == 'Verified from Medical Records'
                        ? Icons.verified
                        : Icons.info_outline,
                    color:
                        evidence == 'Verified from Medical Records'
                            ? Colors.green
                            : Colors.grey,
                    size: 18,
                  ),
                  Text(
                    evidence,
                    style: TextStyle(
                      color:
                          evidence == 'Verified from Medical Records'
                              ? Colors.green.shade700
                              : Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    softWrap: true,
                  ),
                ],
              ),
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
