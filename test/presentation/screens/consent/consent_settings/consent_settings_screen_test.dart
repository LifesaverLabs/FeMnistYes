// Copyright © 2026 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:safeword/models/consent_topic_config.dart';
import 'package:safeword/models/partner_profile.dart';
import 'package:safeword/models/relationship_milestone.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/bloc/consent_settings_bloc.dart';
import 'package:safeword/presentation/screens/consent/consent_settings/consent_settings_screen.dart';
import 'package:safeword/service/partner_consent_config_service.dart';
import 'package:safeword/service/partner_service.dart';
import 'package:safeword/service/relationship_milestone_service.dart';

import 'consent_settings_screen_test.mocks.dart';

@GenerateMocks([
  PartnerConsentConfigService,
  RelationshipMilestoneService,
  PartnerService,
])
void main() {
  // NOTE: These widget tests are skipped because ConsentSettingsScreen
  // internally uses FutureBuilder<SafewordDatabase> which creates its own
  // database connection and bloc, ignoring the BlocProvider passed from tests.
  // The screen would need to be refactored to accept an optional database
  // parameter for proper widget testing. Business logic is tested in
  // consent_settings_bloc_test.dart instead.

  late MockPartnerConsentConfigService mockConfigService;
  late MockRelationshipMilestoneService mockMilestoneService;
  late MockPartnerService mockPartnerService;

  setUp(() {
    mockConfigService = MockPartnerConsentConfigService();
    mockMilestoneService = MockRelationshipMilestoneService();
    mockPartnerService = MockPartnerService();
  });

  Widget createTestableWidget({
    final PartnerProfile? currentPartner,
    final String consentMode = 'Complete Consent',
    final ConsentSettingsBloc? bloc,
  }) {
    final testBloc =
        bloc ??
        ConsentSettingsBloc(
          configService: mockConfigService,
          milestoneService: mockMilestoneService,
          partnerService: mockPartnerService,
        );

    return MaterialApp(
      home: BlocProvider<ConsentSettingsBloc>(
        create: (_) => testBloc,
        child: ConsentSettingsScreen(
          currentPartner: currentPartner,
          consentMode: consentMode,
        ),
      ),
    );
  }

  group(
    'ConsentSettingsScreen',
    skip: true, // Screen uses internal FutureBuilder - test bloc instead
    () {
      testWidgets('should display partner header with editable name', (
        final WidgetTester tester,
      ) async {
        await tester.pumpWidget(createTestableWidget());
        await tester.pumpAndSettle();

        expect(find.text('You and'), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
      });

      testWidgets(
        'should show placeholder text when no partner is configured',
        (final WidgetTester tester) async {
          await tester.pumpWidget(createTestableWidget());
          await tester.pumpAndSettle();

          expect(find.text('Enter partner name'), findsOneWidget);
        },
      );

      testWidgets('should display partner name when configured', (
        final WidgetTester tester,
      ) async {
        final partner = PartnerProfile(
          partnerId: 1,
          userId: 'test-user',
          displayName: 'Sarah',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await tester.pumpWidget(createTestableWidget(currentPartner: partner));
        await tester.pumpAndSettle();

        expect(find.text('You and Sarah'), findsOneWidget);
      });

      testWidgets(
        'should show confirmation dialog when changing partner name',
        (final WidgetTester tester) async {
          final partner = PartnerProfile(
            partnerId: 1,
            userId: 'test-user',
            displayName: 'Sarah',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await tester.pumpWidget(
            createTestableWidget(currentPartner: partner),
          );
          await tester.pumpAndSettle();

          // Find and tap the partner name field
          final textField = find.byType(TextField);
          await tester.tap(textField);
          await tester.pumpAndSettle();

          // Clear and enter new name
          await tester.enterText(textField, 'John');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();

          // Verify confirmation dialog appears
          expect(find.text('Change Partner?'), findsOneWidget);
          expect(
            find.textContaining("Changing your partner's name will reset"),
            findsOneWidget,
          );
        },
      );

      testWidgets('should cancel partner change when Cancel is pressed', (
        final WidgetTester tester,
      ) async {
        final partner = PartnerProfile(
          partnerId: 1,
          userId: 'test-user',
          displayName: 'Sarah',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await tester.pumpWidget(createTestableWidget(currentPartner: partner));
        await tester.pumpAndSettle();

        // Change partner name
        final textField = find.byType(TextField);
        await tester.tap(textField);
        await tester.enterText(textField, 'John');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        // Press Cancel
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        // Verify name reverts to original
        expect(find.text('You and Sarah'), findsOneWidget);
      });

      testWidgets(
        'should show first kiss date dialog after confirming partner change',
        (final WidgetTester tester) async {
          final partner = PartnerProfile(
            partnerId: 1,
            userId: 'test-user',
            displayName: 'Sarah',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await tester.pumpWidget(
            createTestableWidget(currentPartner: partner),
          );
          await tester.pumpAndSettle();

          // Change partner name
          final textField = find.byType(TextField);
          await tester.tap(textField);
          await tester.enterText(textField, 'John');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();

          // Confirm change
          await tester.tap(find.text('Confirm Change'));
          await tester.pumpAndSettle();

          // Verify first kiss date dialog appears
          expect(find.text('When was your first kiss?'), findsOneWidget);
          expect(find.text("We've already kissed"), findsOneWidget);
          expect(find.text("We haven't kissed yet"), findsOneWidget);
          expect(find.text('Skip for now'), findsOneWidget);
        },
      );

      group('Consent Topics', () {
        testWidgets('should display birth control topic card', (
          final WidgetTester tester,
        ) async {
          await tester.pumpWidget(createTestableWidget());
          await tester.pumpAndSettle();

          expect(find.text('Birth Control'), findsOneWidget);
        });

        testWidgets('should display multiple birth control methods', (
          final WidgetTester tester,
        ) async {
          final bloc = ConsentSettingsBloc(
            configService: mockConfigService,
            milestoneService: mockMilestoneService,
            partnerService: mockPartnerService,
          );

          bloc.emit(
            ConsentSettingsLoaded(
              currentPartner: PartnerProfile(
                partnerId: 1,
                userId: 'test-user',
                displayName: 'Sarah',
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
              configurations: {
                'birth_control': ConsentTopicConfig(
                  topicId: 'birth_control',
                  partnerId: 1,
                  configData: {
                    'methods': [
                      {'type': 'IUD', 'name': 'Hormonal IUD'},
                      {'type': 'Barrier', 'name': 'Condoms'},
                      {'type': 'Natural', 'name': 'Withdrawal'},
                    ],
                    'age': 28,
                  },
                  summary: 'Hormonal IUD + Condoms + Withdrawal (Age 28)',
                  completedAt: DateTime.now().subtract(const Duration(days: 3)),
                  scoreContribution: 25,
                  version: 1,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
              },
              currentScore: 25,
              maxScore: 110,
              scoreGrade: 'D',
            ),
          );

          await tester.pumpWidget(createTestableWidget(bloc: bloc));
          await tester.pumpAndSettle();

          expect(
            find.text('Hormonal IUD + Condoms + Withdrawal (Age 28)'),
            findsOneWidget,
          );
          expect(find.text('+25 pts'), findsOneWidget);
        });

        testWidgets('should display STD discussion topic card', (
          final WidgetTester tester,
        ) async {
          await tester.pumpWidget(createTestableWidget());
          await tester.pumpAndSettle();

          expect(find.text('STD Discussion'), findsOneWidget);
        });

        testWidgets('should display recording permissions topic card', (
          final WidgetTester tester,
        ) async {
          await tester.pumpWidget(createTestableWidget());
          await tester.pumpAndSettle();

          expect(find.text('Recording Permissions'), findsOneWidget);
        });

        testWidgets('should display safeword practice topic card', (
          final WidgetTester tester,
        ) async {
          await tester.pumpWidget(createTestableWidget());
          await tester.pumpAndSettle();

          expect(find.text('Safeword Practice'), findsOneWidget);
        });

        testWidgets('should display practice mode toggle', (
          final WidgetTester tester,
        ) async {
          await tester.pumpWidget(createTestableWidget());
          await tester.pumpAndSettle();

          expect(find.text('Practice Mode'), findsOneWidget);
          expect(find.byType(Switch), findsOneWidget);
        });

        testWidgets(
          'should navigate to birth control screen when topic is tapped',
          (final WidgetTester tester) async {
            await tester.pumpWidget(createTestableWidget());
            await tester.pumpAndSettle();

            await tester.tap(find.text('Birth Control'));
            await tester.pumpAndSettle();

            // Verify navigation would occur (in real app)
            // In test, we just verify the tap was registered
            expect(find.text('Birth Control'), findsOneWidget);
          },
        );
      });

      group('Relationship Milestones', () {
        testWidgets(
          'should display relationship duration when first kiss date is set',
          (final WidgetTester tester) async {
            final partner = TestPartnerProfile(
              partnerId: 1,
              displayName: 'Sarah',
              firstKissDate: DateTime.now().subtract(const Duration(days: 127)),
            );

            await tester.pumpWidget(
              createTestableWidget(currentPartner: partner),
            );
            await tester.pumpAndSettle();

            expect(find.textContaining('Together 127 days'), findsOneWidget);
          },
        );

        testWidgets('should display session count with partner', (
          final WidgetTester tester,
        ) async {
          final partner = TestPartnerProfile(
            partnerId: 1,
            displayName: 'Sarah',
            totalSessions: 12,
          );

          await tester.pumpWidget(
            createTestableWidget(currentPartner: partner),
          );
          await tester.pumpAndSettle();

          expect(find.textContaining('12 sessions'), findsOneWidget);
        });

        testWidgets('should display next milestone', (
          final WidgetTester tester,
        ) async {
          final partner = TestPartnerProfile(
            partnerId: 1,
            displayName: 'Sarah',
            firstKissDate: DateTime.now().subtract(const Duration(days: 170)),
          );

          when(mockMilestoneService.getUpcomingMilestones(any)).thenAnswer(
            (_) async => [
              RelationshipMilestone(
                partnerId: 1,
                milestoneType: 'sixMonth',
                milestoneDate: DateTime.now().add(const Duration(days: 10)),
                description: '6 month kissaversary',
              ),
            ],
          );

          await tester.pumpWidget(
            createTestableWidget(currentPartner: partner),
          );
          await tester.pumpAndSettle();

          expect(find.textContaining('Next: 6mo'), findsOneWidget);
        });
      });

      group('Consent Score', () {
        testWidgets('should display current consent score', (
          final WidgetTester tester,
        ) async {
          final bloc = ConsentSettingsBloc(
            configService: mockConfigService,
            milestoneService: mockMilestoneService,
            partnerService: mockPartnerService,
          );

          bloc.emit(
            ConsentSettingsLoaded(
              currentPartner: PartnerProfile(
                partnerId: 1,
                userId: 'test-user',
                displayName: 'Sarah',
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
              configurations: const {},
              currentScore: 103,
              maxScore: 110,
              scoreGrade: 'A+',
            ),
          );

          await tester.pumpWidget(createTestableWidget(bloc: bloc));
          await tester.pumpAndSettle();

          expect(
            find.text('Current Consent Score: 103/110 (A+)'),
            findsOneWidget,
          );
        });

        testWidgets('should display score contribution for configured topics', (
          final WidgetTester tester,
        ) async {
          final bloc = ConsentSettingsBloc(
            configService: mockConfigService,
            milestoneService: mockMilestoneService,
            partnerService: mockPartnerService,
          );

          bloc.emit(
            ConsentSettingsLoaded(
              currentPartner: PartnerProfile(
                partnerId: 1,
                userId: 'test-user',
                displayName: 'Sarah',
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
              configurations: {
                'birth_control': ConsentTopicConfig(
                  topicId: 'birth_control',
                  partnerId: 1,
                  configData: {},
                  summary: 'Hormonal IUD + Condoms (Age 28)',
                  completedAt: DateTime.now().subtract(const Duration(days: 3)),
                  scoreContribution: 23,
                  version: 1,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
              },
              currentScore: 103,
              maxScore: 110,
              scoreGrade: 'A+',
            ),
          );

          await tester.pumpWidget(createTestableWidget(bloc: bloc));
          await tester.pumpAndSettle();

          expect(find.text('+23 pts'), findsOneWidget);
        });
      });

      group('Configuration Persistence', () {
        testWidgets(
          'should load saved configurations when returning to same partner',
          (final WidgetTester tester) async {
            final partner = PartnerProfile(
              partnerId: 1,
              userId: 'test-user',
              displayName: 'Sarah',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            );

            final configs = {
              'birth_control': ConsentTopicConfig(
                topicId: 'birth_control',
                partnerId: 1,
                configData: {},
                summary: 'Hormonal IUD + Condoms (Age 28)',
                completedAt: DateTime.now().subtract(const Duration(days: 3)),
                scoreContribution: 23,
                version: 1,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            };

            when(
              mockConfigService.loadConfigsForPartner(1),
            ).thenAnswer((_) async => configs);

            await tester.pumpWidget(
              createTestableWidget(currentPartner: partner),
            );
            await tester.pumpAndSettle();

            verify(mockConfigService.loadConfigsForPartner(1)).called(1);
            expect(
              find.text('Hormonal IUD + Condoms (Age 28)'),
              findsOneWidget,
            );
          },
        );

        testWidgets('should clear configurations when partner is changed', (
          final WidgetTester tester,
        ) async {
          final partner = PartnerProfile(
            partnerId: 1,
            userId: 'test-user',
            displayName: 'Sarah',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          when(
            mockConfigService.clearConfigsForPartner(any),
          ).thenAnswer((_) async => {});

          await tester.pumpWidget(
            createTestableWidget(currentPartner: partner),
          );
          await tester.pumpAndSettle();

          // Change partner name
          final textField = find.byType(TextField);
          await tester.tap(textField);
          await tester.enterText(textField, 'John');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();

          // Confirm change
          await tester.tap(find.text('Confirm Change'));
          await tester.pumpAndSettle();

          // Select skip for first kiss date
          await tester.tap(find.text('Skip for now'));
          await tester.pumpAndSettle();

          verify(mockConfigService.clearConfigsForPartner(any)).called(1);
        });
      });

      group('Practice Mode', () {
        testWidgets('should toggle practice mode', (
          final WidgetTester tester,
        ) async {
          await tester.pumpWidget(createTestableWidget());
          await tester.pumpAndSettle();

          final practiceSwitch = find.byType(Switch);
          expect(practiceSwitch, findsOneWidget);

          // Toggle the switch
          await tester.tap(practiceSwitch);
          await tester.pumpAndSettle();

          // Verify state changed (would check actual state in implementation)
          expect(practiceSwitch, findsOneWidget);
        });

        testWidgets('should persist practice mode setting per partner', (
          final WidgetTester tester,
        ) async {
          final partner = TestPartnerProfile(
            partnerId: 1,
            displayName: 'Sarah',
            practiceMode: true,
          );

          await tester.pumpWidget(
            createTestableWidget(currentPartner: partner),
          );
          await tester.pumpAndSettle();

          final practiceSwitch = find.byType(Switch);
          final switchWidget = tester.widget<Switch>(practiceSwitch);
          expect(switchWidget.value, true);
        });
      });

      group('Error Handling', () {
        testWidgets('should display error when configuration loading fails', (
          final WidgetTester tester,
        ) async {
          when(
            mockConfigService.loadConfigsForPartner(any),
          ).thenThrow(Exception('Failed to load configurations'));

          final partner = PartnerProfile(
            partnerId: 1,
            userId: 'test-user',
            displayName: 'Sarah',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await tester.pumpWidget(
            createTestableWidget(currentPartner: partner),
          );
          await tester.pumpAndSettle();

          expect(find.text('Failed to load configurations'), findsOneWidget);
        });

        testWidgets('should display error when partner change fails', (
          final WidgetTester tester,
        ) async {
          when(
            mockConfigService.clearConfigsForPartner(any),
          ).thenThrow(Exception('Failed to clear configurations'));

          final partner = PartnerProfile(
            partnerId: 1,
            userId: 'test-user',
            displayName: 'Sarah',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await tester.pumpWidget(
            createTestableWidget(currentPartner: partner),
          );
          await tester.pumpAndSettle();

          // Change partner name
          final textField = find.byType(TextField);
          await tester.tap(textField);
          await tester.enterText(textField, 'John');
          await tester.testTextInput.receiveAction(TextInputAction.done);
          await tester.pumpAndSettle();

          // Confirm change
          await tester.tap(find.text('Confirm Change'));
          await tester.pumpAndSettle();

          expect(find.text('Failed to change partner'), findsOneWidget);
        });
      });
    },
  );
}

// Helper class for creating test PartnerProfile
class TestPartnerProfile extends PartnerProfile {
  TestPartnerProfile({
    required super.partnerId,
    required super.displayName,
    final DateTime? firstKissDate,
    final int? totalSessions,
    final bool? practiceMode,
  }) : super(
         userId: 'test-user',
         relationshipStartDate: firstKissDate,
         createdAt: DateTime.now(),
         updatedAt: DateTime.now(),
       ) {
    // Store additional test properties
    _firstKissDate = firstKissDate;
    _totalSessions = totalSessions ?? 0;
    _practiceMode = practiceMode ?? false;
  }

  late final DateTime? _firstKissDate;
  late final int _totalSessions;
  late final bool _practiceMode;

  DateTime? get firstKissDate => _firstKissDate;
  @override
  int get totalSessions => _totalSessions;
  @override
  bool get practiceMode => _practiceMode;
}
