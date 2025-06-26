// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'consent_ui_flow_test.mocks.dart';

@GenerateMocks([ConsentService, NavigatorObserver])
void main() {
  group('Consent UI Flow Tests', () {
    testWidgets('should display age verification before any consent', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(MaterialApp(home: ConsentOnboardingFlow()));

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Age Verification'), findsOneWidget);
      expect(
        find.text('I confirm that I am 18 years or older'),
        findsOneWidget,
      );
      expect(find.text('Terms & Conditions'), findsNothing);
    });

    testWidgets(
      'should require scrolling to bottom before enabling accept button',
      (WidgetTester tester) async {
        // Arrange
        await tester.pumpWidget(
          MaterialApp(
            home: ConsentDocumentScreen(
              documentType: 'terms_and_conditions',
              content: 'Very long terms...' * 100, // Long content
            ),
          ),
        );

        // Act - Check initial state
        await tester.pumpAndSettle();

        // Assert - Accept button should be disabled initially
        final acceptButton = find.widgetWithText(ElevatedButton, 'Accept');
        expect(acceptButton, findsOneWidget);
        expect(
          tester.widget<ElevatedButton>(acceptButton).onPressed,
          isNull,
          reason: 'Accept button should be disabled before scrolling',
        );

        // Act - Scroll to bottom
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -1000),
        );
        await tester.pumpAndSettle();

        // Assert - Accept button should be enabled after scrolling
        expect(
          tester.widget<ElevatedButton>(acceptButton).onPressed,
          isNotNull,
          reason: 'Accept button should be enabled after scrolling to bottom',
        );
      },
    );

    testWidgets('should show version and last updated date', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: ConsentDocumentScreen(
            documentType: 'privacy_policy',
            version: '2.1',
            lastUpdated: DateTime(2024, 1, 15),
            content: 'Privacy policy content...',
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Version 2.1'), findsOneWidget);
      expect(find.text('Last updated: January 15, 2024'), findsOneWidget);
    });

    testWidgets('should handle decline action appropriately', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: ConsentDocumentScreen(
            documentType: 'terms_and_conditions',
            content: 'Terms content...',
            isMandatory: true,
          ),
        ),
      );

      // Act - Tap decline
      await tester.tap(find.text('Decline'));
      await tester.pumpAndSettle();

      // Assert - Should show warning dialog
      expect(find.text('Required Agreement'), findsOneWidget);
      expect(
        find.text('You must accept the Terms & Conditions to use Steady Yes'),
        findsOneWidget,
      );
    });

    testWidgets('should display optional consents with checkboxes', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(MaterialApp(home: OptionalConsentsScreen()));

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.byType(CheckboxListTile),
        findsNWidgets(4),
      ); // 4 optional consents
      expect(find.text('Marketing Communications'), findsOneWidget);
      expect(find.text('Data Sharing'), findsOneWidget);
      expect(find.text('Research Participation'), findsOneWidget);
      expect(find.text('Safety Commitment'), findsOneWidget);
    });

    testWidgets('should allow skipping optional consents', (
      WidgetTester tester,
    ) async {
      // Arrange
      final mockNavigator = MockNavigatorObserver();
      await tester.pumpWidget(
        MaterialApp(
          home: OptionalConsentsScreen(),
          navigatorObservers: [mockNavigator],
        ),
      );

      // Act
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // Assert - Should navigate to next screen
      verify(mockNavigator.didPush(any, any));
    });

    testWidgets('should highlight changes in updated consent documents', (
      WidgetTester tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: UpdatedConsentScreen(
            documentType: 'privacy_policy',
            previousVersion: '1.0',
            currentVersion: '2.0',
            changes: [
              'Added data retention policy',
              'Updated third-party sharing terms',
            ],
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Privacy Policy Updated'), findsOneWidget);
      expect(find.text('Changes since version 1.0:'), findsOneWidget);
      expect(find.byIcon(Icons.change_circle), findsNWidgets(2));
    });

    testWidgets('should show consent management dashboard', (
      WidgetTester tester,
    ) async {
      // Arrange
      final mockService = MockConsentService();
      when(mockService.getUserConsents()).thenAnswer(
        (_) async => [
          ConsentRecord(
            type: 'terms_and_conditions',
            version: '2.1',
            acceptedDate: DateTime(2024, 1, 1),
            status: ConsentStatus.active,
          ),
          ConsentRecord(
            type: 'privacy_policy',
            version: '1.5',
            acceptedDate: DateTime(2023, 12, 15),
            status: ConsentStatus.active,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(home: ConsentManagementScreen(consentService: mockService)),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Consent Management'), findsOneWidget);
      expect(find.text('Terms & Conditions'), findsOneWidget);
      expect(find.text('Version 2.1 • Jan 1, 2024'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    });

    testWidgets('should show consent history when requested', (
      WidgetTester tester,
    ) async {
      // Arrange
      final mockService = MockConsentService();
      when(mockService.getConsentHistory('terms_and_conditions')).thenAnswer(
        (_) async => [
          ConsentHistoryEntry(
            action: 'ACCEPTED',
            version: '1.0',
            timestamp: DateTime(2023, 6, 1),
          ),
          ConsentHistoryEntry(
            action: 'ACCEPTED',
            version: '2.0',
            timestamp: DateTime(2023, 12, 1),
          ),
          ConsentHistoryEntry(
            action: 'ACCEPTED',
            version: '2.1',
            timestamp: DateTime(2024, 1, 1),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ConsentHistoryScreen(
            consentType: 'terms_and_conditions',
            consentService: mockService,
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Consent History'), findsOneWidget);
      expect(find.text('Terms & Conditions'), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(3));
      expect(find.text('Version 2.1'), findsOneWidget);
    });

    testWidgets('should enforce grace period for consent updates', (
      WidgetTester tester,
    ) async {
      // Arrange
      final gracePeriodEnd = DateTime.now().add(Duration(days: 29));

      await tester.pumpWidget(
        MaterialApp(
          home: ConsentUpdateNotification(
            documentType: 'terms_and_conditions',
            gracePeriodEnd: gracePeriodEnd,
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Terms & Conditions Update Required'), findsOneWidget);
      expect(find.textContaining('29 days remaining'), findsOneWidget);
      expect(find.text('Review Now'), findsOneWidget);
      expect(find.text('Remind Me Later'), findsOneWidget);
    });
  });
}

// Placeholder widgets and classes for testing
class ConsentOnboardingFlow extends StatelessWidget {
  const ConsentOnboardingFlow({super.key});

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Text('Age Verification'));
}

class ConsentDocumentScreen extends StatelessWidget {
  final String documentType;
  final String content;
  final String? version;
  final DateTime? lastUpdated;
  final bool isMandatory;

  const ConsentDocumentScreen({
    super.key,
    required this.documentType,
    required this.content,
    this.version,
    this.lastUpdated,
    this.isMandatory = false,
  });

  @override
  Widget build(BuildContext context) => Scaffold();
}

class OptionalConsentsScreen extends StatelessWidget {
  const OptionalConsentsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold();
}

class UpdatedConsentScreen extends StatelessWidget {
  final String documentType;
  final String previousVersion;
  final String currentVersion;
  final List<String> changes;

  const UpdatedConsentScreen({
    super.key,
    required this.documentType,
    required this.previousVersion,
    required this.currentVersion,
    required this.changes,
  });

  @override
  Widget build(BuildContext context) => Scaffold();
}

class ConsentManagementScreen extends StatelessWidget {
  final ConsentService consentService;

  const ConsentManagementScreen({super.key, required this.consentService});

  @override
  Widget build(BuildContext context) => Scaffold();
}

class ConsentHistoryScreen extends StatelessWidget {
  final String consentType;
  final ConsentService consentService;

  const ConsentHistoryScreen({
    super.key,
    required this.consentType,
    required this.consentService,
  });

  @override
  Widget build(BuildContext context) => Scaffold();
}

class ConsentUpdateNotification extends StatelessWidget {
  final String documentType;
  final DateTime gracePeriodEnd;

  const ConsentUpdateNotification({
    super.key,
    required this.documentType,
    required this.gracePeriodEnd,
  });

  @override
  Widget build(BuildContext context) => Scaffold();
}

// Service classes and models
class ConsentService {
  Future<List<ConsentRecord>> getUserConsents() async => [];
  Future<List<ConsentHistoryEntry>> getConsentHistory(String type) async => [];
}

class ConsentRecord {
  final String type;
  final String version;
  final DateTime acceptedDate;
  final ConsentStatus status;

  ConsentRecord({
    required this.type,
    required this.version,
    required this.acceptedDate,
    required this.status,
  });
}

class ConsentHistoryEntry {
  final String action;
  final String version;
  final DateTime timestamp;

  ConsentHistoryEntry({
    required this.action,
    required this.version,
    required this.timestamp,
  });
}

enum ConsentStatus { active, expired, withdrawn }
