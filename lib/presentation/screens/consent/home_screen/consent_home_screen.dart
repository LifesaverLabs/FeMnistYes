import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:saferyes/main.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/presentation/widgets/consent_home_screen_button.dart';
import 'package:saferyes/presentation/widgets/dashed_circle_with_question.dart';
import 'package:provider/provider.dart';
import 'package:saferyes/presentation/widgets/stop_sign_button.dart';
import 'package:saferyes/presentation/widgets/wakeword_tester.dart';

class ConsentHomeScreen extends StatefulWidget {
  final void Function(int index)? navigateToTab;

  const ConsentHomeScreen({
    super.key,
    this.navigateToTab,
    required this.practiceMode,
  });

  final bool practiceMode;

  @override
  State<ConsentHomeScreen> createState() => _ConsentHomeScreenState();
}

class _ConsentHomeScreenState extends State<ConsentHomeScreen> {
  final _tts = FlutterTts();

  bool get practiceMode => widget.practiceMode;

  final bool partnerLinked = true;
  late bool healthyConsentEnabled;
  final bool quickConsentEnabled = true;
  final bool instantBystanderEnabled = true;

  @override
  void initState() {
    super.initState();
    healthyConsentEnabled = practiceMode;
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Safer Yes!",
      canGoBack: false,
      body: SafeArea(
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              AdvancedAvatar(
                                name: "Adam Clayman",
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color.fromRGBO(0, 180, 0, 1),
                                ),
                                statusColor: Colors.red,
                                size: 70,
                              ),
                              Text(
                                "A+",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 10),
                          if (!partnerLinked)
                            Column(
                              children: [
                                DashedCircleWithQuestion(radius: 35),
                                Text("Link Partner"),
                              ],
                            ),
                          if (partnerLinked)
                            Column(
                              children: [
                                AdvancedAvatar(
                                  name: "Eve Ribwoman",
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Color.fromRGBO(0, 240, 0, 1),
                                  ),
                                  statusColor: Colors.red,
                                  size: 70,
                                ),
                                Text(
                                  "A-",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          SizedBox(width: 10),
                          if (!partnerLinked)
                            Center(
                              child: Text(
                                "First Time\nUse Together",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (partnerLinked)
                            Center(
                              child: Text(
                                'Ongoing\nRelationship\n😊',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),

                      SizedBox(height: 10),
                      if (!widget.practiceMode)
                        Center(
                          child: StopSignButton(
                            actionText: "Code Red!",
                            descriptionText: "Call 911",
                            onPressed: () async {
                              await _tts.awaitSpeakCompletion(true);
                              await _tts.setLanguage(
                                "en-US",
                              ); // Optional but safer on iOS
                              await _tts.setSpeechRate(0.5); // Optional
                              await _tts.speak("Code Red!");
                              Navigator.of(
                                context,
                              ).pushReplacementNamed('/emergency');
                            },
                          ),
                        ),
                      if (widget.practiceMode)
                        Center(
                          child: Text(
                            "Practice Mode",
                            style: TextStyle(
                              color: Colors.deepOrange,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      SizedBox(height: 10),
                      if (!partnerLinked)
                        ConsentHomeScreenButton(
                          buttonActionText: "Link Partner",
                          buttonDescriptionText: "Account hook up",
                          url: "/linkpartner",
                          buttonColor: Colors.blue,
                          textColor: Colors.white,
                          onPressed: () {
                            Provider.of<NavigationState>(
                              context,
                              listen: false,
                            ).setIndex(1);
                          },
                        ),
                      if (!partnerLinked) SizedBox(height: 10),
                      if (healthyConsentEnabled)
                        ConsentHomeScreenButton(
                          buttonActionText: "Healthy Consent",
                          buttonDescriptionText:
                              "A+ top initial score\n110% potential",
                          url: "/healthyconsentA",
                          buttonColor: Colors.green,
                          textColor: Colors.white,
                          badgeText: "Best",
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              '/healthyConsentA',
                              arguments: {
                                'consentMode': "Healthy Consent",
                                'practiceMode': practiceMode,
                              },
                            );
                          },
                        ),
                      if (healthyConsentEnabled) SizedBox(height: 10),
                      if (quickConsentEnabled)
                        ConsentHomeScreenButton(
                          buttonActionText: "Quick Consent",
                          buttonDescriptionText:
                              "A top initial score\n99% potential",
                          url: "/quickconsentA",
                          buttonColor: Colors.lightGreen.shade500,
                          textColor: Colors.white,
                          badgeText: "Better",
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              '/quickConsentA',
                              arguments: {
                                'consentMode': "Quick Consent",
                                'practiceMode': practiceMode,
                              },
                            );
                          },
                        ),
                      if (quickConsentEnabled) SizedBox(height: 10),
                    ],
                  ),
                  if (instantBystanderEnabled)
                    ConsentHomeScreenButton(
                      buttonActionText: "Active Bystander",
                      buttonDescriptionText: "A- initial score\n97% potential",
                      url: "/instantBystander",
                      buttonColor:
                          partnerLinked
                              ? Colors.lightGreen.shade100
                              : Colors.yellow,
                      textColor:
                          partnerLinked ? Colors.black : Colors.deepOrange,
                      badgeText: "Basic, Fast",
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          '/instantBystander',
                          arguments: {
                            'consentMode': "Instant Bystander",
                            'practiceMode': practiceMode,
                          },
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
