import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';

class IntroduceAdamAndEveScreen extends StatefulWidget {
  final String consentMode;
  final bool practiceMode;

  const IntroduceAdamAndEveScreen({
    super.key,
    required this.consentMode,
    required this.practiceMode,
  });

  @override
  State<IntroduceAdamAndEveScreen> createState() => _IntroduceAdamAndEveScreenState();
}

class _IntroduceAdamAndEveScreenState extends State<IntroduceAdamAndEveScreen> 
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    ));

    _slideAnimation = Tween<double>(
      begin: 50.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _proceedToSafewordRefresher() {
    Navigator.of(context).pushNamed(
      '/safewordRefresher',
      arguments: {
        'consentMode': widget.consentMode,
        'practiceMode': widget.practiceMode,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Meet Adam & Eve",
      canGoBack: true,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Expanded(
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Opacity(
                    opacity: _fadeAnimation.value,
                    child: Transform.translate(
                      offset: Offset(0, _slideAnimation.value),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Adam & Eve Icons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildCharacterIcon(
                                  emoji: '👨🏿‍💼',
                                  name: 'Adam',
                                  color: Colors.blue.shade400,
                                ),
                                const SizedBox(width: 40),
                                _buildCharacterIcon(
                                  emoji: '👩🏿‍💼',
                                  name: 'Eve',
                                  color: Colors.pink.shade400,
                                ),
                              ],
                            ),
                            const SizedBox(height: 40),
                            
                            // Introduction Text
                            Text(
                              'Your Consent Referees',
                              style: GoogleFonts.rubik(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            
                            // Description
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.purple.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Adam & Eve are your AI-powered consent referees who will:',
                                    style: GoogleFonts.rubik(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 20),
                                  _buildFeature(
                                    icon: Icons.mic,
                                    text: 'Listen for consent safewords',
                                  ),
                                  const SizedBox(height: 12),
                                  _buildFeature(
                                    icon: Icons.shield,
                                    text: 'Protect everyone\'s innocence',
                                  ),
                                  const SizedBox(height: 12),
                                  _buildFeature(
                                    icon: Icons.privacy_tip,
                                    text: 'Keep your conversations private',
                                  ),
                                  const SizedBox(height: 12),
                                  _buildFeature(
                                    icon: Icons.sports,
                                    text: 'Help referee consent in real-time',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 30),
                            
                            // Practice Mode Indicator
                            if (widget.practiceMode)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.orange,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.school,
                                      color: Colors.orange,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'PRACTICE MODE',
                                      style: GoogleFonts.rubik(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            
            // Continue Button
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: ElevatedButton(
                  onPressed: _proceedToSafewordRefresher,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Continue',
                        style: GoogleFonts.rubik(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacterIcon({
    required String emoji,
    required String name,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: color,
              width: 3,
            ),
          ),
          child: Center(
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 50),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: GoogleFonts.rubik(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildFeature({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: Theme.of(context).primaryColor,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.rubik(
              fontSize: 16,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}