// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
// Package imports:
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/couple_configuration.dart';
import 'package:safeword/presentation/screens/consent/home_screen/consent_home_screen.dart';

void main() {
  testWidgets('greeting and couple avatars use real loaded names', (
    final tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ConsentHomeScreen(
          coupleLoader: () async => CoupleConfiguration.of(
            userDisplayName: 'Sam',
            partnerDisplayName: 'Alex',
            partnerPronounsRaw: 'she/her',
          ),
        ),
      ),
    );
    await tester.pump(); // let the loader resolve
    await tester.pump(const Duration(milliseconds: 900)); // fade-in

    // The greeting shows the real name, not the old placeholder.
    expect(find.text('Sam!'), findsOneWidget);
    expect(find.text('Adam!'), findsNothing);

    // The couple avatars (which render names as initials) carry the real
    // user and partner names, not Adam/Eve.
    final avatarNames = tester
        .widgetList<AdvancedAvatar>(find.byType(AdvancedAvatar))
        .map((final a) => a.name)
        .toList();
    expect(avatarNames, containsAll(<String>['Sam', 'Alex']));
    expect(avatarNames, isNot(contains('Adam Clayman')));
    expect(avatarNames, isNot(contains('Eve Ribwoman')));
  });
}
