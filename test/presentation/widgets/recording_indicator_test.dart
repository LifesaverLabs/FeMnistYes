// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/presentation/widgets/recording_indicator.dart';

void main() {
  group('RecordingIndicator (APP-309)', () {
    testWidgets('says plainly that recording is happening', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: RecordingIndicator())),
      );

      expect(find.byIcon(Icons.fiber_manual_record), findsOneWidget);
      expect(
        find.text('Recording — protecting this moment'),
        findsOneWidget,
      );
    });

    testWidgets('announces itself to screen readers as a live region', (
      final tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: RecordingIndicator())),
      );

      final node = tester.getSemantics(find.byType(RecordingIndicator));
      expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });
  });
}
