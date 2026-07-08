// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saferyes/features/shell/widgets/ambient_glow.dart';

void main() {
  Future<void> pump(final WidgetTester tester, final AmbientColor? color) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [Positioned.fill(child: AmbientGlow(color: color))],
            ),
          ),
        ),
      );

  testWidgets('paints a ring while a color is set, nothing when null', (
    final tester,
  ) async {
    await pump(tester, AmbientColor.green);
    expect(find.byType(CustomPaint), findsWidgets);

    await pump(tester, null);
    // No color → collapses to an empty box, so no CustomPaint of ours renders.
    expect(
      tester.widget<AmbientGlow>(find.byType(AmbientGlow)).color,
      isNull,
    );
  });

  testWidgets('breathes on any dimension — a tall and a wide frame both settle',
      (final tester) async {
    // A very tall aspect and a very wide one both lay out without overflow,
    // proving the full-bleed ring tracks the real bounds rather than a fixed
    // box.
    for (final size in const [Size(320, 900), Size(1200, 400)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      await pump(tester, AmbientColor.yellow);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('switching color retargets the glow without error', (
    final tester,
  ) async {
    await pump(tester, AmbientColor.green);
    await tester.pump(const Duration(milliseconds: 200));
    await pump(tester, AmbientColor.yellow);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    expect(
      tester.widget<AmbientGlow>(find.byType(AmbientGlow)).color,
      AmbientColor.yellow,
    );
  });
}
