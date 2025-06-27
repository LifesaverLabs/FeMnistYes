// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:steadyyes/presentation/widgets/base_scaffold.dart';
import 'package:steadyyes/presentation/widgets/question_carousel.dart';
import 'package:url_launcher/url_launcher.dart';

class STDTalkScreen extends StatefulWidget {

  const STDTalkScreen({
    required this.partner1Name, required this.partner2Name, required this.partner1TestedAgo, required this.partner2TestedAgo, required this.partner1Evidence, required this.partner2Evidence, required this.consentMode, required this.practiceMode, super.key,
  });
  final String partner1Name;
  final String partner2Name;
  final String partner1TestedAgo;
  final String partner2TestedAgo;
  final String partner1Evidence;
  final String partner2Evidence;
  final String consentMode;
  final bool practiceMode;

  static Route<dynamic> route({
    required final String partner1Name,
    required final String partner2Name,
    required final String partner1TestedAgo,
    required final String partner2TestedAgo,
    required final String partner1Evidence,
    required final String partner2Evidence,
    required final String consentMode,
    required final bool practiceMode,
  }) => MaterialPageRoute(
      builder: (_) => STDTalkScreen(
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

  @override
  State<STDTalkScreen> createState() => _STDTalkScreenState();
}

class _STDTalkScreenState extends State<STDTalkScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => BaseScaffold(
      title: 'STD Talk',
      canGoBack: true,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Before we play, can I just say—\nWhen was your last STD test day?',
                style: GoogleFonts.montserrat(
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
                      widget.partner1Name,
                      widget.partner1TestedAgo,
                      widget.partner1Evidence,
                      Colors.orange.shade100,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildModernPartnerCard(
                      context,
                      widget.partner2Name,
                      widget.partner2TestedAgo,
                      widget.partner2Evidence,
                      Colors.green.shade100,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                'Suggested Questions',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const QuestionCarousel(
                questions: [
                  'How do you know with certainty you are STD free?',
                  'When were you last tested for STDs? Would you be open to getting tested together?',
                  'What types of protection do you usually use?',
                  'Are you comfortable sharing your test results or getting tested together?',
                  "Are you vaccinated for HPV and Hepatitis B? Let's avoid cervical cancer and liver failure.",
                  'What are your thoughts on using condoms at all times until we both get tested?',
                  'Uncomfortable question: Have you ever had an STD before? If so, how was it treated?',
                ],
                cardColor: Color(0xFFFFF3E0),
                textColor: Colors.deepOrange,
              ),
              const SizedBox(height: 28),
              Card(
                color: Colors.yellow.shade100,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.deepOrange,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Remember: Using condoms is practically necessary to avoid STDs and unwanted pregnancy, especially until you both get tested together.',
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
                child: const Center(
                  child: Row(
                    children: [
                      Icon(Icons.open_in_new, color: Colors.blue),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'See CDC data on STD prevalence',
                          style: TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.celebration),
                label: const Text("We've bravely talked through STDs!"),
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
                      'consentMode': widget.consentMode,
                      'practiceMode': widget.practiceMode,
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );

  Widget _buildModernPartnerCard(
    final BuildContext context,
    final String name,
    final String testedAgo,
    final String evidence,
    final Color color,
  ) => Card(
      color: color,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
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
                color: evidence == 'Verified from Medical Records'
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
                    color: evidence == 'Verified from Medical Records'
                        ? Colors.green
                        : Colors.grey,
                    size: 18,
                  ),
                  Text(
                    evidence,
                    style: TextStyle(
                      color: evidence == 'Verified from Medical Records'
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
