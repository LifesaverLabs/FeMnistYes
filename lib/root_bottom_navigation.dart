// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:steadyyes/main.dart';
import 'package:steadyyes/presentation/screens/account/account_home_screen.dart';
import 'package:steadyyes/presentation/screens/history/consent_history_screen.dart';
import 'package:steadyyes/presentation/screens/history/history_home_screen.dart';
import 'package:steadyyes/presentation/screens/consent/home_screen/consent_home_screen.dart';
import 'package:steadyyes/presentation/screens/settings/settings_home_screen.dart';
import 'package:steadyyes/service/biometric_pin_authentication.dart';
import 'package:steadyyes/service/wakeword_manager.dart';
import 'package:steadyyes/cubit/consent_history/consent_history_cubit.dart';
import 'package:steadyyes/cubit/retention_management/retention_management_cubit.dart';
import 'package:steadyyes/database/drift_database.dart';
import 'package:local_auth/local_auth.dart';

class RootBottomNavigation extends StatefulWidget {
  const RootBottomNavigation({super.key});

  @override
  State<RootBottomNavigation> createState() => _RootBottomNavigationState();
}

class _RootBottomNavigationState extends State<RootBottomNavigation> {
  bool _wakeWordInitialized = false;

  @override
  void initState() {
    super.initState();
    _ensureWakeWordManager();
  }

  Future<void> _ensureWakeWordManager() async {
    if (!_wakeWordInitialized) {
      try {
        debugPrint(
          '[DEBUG] Force re-initializing WakeWordManager after onboarding...',
        );
        final wakeWordManager = WakeWordManager();

        // Force dispose first to reset the singleton state
        wakeWordManager.dispose();

        // Small delay to ensure cleanup is complete
        await Future.delayed(const Duration(milliseconds: 500));

        // Now initialize fresh
        await wakeWordManager.initialize([], enableSpeakerIdentification: true);
        _wakeWordInitialized = true;
        debugPrint('[DEBUG] WakeWordManager force re-initialized successfully');
      } catch (e) {
        debugPrint('[ERROR] Failed to force re-initialize WakeWordManager: $e');
      }
    }
  }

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
      },
      child: Scaffold(
        body: (() {
          switch (navState.currentIndex) {
            case 0:
              return FutureBuilder<SteadyYesDatabase>(
                future: SteadyYesDatabase.instance,
                builder: (context, dbSnapshot) {
                  if (!dbSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return FutureBuilder<String?>(
                    future: dbSnapshot.data!.getCurrentUserId(),
                    builder: (context, userSnapshot) {
                      if (!userSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final userId = userSnapshot.data;
                      if (userId == null) {
                        return const Center(
                          child: Text(
                            'No user found. Please create a profile first.',
                          ),
                        );
                      }

                      return MultiBlocProvider(
                        providers: [
                          BlocProvider<ConsentHistoryCubit>(
                            create: (context) =>
                                ConsentHistoryCubit(database: dbSnapshot.data!),
                          ),
                          BlocProvider<RetentionManagementCubit>(
                            create: (context) => RetentionManagementCubit(
                              database: dbSnapshot.data!,
                            ),
                          ),
                        ],
                        child: ConsentHistoryScreen(userId: userId),
                      );
                    },
                  );
                },
              );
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
              final messenger = ScaffoldMessenger.of(context);

              final didBiometric = await localAuth.authenticate(
                localizedReason:
                    'Unlock with biometrics to view History/Herstory',
                options: const AuthenticationOptions(biometricOnly: true),
              );

              if (!mounted) return;

              if (!didBiometric) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Biometric unlock failed.')),
                );
                return;
              }

              // PIN unlock
              final storedPin = await secureStorage.read(
                key: 'steady_yes_primary_pin',
              );
              if (!mounted) return;

              // Show PIN dialog inline to avoid passing context to external async function
              if (!context.mounted) return;
              final enteredPin = await showDialog<String>(
                context: context,
                builder: (dialogContext) {
                  String? pin;
                  return AlertDialog(
                    title: const Text('Enter your PIN'),
                    content: TextField(
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      onChanged: (value) => pin = value,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(pin),
                        child: const Text('Enter'),
                      ),
                    ],
                  );
                },
              );

              if (!mounted) return;

              if (enteredPin == storedPin) {
                navState.setIndex(idx);
              } else {
                messenger.showSnackBar(
                  const SnackBar(content: Text('PIN unlock failed.')),
                );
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
