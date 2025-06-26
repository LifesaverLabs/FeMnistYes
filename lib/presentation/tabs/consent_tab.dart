// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:steadyyes/presentation/screens/consent/details_screen/consent_details_screen.dart';
import 'package:steadyyes/presentation/screens/consent/healthy_consent/birth_control_screen.dart';
import 'package:steadyyes/presentation/screens/consent/healthy_consent/genetics_screen_screen.dart';
import 'package:steadyyes/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:steadyyes/presentation/screens/consent/healthy_consent/healthy_consent_a_screen_1.dart';
import 'package:steadyyes/presentation/screens/consent/place_picker_screen/place_picker_screen.dart';
import 'package:steadyyes/presentation/screens/consent/introduce_adam_and_eve/introduce_adam_and_eve_screen.dart';
import 'package:steadyyes/presentation/screens/consent/complete_consent/sobriety_check_screen.dart';
import 'package:steadyyes/presentation/screens/consent/complete_consent/complete_consent_rush.dart';
import 'package:steadyyes/presentation/screens/listening/listening_screen/listening_screen_home.dart';

class ConsentTab extends StatefulWidget {
  const ConsentTab({super.key, required this.practiceMode});

  final bool practiceMode;

  @override
  State<ConsentTab> createState() => _ConsentTabState();

  static GlobalKey<NavigatorState> createNavigatorKey() {
    return GlobalKey<NavigatorState>();
  }
}

class _ConsentTabState extends State<ConsentTab> {
  bool get practiceMode => widget.practiceMode;

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: ConsentTab.createNavigatorKey(),
      onGenerateRoute: (settings) {
        final args = settings.arguments as Map<String, dynamic>?;
        final consentMode =
            (args?['consentMode'] ?? 'Fast Bystander') as String;
        final practiceMode = (args?['practiceMode'] ?? false) as bool;
        final silentMode = (args?['silentMode'] ?? false) as bool;

        Widget page = const ConsentHomeScreen(initialPracticeMode: false);

        switch (settings.name) {
          case '/sobrietyCheck':
            page = SobrietyCheckScreen(
              consentMode: consentMode,
              practiceMode: practiceMode,
            );
            break;
          case '/fastBystander':
            page = IntroduceAdamAndEveScreen(
              consentMode: consentMode,
              practiceMode: practiceMode,
            );
            break;
          case '/placePicker':
            page = PlacePickerScreen(
              consentMode: consentMode,
              practiceMode: practiceMode,
            );
            break;
          case '/completeConsentRush':
            page = const CompleteConsentRushScreen();
            break;
          case '/details':
            page = const ConsentDetailsScreen();
            break;
          case '/birthcontrol':
            page = HealthyConsentBirthControlScreen(
              consentMode: consentMode,
              practiceMode: practiceMode,
            );
            break;
          case '/geneticsscreen':
            page = GeneticsScreen(
              consentMode: consentMode,
              practiceMode: practiceMode,
            );
            break;
          case '/healthyconsentA':
            page = HealthyConsentAScreen1(
              consentMode: consentMode,
              practiceMode: practiceMode,
            );
            break;
          case '/practiceMode':
            page = const ConsentHomeScreen(initialPracticeMode: true);
            break;
          case '/listening':
            page = ListeningScreenHome(
              consentMode: consentMode,
              practiceMode: practiceMode,
              silentMode: silentMode,
            );
            break;
          case '/':
          default:
            page = ConsentHomeScreen(initialPracticeMode: practiceMode);
        }

        return MaterialPageRoute(builder: (_) => page);
      },
    );
  }
}
