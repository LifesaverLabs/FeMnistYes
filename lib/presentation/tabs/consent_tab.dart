import 'package:flutter/material.dart';
import 'package:saferyes/presentation/screens/consent/blitz_start/blitz_start_screen.dart';
import 'package:saferyes/presentation/screens/consent/details_screen/consent_details_screen.dart';
import 'package:saferyes/presentation/screens/consent/healthy_consent/birth_control_screen.dart';
import 'package:saferyes/presentation/screens/consent/healthy_consent/genetics_screen_screen.dart';
import 'package:saferyes/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:saferyes/presentation/screens/consent/healthy_consent/healthy_consent_a_screen_1.dart';
import 'package:saferyes/presentation/screens/consent/place_picker_screen/place_picker_screen.dart';
import 'package:saferyes/presentation/screens/consent/quick_consent/quick_consent_a_screen_1.dart';
import 'package:saferyes/presentation/screens/consent/quick_consent/quick_consent_rush.dart';
import 'package:saferyes/presentation/screens/emergency/emergency_home_screen.dart';
import 'package:saferyes/presentation/screens/listening/listening_screen/listening_screen_home.dart';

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
        final consentMode = args?['consentMode'] ?? "Blitz Bystander";
        final practiceMode = args?['practiceMode'] ?? false;

        Widget page = const ConsentHomeScreen(practiceMode: false);

        switch (settings.name) {
          case '/quickconsentA':
            page = QuickConsentAScreen1(consentMode: consentMode, practiceMode: practiceMode);
            break;
          case '/blitzstart':
            page = BlitzStartScreen(consentMode: consentMode, practiceMode: practiceMode);
            break;
          case '/activebystander':
            page = PlacePickerScreen(consentMode: consentMode, practiceMode: practiceMode);
            break;
          case '/quickconsentrush':
            page = const QuickConsentRushScreen();
            break;
          case '/details':
            page = const ConsentDetailsScreen();
            break;
          case '/birthcontrol':
            page = HealthyConsentBirthControlScreen(consentMode: consentMode, practiceMode: practiceMode);
            break;
          case '/geneticsscreen':
            page = GeneticsScreen(consentMode: consentMode, practiceMode: practiceMode);
            break;
          case '/healthyconsentA':
            page = HealthyConsentAScreen1(consentMode: consentMode, practiceMode: practiceMode);
            break;
          case '/placepicker':
            page = PlacePickerScreen(consentMode: consentMode, practiceMode: practiceMode);
            break;
          case '/practiceMode':
            page = ConsentHomeScreen(practiceMode: true);
            break;
          case '/listening':
            page = ListeningScreenHome(consentMode: consentMode, practiceMode: practiceMode);
            break;
          case '/emergency':
            page = EmergencyHomeScreen(consentMode: consentMode, practiceMode: practiceMode);
            break;
          case '/':
          default:
            page = ConsentHomeScreen(practiceMode: practiceMode);
        }

        return MaterialPageRoute(builder: (_) => page);
      },
    );
  }
}
