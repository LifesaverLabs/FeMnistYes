import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:saferyes/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:saferyes/root_bottom_navigation.dart';
import 'package:saferyes/secrets_dev.dart';
import 'package:saferyes/splash_gatekeeper_screen.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';

const _platform = MethodChannel('com.saferyes.healthyconsent/secrets');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Send secrets to iOS native
  if (localSecrets.containsKey('GOOGLE_MAPS_API_KEY')) {
    await _platform.invokeMethod('initGoogleMaps', {
      'GOOGLE_MAPS_API_KEY': localSecrets['GOOGLE_MAPS_API_KEY'],
    });
  }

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

    if (kReleaseMode && dotenv.env.containsKey('GOOGLE_MAPS_API_KEY')) {
      throw Exception("Dotenv should not be used in release mode");
    }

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
