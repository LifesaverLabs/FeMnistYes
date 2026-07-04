// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/sti/cubit/sti_cubit.dart';
import 'package:saferyes/features/sti/screens/sti_appointment_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  _Harness() : cubit = StiCubit();

  final StiCubit cubit;

  Widget build() => BlocProvider.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showStiAppointment(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> tap(final WidgetTester tester, final String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('entry → form → booked, then tell partner', (final tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');

    // State A — entry card.
    expect(find.text("I've made an appointment"), findsOneWidget);
    await h.tap(tester, "I've made an appointment");

    // State B — form. Save is a no-op until both fields are filled.
    expect(find.text('Log your appointment'), findsOneWidget);
    await h.tap(tester, 'Save appointment');
    expect(h.cubit.state.appointmentBooked, isFalse);

    // Fill clinic + pick a date, then save.
    await tester.enterText(find.byType(TextField), 'City Health Clinic');
    await h.tap(tester, 'Choose a date');
    await h.tap(tester, 'OK'); // confirm the date picker on today's date
    await h.tap(tester, 'Save appointment');

    // State C — booked confirmation.
    expect(h.cubit.state.appointmentBooked, isTrue);
    expect(find.text('Appointment booked'), findsOneWidget);
    expect(find.textContaining('City Health Clinic'), findsOneWidget);

    // Not yet told → the tell-partner CTA is shown.
    expect(
      find.text("Let your partner know I've booked a test"),
      findsOneWidget,
    );
    await h.tap(tester, "Let your partner know I've booked a test");
    expect(h.cubit.state.appointmentTold, isTrue);
    expect(
      find.text("Your partner's been told a test is on the way"),
      findsOneWidget,
    );
  });

  testWidgets('cancel returns to the entry card', (final tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    await h.tap(tester, "I've made an appointment");
    expect(find.text('Log your appointment'), findsOneWidget);

    await h.tap(tester, 'Cancel');
    expect(h.cubit.state.appointmentEditing, isFalse);
    expect(find.text("I've made an appointment"), findsOneWidget);
  });

  testWidgets('change or cancel clears a booking', (final tester) async {
    final h = _Harness();
    await tester.pumpWidget(h.build());
    await h.tap(tester, 'open');
    await h.tap(tester, "I've made an appointment");
    await tester.enterText(find.byType(TextField), 'City Health Clinic');
    await h.tap(tester, 'Choose a date');
    await h.tap(tester, 'OK');
    await h.tap(tester, 'Save appointment');
    expect(h.cubit.state.appointmentBooked, isTrue);

    await h.tap(tester, 'Change or cancel');
    expect(h.cubit.state.appointment, isNull);
    expect(find.text("I've made an appointment"), findsOneWidget);
  });
}
