import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_wake_word/flutter_wake_word.dart';
import 'package:flutter_wake_word/instance_config.dart';
import 'package:flutter_wake_word/use_model.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saferyes/firebase_options.dart';
import 'package:saferyes/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:saferyes/root_bottom_navigation.dart';
import 'package:saferyes/secrets_dev.dart';
import 'package:saferyes/service/wakeword_manager.dart';
import 'package:saferyes/splash_gatekeeper_screen.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';

const _platform = MethodChannel('com.saferyes.healthyconsent/secrets');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
//  debugPaintSizeEnabled = true;

  // Prime BLE adapter state
  FlutterBluePlus.adapterState.listen((state) {
    debugPrint("🔧 Adapter state: $state");
  });

  // Send secrets to iOS native
  if (localSecrets.containsKey('GOOGLE_MAPS_API_KEY') && Platform.isIOS) {
    await _platform.invokeMethod('initGoogleMaps', {
      'GOOGLE_MAPS_API_KEY': localSecrets['GOOGLE_MAPS_API_KEY'],
    });
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize WakeWordManager
  final wakeWordManager = WakeWordManager();
  await wakeWordManager.requestAudioPermissions();
  await wakeWordManager.initialize(instanceConfigs);

  runApp(
    MultiProvider(
      providers: [
        Provider<Client>(
          create: (_) => Client(),
          dispose: (_, client) => client.close(),
        ),
        ChangeNotifierProvider(create: (_) => NavigationState()),
        ChangeNotifierProvider(create: (_) => ConsentProgressProvider()),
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

class ConsentProgressProvider extends ChangeNotifier {
  int _currentScore = 92;
  int get currentScore => _currentScore;

  void updateScore(int newScore) {
    _currentScore = newScore.clamp(0, 110);
    notifyListeners();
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
