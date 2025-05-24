import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:saferyes/main.dart';
import 'package:saferyes/presentation/screens/account/account_home_screen.dart';
import 'package:saferyes/presentation/screens/history/history_home_screen.dart';
import 'package:saferyes/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:saferyes/presentation/screens/learnmore/inbox_learn_more_screen.dart';
import 'package:saferyes/presentation/screens/settings/settings_home_screen.dart';
import 'package:saferyes/service/biometric_PIN_authentication.dart';
import 'package:local_auth/local_auth.dart';

class RootBottomNavigation extends StatefulWidget {
  const RootBottomNavigation({super.key});

  @override
  State<RootBottomNavigation> createState() => _RootBottomNavigationState();
}

class _RootBottomNavigationState extends State<RootBottomNavigation> {
  void _handleScroll(ScrollNotification notification) {
    if (notification is UserScrollNotification) {
      // final direction = notification.direction;
      // setState(() {
      //  _isScrollingDown = direction == ScrollDirection.reverse;
      // });
    }
  }

  @override
  Widget build(BuildContext context) {
    final navState = Provider.of<NavigationState>(context);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        _handleScroll(notification);
        return false;
      }, child: Scaffold(
      body: (() {
        switch (navState.currentIndex) {
          case 0:
            return HistoryHerstoryHomeScreen();
/*
          case 1:
            return InboxLearnMoreScreen();
*/
          case 1:
            return const ConsentHomeScreen(initialPracticeMode: false);
          case 2:
            return AccountHomeScreen();
          case 3:
            return SettingsHomeScreen();
          default:
            return Container();
        }
      })(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navState.currentIndex,
        onDestinationSelected: (int idx) async {
          if (idx == 0) {
            // Require biometric AND PIN authentication for HistoryHerstoryHomeScreen
            final localAuth = LocalAuthentication();
            final didBiometric = await localAuth.authenticate(
              localizedReason: 'Unlock with biometrics to view History/Herstory',
              options: const AuthenticationOptions(biometricOnly: true),
            );

            if (mounted) { // Check after await localAuth.authenticate
              if (!didBiometric) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Biometric unlock failed.')),
                );
                return; // Return to prevent further execution in this branch
              }

              // PIN unlock
              final storedPin = await secureStorage.read(key: 'safer_yes_primary_pin');
              if (mounted) { // Check after await secureStorage.read
                final enteredPin = await showPinEntryDialog(context); // context used here
                if (mounted) { // Check after await showPinEntryDialog
                  if (enteredPin == storedPin) {
                    navState.setIndex(idx);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('PIN unlock failed.')),
                    );
                  }
                }
              }
            }
          } else {
            navState.setIndex(idx);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.book),
            label: 'Progress &\nHistory',
            tooltip: "Review your ratings, experiences, and scores",
          ),
/*
          NavigationDestination(
            icon: Icon(FontAwesomeIcons.graduationCap),
            label: 'Inbox &\nLearn More',
            tooltip: "Learn more about healthy consent and how we work",
          ),
*/
          NavigationDestination(
            icon: Icon(Icons.hearing),
            label: 'Consent\nMode',
            tooltip: "Experiment with consent, trust dissent",
          ),
          NavigationDestination(
            icon: Icon(Icons.verified_user),
            label: 'Partner &\nAccount',
            tooltip: "Adjust account settings and partner linkage",
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Settings',
            tooltip: "Adjust account and privacy settings",
          ),
        ],
      ),
//      floatingActionButton: const ConsentScoreFAB(),
//      floatingActionButtonLocation: FloatingActionButtonLocation.miniEndFloat,
      ),
    );
  }
}