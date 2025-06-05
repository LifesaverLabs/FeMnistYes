import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';

class ConsentHomeScreen extends StatefulWidget {
  final void Function(int index)? navigateToTab;
  final bool initialPracticeMode;

  const ConsentHomeScreen({
    super.key,
    this.navigateToTab,
    this.initialPracticeMode = false,
  });

  @override
  State<ConsentHomeScreen> createState() => _ConsentHomeScreenState();
}

class _ConsentHomeScreenState extends State<ConsentHomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  late bool practiceMode;
  final bool partnerLinked = true;
  final bool healthyConsentEnabled = true;
  final bool completeConsentEnabled = true;
  final bool fastBystanderEnabled = true;

  @override
  void initState() {
    super.initState();
    practiceMode = widget.initialPracticeMode;
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildUserAvatar(String name, String score, Color color) {
    return Column(
      children: [
        AdvancedAvatar(
          name: name,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [color, Color.lerp(color, Colors.white, 0.3)!],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withAlpha((0.3 * 255).round()),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          statusColor: Colors.green,
          size: 70,
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: color.withAlpha((0.2 * 255).round()),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            score,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildLinkPartnerButton() {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.purple.shade300,
              width: 2,
              style: BorderStyle.solid,
            ),
            color: Colors.purple.shade50,
          ),
          child: Icon(
            Icons.person_add_alt_1_rounded,
            size: 32,
            color: Colors.purple.shade400,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Link Partner",
          style: TextStyle(
            color: Colors.purple.shade800,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeHeader() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.purple.shade200, Colors.pink.shade200],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withAlpha((0.15 * 255).round()),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome Back,',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          color: Colors.purple.shade900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Adam!',
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple.shade900,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha((0.3 * 255).round()),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withAlpha((0.5 * 255).round())),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Practice Mode: ',
                        style: GoogleFonts.nunito(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      Switch.adaptive(
                        value: practiceMode,
                        onChanged: (value) {
                          setState(() {
                            practiceMode = value;
                          });
                        },
                        activeColor: Colors.white,
                        activeTrackColor: Colors.purple[800],
                        inactiveThumbColor: Colors.grey[300],
                        inactiveTrackColor: Colors.grey[500],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildUserAvatar("Adam Clayman", "A+", Colors.purple),
                if (partnerLinked)
                  _buildUserAvatar("Eve Ribwoman", "A-", Colors.pink),
                if (!partnerLinked) _buildLinkPartnerButton(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsentOption({
    required String title,
    required String description,
    required String badgeText,
    required Color color,
    required VoidCallback onTap,
    bool isDisabled = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: isDisabled ? Colors.grey.shade100 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        child: InkWell(
          onTap: isDisabled ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    isDisabled ? Colors.grey.shade300 : color.withAlpha((0.2 * 255).round()),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        isDisabled
                            ? Colors.grey.shade300
                            : color.withAlpha((0.1 * 255).round()),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    size: 24,
                    color: isDisabled ? Colors.grey.shade600 : color,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: isDisabled ? Colors.grey.shade600 : null,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isDisabled
                                      ? Colors.grey.shade300
                                      : color.withAlpha((0.2 * 255).round()),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              badgeText,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color:
                                    isDisabled ? Colors.grey.shade700 : color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          color:
                              isDisabled
                                  ? Colors.grey.shade500
                                  : Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: isDisabled ? Colors.grey.shade400 : color,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurfaceColor = theme.colorScheme.onSurface;

    return BaseScaffold(
      title: "Safer Yes!",
      canGoBack: false,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildWelcomeHeader(),
              const SizedBox(height: 24),

              // Consent Options Section
              Text(
                'Start a New Consent Session',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: onSurfaceColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Choose the type of consent experience you\'d like to have',
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 20),

              // Consent Options
              if (healthyConsentEnabled)
                _buildConsentOption(
                  title: 'Healthy',
                  description:
                      'Comprehensive experience with full emotional check-ins and detailed consent verification',
                  badgeText: 'BIRTH CONTROL & MORE',
                  color: Colors.pink,
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      '/healthyConsentA',
                      arguments: {
                        'consentMode': "Healthy Consent",
                        'practiceMode': practiceMode,
                      },
                    );
                  },
                ),

              const SizedBox(height: 12),

              if (completeConsentEnabled)
                _buildConsentOption(
                  title: 'Complete',
                  description: 'Finish Healthy Consent as well at least once together',
                  badgeText: 'RECOMMENDED',
                  color: Colors.lightGreen,
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      '/completeConsentA',
                      arguments: {
                        'partner1Name': 'Adam',
                        'partner2Name': 'Eve',
                        'partner1TestedAgo': '3 months ago',
                        'partner2TestedAgo': '5 days ago',
                        'partner1Evidence': 'Self-reported',
                        'partner2Evidence': 'Verified from Medical Records',
                        'consentMode': "Complete Consent",
                        'practiceMode': practiceMode,
                      },
                    );
                  },
                ),

              const SizedBox(height: 12),

              if (fastBystanderEnabled)
                _buildConsentOption(
                  title: 'Start Safer',
                  description:
                      "Adam & Eve will help referee your consent, privately protecting everyone's innocence. Play with them in practice mode to get to know them.",
                  badgeText: 'FAST START',
                  color: Colors.amber,
                  isDisabled: !partnerLinked,
                  onTap: () {
                    if (partnerLinked) {
                      Navigator.of(context).pushNamed(
                        '/fastBystander',
                        arguments: {
                          'consentMode': "Fast Bystander",
                          'practiceMode': practiceMode,
                        },
                      );
                    }
                  },
                ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
