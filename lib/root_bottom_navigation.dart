import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:healthyconsent/presentation/consent_home_screen.dart';


class RootBottomNavigation extends StatefulWidget {
  const RootBottomNavigation({super.key});

  @override
  State<RootBottomNavigation> createState() => _RootBottomNavigationState();
}

class _RootBottomNavigationState extends State<RootBottomNavigation> {
  int _currentIndex = 2;

  void navigateTo(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: [
        Placeholder(),
        Placeholder(),
        ConsentHomeScreen(),
        Placeholder(),
        Placeholder()
      ]),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(fontSize: 14, fontWeight: FontWeight.bold);
            }
            return const TextStyle(fontSize: 12);
          })
        ),
        child: NavigationBar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            selectedIndex: _currentIndex,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.verified_user), label: 'Account'),
              NavigationDestination(icon: Icon(Icons.privacy_tip), label: 'Privacy'),
              NavigationDestination(icon: Icon(Icons.hearing), label: 'Consent'),
              NavigationDestination(icon: Icon(FontAwesomeIcons.stethoscope), label: 'Practice'),
              NavigationDestination(icon: Icon(Icons.book), label: 'History'),
            ]),
      ),
    );
  }
}
