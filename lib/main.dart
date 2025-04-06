import 'package:flutter/material.dart';
import 'package:healthyconsent/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:healthyconsent/root_bottom_navigation.dart';
import 'package:healthyconsent/splash_gatekeeper_screen.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        Provider<Client>(
          create: (_) => Client(),
          dispose: (_, client) => client.close(),
        ),
        ChangeNotifierProvider(create: (_) => NavigationState()),
      ],
      child: const MyApp(),
    ),
  );
}

class NavigationState with ChangeNotifier {
  int _currentIndex = 2;
  int get currentIndex => _currentIndex;

  void setIndex(int index) {
    if (_currentIndex != index) {
      _currentIndex = index;
      notifyListeners();
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Safer Yes!!',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const SplashGatekeeperScreen(),
      routes: <String, WidgetBuilder>{
        '/root': (BuildContext context) => const RootBottomNavigation(),
        '/consenthome': (BuildContext context) => ConsentHomeScreen(),
      },
    );
  }
}
