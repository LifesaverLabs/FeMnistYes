import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:healthyconsent/main.dart';
import 'package:healthyconsent/presentation/screens/account/account_home_screen.dart';
import 'package:healthyconsent/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:healthyconsent/presentation/screens/history/history_home_screen.dart';
import 'package:healthyconsent/presentation/screens/practice/practice_home_screen.dart';
import 'package:healthyconsent/presentation/screens/privacy/privacy_home_screen.dart';
import 'package:healthyconsent/presentation/tabs/consent_tab.dart';
import 'package:provider/provider.dart';


class RootBottomNavigation extends StatelessWidget {
  const RootBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final navState = Provider.of<NavigationState>(context);

    return Scaffold(
      body: IndexedStack(
        index: navState.currentIndex,
        children: const [
          AccountHomeScreen(),
          PrivacyHomeScreen(),
          ConsentTab(),
          PracticeHomeScreen(),
          HistoryHomeScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navState.currentIndex,
        onDestinationSelected: navState.setIndex,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.verified_user), label: 'Account'),
          NavigationDestination(icon: Icon(Icons.privacy_tip), label: 'Privacy'),
          NavigationDestination(icon: Icon(Icons.hearing), label: 'Consent'),
          NavigationDestination(icon: Icon(FontAwesomeIcons.stethoscope), label: 'Practice'),
          NavigationDestination(icon: Icon(Icons.book), label: 'History'),
        ],
      ),
    );
  }
}
