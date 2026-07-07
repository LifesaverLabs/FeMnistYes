// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/screens/profile_delete_account_screen.dart';
import 'package:saferyes/features/security/cubit/biometric_gate_cubit.dart';
import 'package:saferyes/l10n/app_localizations.dart';

Widget _host(
  final ProfileCubit profile,
  final BiometricGateCubit gate,
  final Widget child,
) => MultiBlocProvider(
  providers: <BlocProvider<dynamic>>[
    BlocProvider<ProfileCubit>.value(value: profile),
    BlocProvider<BiometricGateCubit>.value(value: gate),
  ],
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

void main() {
  group('delete account screen', () {
    testWidgets('two-step arm, then confirm routes through the biometric gate '
        'without deleting directly', (final WidgetTester tester) async {
      tester.view.physicalSize = const Size(1000, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ProfileCubit profile = ProfileCubit()..openDelete();
      final BiometricGateCubit gate = BiometricGateCubit();
      addTearDown(gate.close);
      await tester.pumpWidget(
        _host(profile, gate, const ProfileDeleteAccountScreen()),
      );

      // Step 1: the confirm button is not shown until armed.
      expect(find.text('Delete your account?'), findsOneWidget);
      expect(find.text('I understand — continue'), findsOneWidget);
      expect(find.text('Yes, permanently delete everything'), findsNothing);

      await tester.tap(find.text('I understand — continue'));
      await tester.pump();
      expect(profile.state.deleteArmed, isTrue);
      expect(find.text('Yes, permanently delete everything'), findsOneWidget);

      // Confirm arms the biometric gate; the account is NOT yet deleted.
      await tester.tap(find.text('Yes, permanently delete everything'));
      await tester.pump();
      expect(gate.state.isOpen, isTrue);
      expect(profile.state.deleteDone, isFalse);
    });

    testWidgets('confirmDelete surfaces the deleted end-state', (
      final WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ProfileCubit profile = ProfileCubit()
        ..openDelete()
        ..armDelete();
      await profile.confirmDelete();
      final BiometricGateCubit gate = BiometricGateCubit();
      addTearDown(gate.close);
      await tester.pumpWidget(
        _host(profile, gate, const ProfileDeleteAccountScreen()),
      );

      expect(find.text('Your account is deleted'), findsOneWidget);
      expect(
        find.textContaining('Everything on this phone is gone'),
        findsOneWidget,
      );
    });
  });
}
