import 'package:flutter/material.dart';
import 'package:healthyconsent/navigation_keys.dart';
import 'package:healthyconsent/presentation/screens/consent/details_screen/consent_details_screen.dart';
import 'package:healthyconsent/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:healthyconsent/presentation/screens/consent/healthy_consent/healthy_consent_a_screen_1.dart';
import 'package:healthyconsent/presentation/screens/consent/place_picker_screen/place_picker_screen.dart';
import 'package:healthyconsent/presentation/screens/consent/quick_consent/quick_consent_a_screen_1.dart';
import 'package:healthyconsent/presentation/screens/consent/quick_consent/quick_consent_rush.dart';
import 'package:healthyconsent/presentation/screens/listening/listening_screen/listening_screen_home.dart';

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
          case '/quickconsentrush':
            page = const QuickConsentRushScreen();
            break;
          case '/details':
            page = const ConsentDetailsScreen();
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
          case '/':
          default:
            page = const ConsentHomeScreen();
        }

        return MaterialPageRoute(builder: (_) => page);
      },
    );
  }
}
