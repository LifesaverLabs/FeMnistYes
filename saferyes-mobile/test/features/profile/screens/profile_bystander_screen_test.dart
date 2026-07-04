// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/profile/cubit/profile_cubit.dart';
import 'package:saferyes/features/profile/screens/profile_bystander_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

Widget _host(final ProfileCubit cubit, final Widget child) =>
    BlocProvider<ProfileCubit>.value(
      value: cubit,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );

void main() {
  group('bystander button screen', () {
    testWidgets('scan → found → connect reaches the connected state', (
      final WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ProfileCubit cubit = ProfileCubit()..bystanderOpen();
      await tester.pumpWidget(_host(cubit, const ProfileBystanderScreen()));

      expect(find.text('Bystander button'), findsOneWidget);

      await tester.tap(find.text('Scan for buttons'));
      await tester.pump();
      expect(find.text('Found one'), findsOneWidget);

      await tester.tap(find.text('Simulate press — connect'));
      await tester.pump();
      expect(find.text('Button connected'), findsOneWidget);
      expect(cubit.state.bystanderPaired, isTrue);
    });

    testWidgets('order sub-flow pays and reaches the on-its-way state', (
      final WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 3000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final ProfileCubit cubit = ProfileCubit()..bystanderOpen();
      await tester.pumpWidget(_host(cubit, const ProfileBystanderScreen()));

      await tester.tap(find.textContaining('Order a button'));
      await tester.pump();
      expect(find.text('Order a button'), findsOneWidget);

      await tester.tap(find.textContaining('Pay'));
      await tester.pump();
      expect(find.text('On its way'), findsOneWidget);
      expect(cubit.state.bystanderOrdered, isTrue);
    });
  });
}
