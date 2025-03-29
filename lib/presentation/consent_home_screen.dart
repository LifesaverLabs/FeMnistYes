import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:healthyconsent/presentation/widgets/consent_home_screen_button.dart';

class ConsentHomeScreen extends StatefulWidget {
  final void Function(int index)? navigateToTab;

  const ConsentHomeScreen({super.key, this.navigateToTab});

  @override
  State<ConsentHomeScreen> createState() => _ConsentHomeScreenState();
}

class _ConsentHomeScreenState extends State<ConsentHomeScreen> {
  final bool partnerLinked = false;

  final _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Safety in Safewords"),
      ),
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
                      Column(children: [Icon(Icons.question_mark_outlined)]),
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
                  ],
                ),
                SizedBox(height: 10),
                ConsentHomeScreenButton(
                  buttonActionText: "Mayday Mayday!",
                  buttonDescriptionText: "Start emergency protocol",
                  url: "/maydaymayday",
                  buttonColor: Colors.deepOrange,
                  onPressed: () {
                    setState(() { 
                      print("In the set state");
                      _tts.speak("Mayday Mayday!", focus: true);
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
                    onPressed: () {
                      Navigator.of(context).popAndPushNamed("/consenthome");
                    },
                  ),
                if (!partnerLinked) SizedBox(height: 10),
                ConsentHomeScreenButton(
                  buttonActionText: "Healthy Consent",
                  buttonDescriptionText: "A top initial score\nA+ potential",
                  url: "/healthyconsent",
                  buttonColor: Colors.green,
                  onPressed: () {
                    Navigator.of(context).popAndPushNamed("/consenthome");
                  },
                ),
                SizedBox(height: 10),
                ConsentHomeScreenButton(
                  buttonActionText: "Quick Consent",
                  buttonDescriptionText: "B initial score\nA potential",
                  url: "/quickconsent",
                  buttonColor: Colors.lightGreen,
                  onPressed: () {
                    Navigator.of(context).popAndPushNamed("/consenthome");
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
