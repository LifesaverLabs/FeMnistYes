import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:saferyes/main.dart';
import 'package:saferyes/navigation_keys.dart';
import 'package:saferyes/presentation/widgets/base_scaffold.dart';
import 'package:saferyes/presentation/widgets/consent_home_screen_button.dart';
import 'package:saferyes/presentation/widgets/dashed_circle_with_question.dart';
import 'package:provider/provider.dart';
import 'package:saferyes/presentation/widgets/stop_sign_button.dart';
import 'package:saferyes/presentation/widgets/wakeword_tester.dart';

class ConsentHomeScreen extends StatefulWidget {
  final void Function(int index)? navigateToTab;

  const ConsentHomeScreen({super.key, this.navigateToTab});

  @override
  State<ConsentHomeScreen> createState() => _ConsentHomeScreenState();
}

class _ConsentHomeScreenState extends State<ConsentHomeScreen> {
  final bool partnerLinked = true;
  final bool healthyConsentEnabled = true;
  final bool quickConsentEnabled = true;
  final bool activeBystanderEnabled = true;

  final _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Safer Yes!!",
      overrideNavigator: consentNavigatorKey.currentState,
      canGoBack: false,
      body: SafeArea(
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          Text("A+", style: TextStyle(color: Colors.black, fontSize: 18)),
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
                            Text("A-", style: TextStyle(color: Colors.black, fontSize: 18)),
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
                        Navigator.of(context).pushReplacementNamed('/emergency');
                      },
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
                          "A+ top initial score\n110% calm potential",
                      url: "/healthyconsentA",
                      buttonColor: Colors.green,
                      textColor: Colors.white,
                      onPressed: () {
                        Navigator.of(context).pushNamed('/healthyconsentA');
                      },
                    ),
                  if (healthyConsentEnabled) SizedBox(height: 10),
                  if (quickConsentEnabled)
                    ConsentHomeScreenButton(
                      buttonActionText: "Quick Consent",
                      buttonDescriptionText: "A top initial score\n99% potential",
                      url: "/quickconsentA",
                      buttonColor: Colors.lightGreen.shade500,
                      textColor: Colors.white,
                      onPressed: () {
                        Navigator.of(context).pushNamed('/quickconsentA');
                      },
                    ),
                  if (quickConsentEnabled) SizedBox(height: 10),
                  if (activeBystanderEnabled)
                    ConsentHomeScreenButton(
                      buttonActionText: "Active Bystander",
                      buttonDescriptionText: "A- initial score\n97% potential",
                      url: "/activebystander",
                      buttonColor:
                          partnerLinked
                              ? Colors.lightGreen.shade100
                              : Colors.yellow,
                      textColor: partnerLinked ? Colors.black : Colors.deepOrange,
                      onPressed: () {
                        Navigator.of(context).pushNamed('/activebystander');
                      },
                    )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
