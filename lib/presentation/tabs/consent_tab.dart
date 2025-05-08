import 'package:flutter/material.dart';
import 'package:saferyes/navigation_keys.dart';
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

class ConsentTab extends StatelessWidget {
  const ConsentTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: consentNavigatorKey,
      onGenerateRoute: (settings) {
        Widget page;

        switch (settings.name) {
          case '/quickconsentA':
            page = const QuickConsentAScreen1();
            break;
          case '/blitzstart':
            page = const BlitzStartScreen();
            break;
          case '/activebystander':
            page = const PlacePickerScreen();
            break;
          case '/quickconsentrush':
            page = const QuickConsentRushScreen();
            break;
          case '/details':
            page = const ConsentDetailsScreen();
            break;
          case '/birthcontrol':
            page = const HealthyConsentBirthControlScreen();
            break;
          case '/geneticsscreen':
            page = const GeneticsScreen();
            break;
          case '/healthyconsentA':
            page = HealthyConsentAScreen1();
            break;
          case '/placepicker':
            page = const PlacePickerScreen();
            break;
          case '/listening':
            page = const ListeningScreenHome();
            break;
          case '/emergency':
            page = const EmergencyHomeScreen();
            break;
          case '/':
          default:
            page = const ConsentHomeScreen();
        }

        return MaterialPageRoute(builder: (_) => page);
      },
    );
  }
}
