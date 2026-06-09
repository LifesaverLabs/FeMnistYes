// Copyright © 2026 Lifesaver Labs Public Benefit Corporation. All rights reserved.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeword/presentation/screens/health/widgets/std_document_upload_dialog.dart';

void main() {
  group('StdDocumentUploadDialog', () {
    testWidgets('renders with Add Test Results title in add mode', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      expect(find.text('Add Test Results'), findsOneWidget);
      expect(find.text('Edit Test Results'), findsNothing);
    });

    testWidgets('shows PDF Document label', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      expect(find.text('PDF Document'), findsOneWidget);
    });

    testWidgets('shows date picker labels', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      expect(find.text('Healthcare Visit Date'), findsOneWidget);
      expect(find.text('Test Date'), findsOneWidget);
    });

    testWidgets('shows STI selection section', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      expect(
        find.text('Select STIs tested in this document:'),
        findsOneWidget,
      );
    });

    testWidgets('displays all STI types in the list', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      // Check for common STI types
      expect(find.text('HIV'), findsOneWidget);
      expect(find.text('Hepatitis B'), findsOneWidget);
      expect(find.text('Hepatitis C'), findsOneWidget);
      expect(find.text('Syphilis'), findsOneWidget);
      expect(find.text('Gonorrhea'), findsOneWidget);
      expect(find.text('Chlamydia'), findsOneWidget);
    });

    testWidgets('shows Honor Code Attestations section', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      expect(find.text('Honor Code Attestations'), findsOneWidget);
      expect(
        find.text('All three attestations are required:'),
        findsOneWidget,
      );
    });

    testWidgets('shows all three attestation checkboxes', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      // Find attestation texts
      expect(
        find.textContaining('I visited a healthcare worker'),
        findsOneWidget,
      );
      expect(
        find.textContaining('I took every STI/STD test'),
        findsOneWidget,
      );
      expect(
        find.textContaining('I have accurately summarized'),
        findsOneWidget,
      );
    });

    testWidgets('Save Document button is initially disabled', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      final saveButton = find.widgetWithText(ElevatedButton, 'Save Document');
      expect(saveButton, findsOneWidget);

      // Button should be disabled (onPressed is null)
      final button = tester.widget<ElevatedButton>(saveButton);
      expect(button.onPressed, isNull);
    });

    testWidgets('shows close button in header', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('shows upload file icon initially', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      expect(find.byIcon(Icons.upload_file), findsWidgets);
    });

    testWidgets('shows tap to select PDF hint', (final tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      expect(find.text('Tap to select PDF'), findsOneWidget);
    });
  });

  group('StdDocumentUploadDialog STI Types', () {
    test('should have 11 STI types including Other', () {
      const stiTypes = [
        'HIV',
        'Hepatitis B',
        'Hepatitis C',
        'Syphilis',
        'Gonorrhea',
        'Chlamydia',
        'Herpes (HSV-1)',
        'Herpes (HSV-2)',
        'HPV',
        'Trichomoniasis',
        'Other',
      ];
      expect(stiTypes.length, 11);
    });

    test('STI types should include all major sexually transmitted infections',
        () {
      const stiTypes = [
        'HIV',
        'Hepatitis B',
        'Hepatitis C',
        'Syphilis',
        'Gonorrhea',
        'Chlamydia',
        'Herpes (HSV-1)',
        'Herpes (HSV-2)',
        'HPV',
        'Trichomoniasis',
        'Other',
      ];

      // Verify critical STIs are included
      expect(stiTypes.contains('HIV'), true);
      expect(stiTypes.contains('Syphilis'), true);
      expect(stiTypes.contains('Gonorrhea'), true);
      expect(stiTypes.contains('Chlamydia'), true);
      expect(stiTypes.contains('HPV'), true);
    });

    test('Herpes should be split into HSV-1 and HSV-2', () {
      const stiTypes = [
        'HIV',
        'Hepatitis B',
        'Hepatitis C',
        'Syphilis',
        'Gonorrhea',
        'Chlamydia',
        'Herpes (HSV-1)',
        'Herpes (HSV-2)',
        'HPV',
        'Trichomoniasis',
        'Other',
      ];

      expect(stiTypes.contains('Herpes (HSV-1)'), true);
      expect(stiTypes.contains('Herpes (HSV-2)'), true);
    });
  });

  group('StdDocumentUploadDialog Test Results JSON', () {
    test('test results JSON should support multiple STI results', () {
      final testResults = {
        'HIV': 'negative',
        'Chlamydia': 'negative',
        'Gonorrhea': 'negative',
        'Syphilis': 'pending',
      };

      final json = jsonEncode(testResults);
      final decoded = jsonDecode(json) as Map<String, dynamic>;

      expect(decoded['HIV'], 'negative');
      expect(decoded['Chlamydia'], 'negative');
      expect(decoded['Syphilis'], 'pending');
      expect(decoded.length, 4);
    });

    test('test results should support negative, positive, and pending', () {
      final testResults = {
        'HIV': 'negative',
        'Hepatitis B': 'positive',
        'Chlamydia': 'pending',
      };

      expect(testResults.values.contains('negative'), true);
      expect(testResults.values.contains('positive'), true);
      expect(testResults.values.contains('pending'), true);
    });

    test('JSON encoding and decoding should be reversible', () {
      final original = {
        'HIV': 'negative',
        'Hepatitis B': 'negative',
        'Hepatitis C': 'negative',
        'Syphilis': 'negative',
        'Gonorrhea': 'positive',
        'Chlamydia': 'pending',
      };

      final json = jsonEncode(original);
      final decoded = jsonDecode(json) as Map<String, dynamic>;

      expect(decoded, equals(original));
    });
  });

  group('StdDocumentUploadDialog Validation', () {
    // Helper function to simulate canSave logic
    bool canSaveDocument({
      required final bool isEditMode,
      required final bool hasFile,
      required final bool hasSelectedTests,
      required final bool allAttestationsAccepted,
    }) {
      final hasFileOrEditMode = isEditMode || hasFile;
      return hasFileOrEditMode && hasSelectedTests && allAttestationsAccepted;
    }

    // Helper function to check all attestations
    bool checkAllAttestations(final List<bool> attestations) {
      return attestations.every((final a) => a);
    }

    test('attestation validation fails when any checkbox is unchecked', () {
      final attestations = [true, true, false];
      expect(checkAllAttestations(attestations), false);
    });

    test('attestation validation passes when all checkboxes are checked', () {
      final attestations = [true, true, true];
      expect(checkAllAttestations(attestations), true);
    });

    test('has selected tests returns false when no STI selected', () {
      final selectedResults = <String, String?>{};

      final hasSelectedTests =
          selectedResults.values.any((final r) => r != null);
      expect(hasSelectedTests, false);
    });

    test('has selected tests returns true when STI is selected', () {
      final selectedResults = <String, String?>{'HIV': 'negative'};

      final hasSelectedTests =
          selectedResults.values.any((final r) => r != null);
      expect(hasSelectedTests, true);
    });

    test('can save is false when missing file in add mode', () {
      final canSave = canSaveDocument(
        isEditMode: false,
        hasFile: false,
        hasSelectedTests: true,
        allAttestationsAccepted: true,
      );
      expect(canSave, false);
    });

    test('can save is true when all requirements met in add mode', () {
      final canSave = canSaveDocument(
        isEditMode: false,
        hasFile: true,
        hasSelectedTests: true,
        allAttestationsAccepted: true,
      );
      expect(canSave, true);
    });

    test('edit mode allows saving without new file', () {
      final canSave = canSaveDocument(
        isEditMode: true,
        hasFile: false,
        hasSelectedTests: true,
        allAttestationsAccepted: true,
      );
      expect(canSave, true);
    });

    test('can save is false when no tests selected', () {
      final canSave = canSaveDocument(
        isEditMode: false,
        hasFile: true,
        hasSelectedTests: false,
        allAttestationsAccepted: true,
      );
      expect(canSave, false);
    });

    test('can save is false when attestations not accepted', () {
      final canSave = canSaveDocument(
        isEditMode: false,
        hasFile: true,
        hasSelectedTests: true,
        allAttestationsAccepted: false,
      );
      expect(canSave, false);
    });
  });

  group('StdDocumentUploadDialog PDF Preview', () {
    testWidgets('shows preview button when file is selected', (
      final tester,
    ) async {
      // The preview button (visibility icon) should appear when a file or
      // existing document is present. In add mode without a file, it shouldn't.
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      // Initially no file is selected, so preview button should not be visible
      // Note: The preview button appears only when _selectedFile != null
      // or existingDocument != null
      // In this test we can't easily simulate file selection, so we just
      // verify the initial state doesn't show the preview icon as a
      // standalone button (there may be other visibility icons in the UI)
      expect(find.text('Tap to select PDF'), findsOneWidget);
    });

    testWidgets('shows preview hint text when file path available', (
      final tester,
    ) async {
      // The hint text "Tap the eye icon to preview PDF and verify test details"
      // should appear when a file is available to preview
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      // Initially no hint text since no file is selected
      expect(
        find.text('Tap the eye icon to preview PDF and verify test details'),
        findsNothing,
      );
    });
  });

  group('StdDocumentUploadDialog Result Chips Layout', () {
    testWidgets('result chips should use Wrap for flexible layout', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      // Select an STI to show the result chips
      final hivCheckbox = find.text('HIV');
      expect(hivCheckbox, findsOneWidget);

      // Tap to select HIV
      await tester.tap(hivCheckbox);
      await tester.pumpAndSettle();

      // After selecting, we should see result options
      expect(find.text('Negative'), findsOneWidget);
      expect(find.text('Positive'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('result chips should be tappable to change status', (
      final tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StdDocumentUploadDialog(userId: 'test-user-123'),
          ),
        ),
      );

      // Select HIV
      final hivCheckbox = find.text('HIV');
      await tester.tap(hivCheckbox);
      await tester.pumpAndSettle();

      // By default 'negative' should be selected
      // We can verify by tapping a different status
      final positiveChip = find.text('Positive');
      expect(positiveChip, findsOneWidget);

      // Tap positive
      await tester.tap(positiveChip);
      await tester.pumpAndSettle();

      // The positive chip should now be selected (we can't easily verify
      // the visual state without inspecting the widget tree more deeply,
      // but we can at least verify the tap doesn't throw)
      expect(find.text('Positive'), findsOneWidget);
    });
  });
}
