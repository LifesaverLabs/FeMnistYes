// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/widgets/consent_topic_card.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/widgets/relationship_header.dart';

/// Regression coverage for RenderFlex overflows seen on an iPhone 13
/// (390 logical pixels wide): the score pill grew past the screen once
/// maxima hit three digits (110/120), and a topic title plus the
/// "Needs Update" chip overflowed by a fraction of a pixel.
///
/// flutter_test FAILS a test on any RenderFlex overflow, so rendering at
/// the narrow width is the whole assertion.
void main() {
  Future<void> pumpAtIphone13Width(
    final WidgetTester tester,
    final Widget child,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
    await tester.pump();
  }

  testWidgets('score pill fits a 390pt screen with three-digit scores', (
    final tester,
  ) async {
    await pumpAtIphone13Width(
      tester,
      RelationshipHeader(
        partner: null,
        partnerNameController: TextEditingController(),
        onPartnerNameSubmit: (_) {},
        upcomingMilestones: const [],
        currentScore: 110,
        maxScore: 120,
        scoreGrade: 'A+',
      ),
    );

    expect(find.textContaining('110/120'), findsOneWidget);
  });

  testWidgets('topic card title with refresh chip fits a 390pt screen', (
    final tester,
  ) async {
    await pumpAtIphone13Width(
      tester,
      ConsentTopicCard(
        topicId: 'recording_consent',
        title: 'Recording Permissions',
        icon: Icons.mic,
        config: ConsentTopicConfig(
          topicId: 'recording_consent',
          partnerId: 1,
          configData: const {},
          summary: 'Both partners agreed to conflict recording',
          completedAt: DateTime(2026, 6, 10),
          scoreContribution: 10,
          refreshIntervalDays: 90,
          version: 1,
          createdAt: DateTime(2026, 6, 10),
          updatedAt: DateTime(2026, 6, 10),
        ),
        onTap: () {},
        needsRefresh: true,
      ),
    );

    expect(find.text('Needs Update'), findsOneWidget);
  });
}
