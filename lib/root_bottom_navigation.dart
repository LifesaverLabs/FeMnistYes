import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:saferyes/main.dart';
import 'package:saferyes/presentation/screens/account/account_home_screen.dart';
import 'package:saferyes/presentation/screens/history/history_home_screen.dart';
import 'package:saferyes/presentation/screens/practice/practice_home_screen.dart';
import 'package:saferyes/presentation/screens/privacy/privacy_home_screen.dart';
import 'package:saferyes/presentation/tabs/consent_tab.dart';
import 'package:saferyes/presentation/widgets/consent_grade_fab.dart';
import 'package:saferyes/presentation/widgets/wakeword_tester.dart';

class RootBottomNavigation extends StatefulWidget {
  const RootBottomNavigation({super.key});

  @override
  State<RootBottomNavigation> createState() => _RootBottomNavigationState();
}

class _RootBottomNavigationState extends State<RootBottomNavigation> {
  bool _isScrollingDown = false;

  void _handleScroll(ScrollNotification notification) {
    if (notification is UserScrollNotification) {
      final direction = notification.direction;
      setState(() {
        _isScrollingDown = direction == ScrollDirection.reverse;
      });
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
      body: IndexedStack(
        index: navState.currentIndex,
        children: const [
          AccountHomeScreen(),
          PrivacyHomeScreen(),
          ConsentTab(),
          PracticeHomeScreen(),
          HistoryHerstoryHomeScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navState.currentIndex,
        onDestinationSelected: navState.setIndex,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.verified_user),
            label: 'Account &\nLinkage',
            tooltip: "Adjust account settings and partner linkage",
          ),
          NavigationDestination(
            icon: Icon(Icons.privacy_tip),
            label: 'Privacy',
            tooltip: "Keep your secrets confidential",
          ),
          NavigationDestination(
            icon: Icon(Icons.hearing),
            label: 'Consent\nDissent',
            tooltip: "Experiment with consent, trust dissent",
          ),
          NavigationDestination(
            icon: Icon(FontAwesomeIcons.stethoscope),
            label: 'Practice\nDrills',
            tooltip: "Stop, drop, and roll for bedrooms",
          ),
          NavigationDestination(
            icon: Icon(Icons.book),
            label: 'History &\nHerstory',
            tooltip: "Review your ratings, awards, and grades",
          ),
        ],
      ),
//      floatingActionButton: const ConsentGradeFAB(),
//      floatingActionButtonLocation: FloatingActionButtonLocation.miniEndFloat,
      ),
    );
  }
}