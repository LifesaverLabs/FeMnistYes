import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:healthyconsent/main.dart';
import 'package:healthyconsent/navigation_keys.dart';
import 'package:healthyconsent/presentation/widgets/base_scaffold.dart';
import 'package:healthyconsent/presentation/widgets/consent_home_screen_button.dart';
import 'package:healthyconsent/presentation/widgets/dashed_circle_with_question.dart';
import 'package:provider/provider.dart';

class ConsentHomeScreen extends StatefulWidget {
  final void Function(int index)? navigateToTab;

  const ConsentHomeScreen({super.key, this.navigateToTab});

  @override
  State<ConsentHomeScreen> createState() => _ConsentHomeScreenState();
}

class _ConsentHomeScreenState extends State<ConsentHomeScreen> {
  final bool partnerLinked = true;

  final _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      title: "Safety in Safewords",
      overrideNavigator: consentNavigatorKey.currentState,
      canGoBack: false,
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Trust Dissent",
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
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
                        Text("AA Last"),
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
                          Text("A- Last"),
                        ],
                      ),
                    SizedBox(width: 10),
                    if (!partnerLinked)
                      Center(child: Text("First Time\nUse Together", style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.bold))),
                    if (partnerLinked)
                      Center(child: Text('Ongoing\nRelationship\n😊', style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.bold))),
                  ],
                ),
                SizedBox(height: 10),
                ConsentHomeScreenButton(
                  buttonActionText: "Red Flag!",
                  buttonDescriptionText: "Start emergency protocol",
                  url: "/redflag",
                  buttonColor: Colors.deepOrange,
                  textColor: Colors.white,
                  onPressed: () {
                    setState(() {
                      print("In the set state");
                      _tts.speak("Red Flag!", focus: true);
                    });
                    widget.navigateToTab?.call(2);
                  },
                ),
                SizedBox(height: 10),
                if (!partnerLinked)
                  ConsentHomeScreenButton(
                    buttonActionText: "Link With Partner",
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
                ConsentHomeScreenButton(
                  buttonActionText: "Healthy Consent",
                  buttonDescriptionText: "A top initial score\nO+ 110 potential",
                  url: "/healthyconsentA",
                  buttonColor: Colors.green,
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.of(context).pushNamed('/healthyconsentA');
                  },
                ),
                SizedBox(height: 10),
                ConsentHomeScreenButton(
                  buttonActionText: "Quick Consent",
                  buttonDescriptionText: "B initial score\nA 96 potential",
                  url: "/quickconsentA",
                  buttonColor: Colors.lightGreen.shade500,
                  textColor: Colors.white,
                  onPressed: () {
                    Navigator.of(context).pushNamed('/quickconsentA');
                  },
                ),
                SizedBox(height: 10),
                ConsentHomeScreenButton(
                  buttonActionText: "Blitz Start",
                  buttonDescriptionText: "B initial score\nA- 92 potential",
                  url: "/blitzstart",
                  buttonColor: partnerLinked ? Colors.lightGreen.shade100 : Colors.yellow,
                  textColor: partnerLinked ? Colors.black : Colors.deepOrange,
                  onPressed: () {
                    Navigator.of(context).pushNamed('/quickconsentA');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
