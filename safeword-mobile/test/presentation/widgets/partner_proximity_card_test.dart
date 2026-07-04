// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/widgets/partner_proximity_card.dart';
import 'package:safeword/service/proximity_estimator.dart';
import 'package:safeword/service/proximity_service.dart';

void main() {
  late ValueNotifier<ProximitySnapshot> snapshot;

  setUp(() {
    snapshot = ValueNotifier<ProximitySnapshot>(ProximitySnapshot.offline);
  });

  tearDown(() {
    snapshot.dispose();
  });

  Widget wrap({
    required final bool optedIn,
    final ValueChanged<bool>? onChanged,
  }) => MaterialApp(
    home: Scaffold(
      body: PartnerProximityCard(
        snapshot: snapshot,
        optedIn: optedIn,
        onOptInChanged: onChanged ?? (_) {},
      ),
    ),
  );

  group('PartnerProximityCard', () {
    testWidgets('hides status detail until opted in', (final tester) async {
      await tester.pumpWidget(wrap(optedIn: false));

      expect(find.text('Partner proximity'), findsOneWidget);
      expect(find.textContaining('Not nearby'), findsNothing);
    });

    testWidgets('toggle reports through the callback', (final tester) async {
      bool? toggled;
      await tester.pumpWidget(
        wrap(optedIn: false, onChanged: (final v) => toggled = v),
      );

      await tester.tap(find.byType(Switch));
      await tester.pump();

      expect(toggled, isTrue);
    });

    testWidgets('shows the honest offline state', (final tester) async {
      await tester.pumpWidget(wrap(optedIn: true));

      expect(find.text('Not nearby — or their app is closed'), findsOneWidget);
    });

    testWidgets('renders zones as words and updates live', (
      final tester,
    ) async {
      await tester.pumpWidget(wrap(optedIn: true));

      snapshot.value = const ProximitySnapshot(
        zone: ProximityZone.sameRoom,
        bars: 3,
        connected: true,
      );
      await tester.pump();
      expect(find.text('In the same room'), findsOneWidget);

      snapshot.value = const ProximitySnapshot(
        zone: ProximityZone.touching,
        bars: 4,
        connected: true,
      );
      await tester.pump();
      expect(find.text('Very close'), findsOneWidget);
    });

    testWidgets("tells the truth when the partner hasn't opted in", (
      final tester,
    ) async {
      await tester.pumpWidget(wrap(optedIn: true));

      snapshot.value = const ProximitySnapshot(
        zone: ProximityZone.outOfRange,
        bars: 0,
        connected: true,
        partnerOptIn: false,
      );
      await tester.pump();

      expect(find.text("Partner hasn't enabled proximity yet"), findsOneWidget);
    });
  });
}
