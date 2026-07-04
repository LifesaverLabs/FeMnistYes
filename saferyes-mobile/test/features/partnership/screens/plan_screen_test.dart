// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/domain/common.dart';
import 'package:saferyes/features/partnership/cubit/partnership_cubit.dart';
import 'package:saferyes/features/partnership/cubit/partnership_state.dart';
import 'package:saferyes/features/partnership/screens/plan_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

/// Boots a [PartnershipCubit] above a [MaterialApp] and opens the Plan screen.
class _Harness {
  _Harness(this.cubit);

  final PartnershipCubit cubit;

  Widget build() => BlocProvider<PartnershipCubit>.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showPlan(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> open(final WidgetTester tester) async {
    await tester.pumpWidget(build());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(final WidgetTester tester, final String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets(
    'primary: title, annual price, cycle pill, billing switch, coverage',
    (final tester) async {
      final h = _Harness(PartnershipCubit());
      await h.open(tester);

      expect(find.text('Safer Yes Plus · Couples'), findsOneWidget);
      expect(find.text('You’re the primary subscriber'), findsOneWidget);
      expect(find.text(r'$18 / year · renews Jul 2027'), findsOneWidget);
      // Cycle pill + billing cadence card both read "Annual Plan".
      expect(find.text('Annual Plan'), findsWidgets);
      expect(find.text('Monthly'), findsOneWidget);
      // Coverage section (primary + paired) shows the partner row.
      expect(find.text('WHO’S COVERED'), findsOneWidget);
      expect(find.text('Partner'), findsOneWidget);
    },
  );

  testWidgets(
    'primary: switching to Monthly updates the cubit and price line',
    (final tester) async {
      final cubit = PartnershipCubit();
      final h = _Harness(cubit);
      await h.open(tester);
      expect(cubit.state.billCycle, BillCycle.annual);

      await h.tap(tester, 'Monthly');
      expect(cubit.state.billCycle, BillCycle.monthly);
      expect(find.text(r'$3 / month · renews Aug 2'), findsOneWidget);
    },
  );

  testWidgets('trial: price line shows the free-trial copy', (
    final tester,
  ) async {
    final cubit = PartnershipCubit(scenario: Scenario.newUser);
    await cubit.startTrialAsPrimary();
    final h = _Harness(cubit);
    await h.open(tester);

    expect(find.text('Free trial — 6 days left'), findsOneWidget);
    expect(find.text(r'Free until Jul 9, then $18 / year'), findsOneWidget);
  });

  testWidgets(
    'secondary: covered copy + Start-my-own button, no billing switch',
    (final tester) async {
      final cubit = PartnershipCubit(scenario: Scenario.covered);
      final h = _Harness(cubit);
      await h.open(tester);

      expect(find.text(r'$0 — your partner covers the couple'), findsOneWidget);
      expect(find.text('Start my own plan instead'), findsOneWidget);
      // Billing cadence switch is primary-only.
      expect(find.text('BILLING'), findsNothing);
      expect(find.text('Monthly'), findsNothing);

      await h.tap(tester, 'Start my own plan instead');
      expect(cubit.state.plan, PlanRole.primary);
    },
  );

  testWidgets(
    'none: no active plan, no billing switch, billing links present',
    (final tester) async {
      final h = _Harness(PartnershipCubit(scenario: Scenario.newUser));
      await h.open(tester);

      expect(find.text('No active plan'), findsOneWidget);
      expect(find.text('Start a plan to use Safer Yes'), findsOneWidget);
      expect(find.text('BILLING'), findsNothing);
      expect(find.text('Billing history'), findsOneWidget);
      expect(find.text('Redeem a partner-app bundle'), findsOneWidget);
    },
  );

  testWidgets(
    'lapsed: after unlinking a covered account, shows the restart CTA',
    (final tester) async {
      final cubit = PartnershipCubit(scenario: Scenario.covered)..unlink();
      expect(cubit.state.plan, PlanRole.lapsed);
      final h = _Harness(cubit);
      await h.open(tester);

      expect(find.text(r'Start my subscription — $18/yr'), findsOneWidget);
      expect(find.text(r'$18 / year, or $3 / month'), findsOneWidget);

      await h.tap(tester, r'Start my subscription — $18/yr');
      expect(cubit.state.plan, PlanRole.primary);
    },
  );

  testWidgets('billing links open the billing-history screen', (
    final tester,
  ) async {
    final h = _Harness(PartnershipCubit());
    await h.open(tester);

    await h.tap(tester, 'Billing history');
    expect(
      find.text('Safer Yes Plus · Couples — one charge covers both partners.'),
      findsOneWidget,
    );
    // Three seeded receipts, all $18.00.
    expect(find.text(r'$18.00'), findsNWidgets(3));
    expect(find.text('Paid'), findsNWidgets(3));
  });

  testWidgets('bundle redemption: entering a code yields the no-match result', (
    final tester,
  ) async {
    final cubit = PartnershipCubit();
    final h = _Harness(cubit);
    await h.open(tester);

    await h.tap(tester, 'Redeem a partner-app bundle');
    expect(find.text('Partner-app bundle'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'abc123');
    await tester.pumpAndSettle();
    expect(cubit.state.bundleCode, 'ABC123'); // uppercased as typed

    await h.tap(tester, 'Redeem');
    expect(cubit.state.bundleTried, isTrue);
    expect(find.textContaining('No partnered apps yet.'), findsOneWidget);
  });
}
