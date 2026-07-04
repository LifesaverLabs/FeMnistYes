// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';

import 'package:saferyes/core/util/clock.dart';
import 'package:saferyes/features/places/cubit/places_cubit.dart';
import 'package:saferyes/features/places/models/place.dart';
import 'package:saferyes/features/places/screens/places_screen.dart';
import 'package:saferyes/l10n/app_localizations.dart';

class _Harness {
  _Harness({final List<Place>? places})
    : cubit = PlacesCubit(
        clock: FixedClock(DateTime(2026, 7, 4, 21)),
        places: places,
      );

  final PlacesCubit cubit;

  Widget build() => BlocProvider<PlacesCubit>.value(
    value: cubit,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (final ctx) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => showPlaces(ctx),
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
}

void main() {
  testWidgets('list shows own + partner places, headers and privacy note', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);

    expect(find.text('Safe places'), findsOneWidget); // title
    expect(find.text('Safety'), findsOneWidget); // back link
    expect(find.text('YOUR PLACES'), findsOneWidget);
    expect(find.text('SHARED WITH YOU'), findsOneWidget);

    // Seeded places.
    expect(find.text('My bedroom'), findsOneWidget);
    expect(find.text('The lake cabin'), findsOneWidget);

    // Capture chips (My bedroom is precise, lake cabin has no captures).
    expect(find.text('PRECISE'), findsWidgets);
    expect(find.text('CAPTURE NEEDED'), findsOneWidget);

    expect(find.textContaining('encrypted on your device'), findsOneWidget);
  });

  testWidgets('tapping a row radio dot sets that place active', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);
    expect(h.cubit.state.activePlaceId, 'p1'); // seeded default
    // The active row (p1) renders a single check mark.
    expect(find.byIcon(Symbols.check), findsOneWidget);

    // The dot is the first GestureDetector inside the lake-cabin (p2) row.
    final Finder cabinRow = find
        .ancestor(of: find.text('The lake cabin'), matching: find.byType(Row))
        .first;
    final Finder dot = find
        .descendant(of: cabinRow, matching: find.byType(GestureDetector))
        .first;
    await tester.tap(dot);
    await tester.pumpAndSettle();

    expect(h.cubit.state.activePlaceId, 'p2');
    expect(h.cubit.state.editing, isFalse); // tapping the dot does not open
  });

  testWidgets('add-new opens an empty editor titled "Add a safe place"', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);

    await tester.ensureVisible(find.text('Add a safe place'));
    await tester.tap(find.text('Add a safe place'));
    await tester.pumpAndSettle();

    expect(h.cubit.state.isNew, isTrue);
    // Editor title.
    expect(find.text('Add a safe place'), findsOneWidget);
    // Save is disabled until label + address exist.
    expect(h.cubit.state.canSave, isFalse);
    // First-capture prompt on the amber capture card.
    expect(find.text("I'm here now — capture location"), findsOneWidget);
    // Delete is not shown for a new place.
    expect(find.text('Delete this place'), findsNothing);
  });

  testWidgets('filling label + address enables save and persists a new place', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);
    final int before = h.cubit.state.places.length;

    await tester.ensureVisible(find.text('Add a safe place'));
    await tester.tap(find.text('Add a safe place'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'My bedroom'),
      'Hotel room',
    );
    await tester.pump();
    expect(h.cubit.state.canSave, isFalse); // address still empty

    await tester.enterText(
      find.widgetWithText(TextField, '1490 Oak Ridge Dr'),
      '5 Bayshore Rd',
    );
    await tester.pump();
    expect(h.cubit.state.canSave, isTrue);
    expect(h.cubit.state.draft?.label, 'Hotel room');

    await tester.ensureVisible(find.text('Save place'));
    await tester.tap(find.text('Save place'));
    await tester.pumpAndSettle();

    expect(h.cubit.state.editing, isFalse); // back on the list
    expect(h.cubit.state.places.length, before + 1);
    expect(find.text('Hotel room'), findsOneWidget);
  });

  testWidgets(
    'capture sharpens the fix: prompt + chip advance through samples',
    (final tester) async {
      // A single fresh, uncaptured own place.
      final h = _Harness(
        places: const [
          Place(
            id: 'p1',
            mine: true,
            label: 'Loft',
            icon: 'place',
            address: '9 Elm St',
            floor: '2',
          ),
        ],
      );
      await h.open(tester);
      await tester.tap(find.text('Loft'));
      await tester.pumpAndSettle();

      expect(find.text("I'm here now — capture location"), findsOneWidget);
      expect(find.text('CAPTURE NEEDED'), findsOneWidget);

      // First capture → 11 m, one sample, prompt flips.
      await tester.tap(find.text("I'm here now — capture location"));
      await tester.pumpAndSettle();
      expect(h.cubit.state.draft?.gpsSamples, 1);
      expect(h.cubit.state.draft?.gpsAccuracyMeters, 11);
      expect(find.text('Capture again to sharpen it'), findsOneWidget);
      expect(find.text('CAPTURED'), findsOneWidget);
      // Floor was set, so the Wi-Fi confirmation line appears.
      expect(h.cubit.state.draft?.floorFingerprintConfirmed, isTrue);
      expect(
        find.textContaining('confirmed from nearby Wi-Fi'),
        findsOneWidget,
      );

      // Three captures at ≤ 8 m → "Precise".
      await tester.tap(find.text('Capture again to sharpen it'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Capture again to sharpen it'));
      await tester.pumpAndSettle();
      expect(h.cubit.state.draft?.gpsSamples, 3);
      expect(h.cubit.state.draft?.gpsAccuracyMeters, 5);
      expect(find.text('PRECISE'), findsOneWidget);
    },
  );

  testWidgets('editing an existing own place shows delete and removes it', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);

    await tester.tap(find.text('My bedroom'));
    await tester.pumpAndSettle();

    expect(find.text('Edit safe place'), findsOneWidget);
    expect(find.text('Delete this place'), findsOneWidget);

    await tester.ensureVisible(find.text('Delete this place'));
    await tester.tap(find.text('Delete this place'));
    await tester.pumpAndSettle();

    expect(h.cubit.state.editing, isFalse);
    expect(find.text('My bedroom'), findsNothing);
    expect(h.cubit.state.places.any((final p) => p.id == 'p1'), isFalse);
  });

  testWidgets('partner place opens a read-only editor with a Done button', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);

    await tester.ensureVisible(find.text("Partner's place").first);
    await tester.tap(find.text("Partner's place").first);
    await tester.pumpAndSettle();

    // Read-only chrome.
    expect(find.textContaining('view only'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    // No editable save / capture affordances.
    expect(find.text('Save place'), findsNothing);
    expect(find.text('Delete this place'), findsNothing);

    // Done returns to the list.
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.editing, isFalse);
  });

  testWidgets('back link on the editor returns to the list', (
    final tester,
  ) async {
    final h = _Harness();
    await h.open(tester);

    await tester.tap(find.text('My bedroom'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.editing, isTrue);

    // Back link labelled "Safe places" on the editor.
    await tester.tap(find.text('Safe places'));
    await tester.pumpAndSettle();
    expect(h.cubit.state.editing, isFalse);
  });
}
